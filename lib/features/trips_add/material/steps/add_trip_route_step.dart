import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/features/trips_add/widgets/mini_map_box.dart';
import 'package:trainlog_app/features/trips_add/material/widgets/station_endpoint_fields.dart';
import 'package:trainlog_app/features/trips_add/route_step_controller.dart';
import 'package:trainlog_app/ui/adaptive/app_steps_tab_bar.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';

/// Step 2 of the "Add Trip" wizard: departure and arrival selection.
///
/// One block per trip endpoint, each with a timeline marker and an
/// [AppStepsTabBar] mode selector (by name / manual) in the header, the
/// station fields (by-name search with the full-screen suggestion overlay,
/// or manual coordinates) and a mini map below the fields. A swap button
/// sits between the two blocks. The ends, their swap and the station search
/// are in [RouteStepController].
class AddTripRouteStep extends StatelessWidget {
  const AddTripRouteStep({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RouteStepController(
        model: context.read<TripFormModel>(),
        fetchStations: context.read<TrainlogProvider>().fetchStations,
      ),
      child: const _RouteStepBody(),
    );
  }
}

class _RouteStepBody extends StatelessWidget {
  const _RouteStepBody();

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TripFormModel>();
    final settings = context.watch<SettingsProvider>();
    final route = context.read<RouteStepController>();
    final colours = MapColorPaletteHelper.getPalette(settings.mapColorPalette);

    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final vType = model.vehicleType ?? VehicleType.train;
    final routeColour = colours[vType] ?? theme.colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.addTripRouteTitle,
            style: AppTheme.displayFont.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            loc.addTripRouteSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),

          _EndpointBlock(
            route: route,
            end: route.departure,
            vehicleType: vType,
            markerColour: routeColour,
            hasError:
                model.departureHasError && model.highlightDepartureErrors,
          ),

          // Swap button between the departure and arrival blocks.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Align(
              alignment: Alignment.center,
              child: IconButton(
                onPressed: route.swap,
                icon: const Icon(Icons.swap_vert),
                tooltip: loc.addTripSwapTooltip,
                style: IconButton.styleFrom(
                  backgroundColor: theme.colorScheme.inverseSurface,
                  foregroundColor: theme.colorScheme.onInverseSurface,
                  fixedSize: const Size(44, 44),
                  shape: const CircleBorder(),
                ),
              ),
            ),
          ),

          _EndpointBlock(
            route: route,
            end: route.arrival,
            vehicleType: vType,
            markerColour: routeColour,
            hasError: model.arrivalHasError && model.highlightArrivalErrors,
          ),
        ],
      ),
    );
  }
}

/// One departure/arrival grouped card, in the style of the details step:
/// a header row with timeline marker, label and mode tab bar, then the
/// station line items and the mini map, separated by hairline dividers.
class _EndpointBlock extends StatefulWidget {
  const _EndpointBlock({
    required this.route,
    required this.end,
    required this.vehicleType,
    required this.markerColour,
    required this.hasError,
  });

  final RouteStepController route;
  final RouteEndpointController end;
  final VehicleType vehicleType;
  final Color markerColour;
  final bool hasError;

  @override
  State<_EndpointBlock> createState() => _EndpointBlockState();
}

class _EndpointBlockState extends State<_EndpointBlock> {
  RouteEndpointController get end => widget.end;
  bool get isDeparture => end.isDeparture;
  VehicleType get vehicleType => widget.vehicleType;

  bool get _geoMode => end.manual;

  /// Key giving the header tab bar access to the fields' state so the mode
  /// toggle behaves exactly like the deprecated inline toggle button.
  GlobalKey<StationEndpointFieldsState> _fieldsKey = GlobalKey();

  @override
  void didUpdateWidget(covariant _EndpointBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new key remounts the fields on vehicle type change, matching the
    // vehicle-type-dependent ValueKey behaviour of the previous design.
    if (oldWidget.vehicleType != widget.vehicleType) {
      _fieldsKey = GlobalKey();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final label = isDeparture ? loc.addTripDeparture : loc.addTripArrival;

    return TripFormCard(
      borderColor: widget.hasError ? theme.colorScheme.error : null,
      children: [
        // Title row: marker, DEPARTURE/ARRIVAL and the mode toggle.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              RouteEndpointMarker(
                colour: widget.markerColour,
                filled: !isDeparture,
              ),
              const SizedBox(width: 8),
              Expanded(child: TripFormSectionLabel(label)),
              const SizedBox(width: 8),
              AppStepsTabBar(
                tabs: [
                  AppStepsTab(label: loc.addTripModeByName),
                  AppStepsTab(label: loc.addTripModeManual),
                ],
                selectedIndex: _geoMode ? 1 : 0,
                onTabChanged: (index) =>
                    _fieldsKey.currentState?.setMode(index == 1),
              ),
            ],
          ),
        ),
        _stationFields(context, loc),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _miniMap(loc),
              ..._miniMapHelper(loc, theme),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stationFields(BuildContext context, AppLocalizations loc) {
    return StationEndpointFields(
      key: _fieldsKey,
      route: widget.route,
      end: end,
      vehicleType: vehicleType,
      addressDefaultText: loc.typeStationAddress(vehicleType.name),
      manualNameFieldHint: loc.manualNameStation(vehicleType.name),
    );
  }

  Widget _miniMap(AppLocalizations loc) {
    return MiniMapBox(
      height: 120,
      lat: isDeparture ? end.model.departureLat : end.model.arrivalLat,
      long: isDeparture ? end.model.departureLong : end.model.arrivalLong,
      emptyMessage: loc.enterStation(
        isDeparture ? 'departure' : 'arrival',
        vehicleType.name,
      ),
      markerColor: isDeparture ? Colors.green : Colors.red,
      marker: isDeparture ? Icons.location_pin : Icons.where_to_vote,
      isCoordinateMovable: _geoMode,
      onCoordinateChanged: (lat, long) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) end.moveMarker(lat, long);
        });
      },
    );
  }

  List<Widget> _miniMapHelper(AppLocalizations loc, ThemeData theme) {
    return _geoMode ? [
      const SizedBox(height: 8,),
      Text(
        loc.addTripMapUsageHelper,
        softWrap: true,
        style: theme.textTheme.bodySmall,
      ),
    ] : [];
  }
}
