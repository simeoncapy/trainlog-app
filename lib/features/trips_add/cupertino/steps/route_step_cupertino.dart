import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors, Icons, Theme;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/widgets/glass_search_page.dart';
import 'package:trainlog_app/features/trips_add/route_step_controller.dart';
import 'package:trainlog_app/features/trips_add/widgets/mini_map_box.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';

/// Departure and arrival, iOS: per end a section title with its route
/// marker and a "By name | Manual" segmented control, an inset group with
/// the station row (opening the glass search) or the name and coordinates,
/// and a mini map; a round glass swap button between the two ends.
class RouteStepCupertino extends StatefulWidget {
  const RouteStepCupertino({super.key});

  @override
  State<RouteStepCupertino> createState() => _RouteStepCupertinoState();
}

class _RouteStepCupertinoState extends State<RouteStepCupertino> {
  late final TripFormModel _model;
  late final RouteEndpointController _departure;
  late final RouteEndpointController _arrival;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _model = context.read<TripFormModel>();
    _departure = RouteEndpointController(model: _model, isDeparture: true);
    _arrival = RouteEndpointController(model: _model, isDeparture: false);
  }

  @override
  void dispose() {
    _departure.dispose();
    _arrival.dispose();
    super.dispose();
  }

  void _swap() {
    HapticFeedback.selectionClick();
    _model.switchDepartureArrival();
    _departure.reload();
    _arrival.reload();
    // New text fields, filled from the swapped values.
    setState(() => _generation++);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final vehicle = context.select<TripFormModel, VehicleType>(
      (m) => m.vehicleType ?? VehicleType.train,
    );
    final palette = MapColorPaletteHelper.getPalette(
      context.select<SettingsProvider, MapColorPalette>(
        (s) => s.mapColorPalette,
      ),
    );
    final colour = palette[vehicle] ?? AppColors.amber;

    return AddTripStepPage(
      title: loc.addTripRouteTitle,
      subtitle: loc.addTripRouteSubtitle,
      children: [
        _Endpoint(
          key: ValueKey('departure-$_generation-${vehicle.name}'),
          endpoint: _departure,
          vehicle: vehicle,
          colour: colour,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Center(
            child: GlassIconButton(
              key: const ValueKey('route-swap'),
              icon: CupertinoIcons.arrow_up_arrow_down,
              tooltip: loc.addTripSwapTooltip,
              onPressed: _swap,
            ),
          ),
        ),
        _Endpoint(
          key: ValueKey('arrival-$_generation-${vehicle.name}'),
          endpoint: _arrival,
          vehicle: vehicle,
          colour: colour,
        ),
      ],
    );
  }
}

class _Endpoint extends StatefulWidget {
  const _Endpoint({
    super.key,
    required this.endpoint,
    required this.vehicle,
    required this.colour,
  });

  final RouteEndpointController endpoint;
  final VehicleType vehicle;
  final Color colour;

  @override
  State<_Endpoint> createState() => _EndpointState();
}

class _EndpointState extends State<_Endpoint> {
  late final TextEditingController _name;
  late final TextEditingController _lat;
  late final TextEditingController _long;
  final _latFocus = FocusNode();
  final _longFocus = FocusNode();
  Timer? _debounce;

  RouteEndpointController get _end => widget.endpoint;

  @override
  void initState() {
    super.initState();
    final manual = _end.manual ? _end.current : EndpointDraft(lat: 0, long: 0);
    _name = TextEditingController(text: _end.manual ? manual.name : '');
    _lat = TextEditingController(text: manual.lat?.toString() ?? '');
    _long = TextEditingController(text: manual.long?.toString() ?? '');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _lat.dispose();
    _long.dispose();
    _latFocus.dispose();
    _longFocus.dispose();
    super.dispose();
  }

  /// Station search with the same pause as on Android, so typing does not
  /// send one request per letter.
  Future<List<StationInfo>> _searchStations(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) return Future.value(const []);
    final done = Completer<List<StationInfo>>();
    final trainlog = context.read<TrainlogProvider>();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      done.complete(await trainlog.fetchStations(query, widget.vehicle));
    });
    return done.future;
  }

  Future<void> _openSearch() async {
    final loc = AppLocalizations.of(context)!;
    final picked = await showGlassSearchPage<StationInfo>(
      context,
      placeholder: loc.searchStationHint(widget.vehicle.name),
      search: _searchStations,
      title: (s) => s.$2,
      subtitle: (s) => s.$5 ? loc.manual : (s.$4.isEmpty ? null : s.$4),
      leading: (s) => Icon(
        s.$5 ? CupertinoIcons.pencil : CupertinoIcons.location_solid,
        color: s.$5
            ? CupertinoColors.systemRed.resolveFrom(context)
            : CupertinoColors.secondaryLabel.resolveFrom(context),
      ),
    );
    if (picked == null) return;
    final (name, displayName, coords, address, isManual) = picked;
    _end.pickStation(
      name: name,
      displayName: displayName,
      lat: coords.latitude,
      long: coords.longitude,
      address: isManual && mounted ? loc.manual : address,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final label = CupertinoColors.label.resolveFrom(context);
    final isDeparture = _end.isDeparture;

    return ListenableBuilder(
      listenable: Listenable.merge([_end, _end.model]),
      builder: (context, _) {
        final d = _end.current;
        final manual = _end.manual;
        final hasStation = d.name.isNotEmpty;
        final error = _end.hasError;

        final rows = <Widget>[
          if (!manual)
            GlassFormRow(
              key: ValueKey('station-row-${isDeparture ? 'dep' : 'arr'}'),
              title: hasStation
                  ? d.name
                  : loc.searchStationHint(widget.vehicle.name),
              leading: Icon(
                CupertinoIcons.search,
                size: 18,
                color: hasStation ? AppColors.amber : secondary,
              ),
              trailing: const GlassDisclosure(),
              onTap: _openSearch,
            )
          else ...[
            _FieldRow(
              label: loc.nameField,
              child: CupertinoTextField.borderless(
                controller: _name,
                placeholder: loc.manualNameStation(widget.vehicle.name),
                padding: const EdgeInsets.symmetric(vertical: 12),
                style: text.bodyLarge?.copyWith(color: label, letterSpacing: 0),
                onChanged: _end.setManualName,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _FieldRow(
                    label: loc.addTripLatitudeShort,
                    child: _coordField(_lat, _latFocus, (v) {
                      _end.setManualCoordinates(lat: v);
                    }),
                  ),
                ),
                Container(
                  width: 0.5,
                  height: 32,
                  color: CupertinoColors.separator.resolveFrom(context),
                ),
                Expanded(
                  child: _FieldRow(
                    label: loc.addTripLongitudeShort,
                    child: _coordField(_long, _longFocus, (v) {
                      _end.setManualCoordinates(long: v);
                    }),
                  ),
                ),
              ],
            ),
          ],
          Padding(
            padding: const EdgeInsets.all(10),
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(16),
              child: MiniMapBox(
                height: 120,
                lat: d.lat,
                long: d.long,
                emptyMessage: loc.enterStation(
                  isDeparture ? 'departure' : 'arrival',
                  widget.vehicle.name,
                ),
                markerColor: isDeparture ? Colors.green : Colors.red,
                marker: isDeparture ? Icons.location_pin : Icons.where_to_vote,
                isCoordinateMovable: manual,
                onCoordinateChanged: _onMapMoved,
              ),
            ),
          ),
        ];

        final footnote = error
            ? loc.enterStation(
                isDeparture ? 'departure' : 'arrival',
                widget.vehicle.name,
              )
            : manual
            ? loc.addTripMapUsageHelper
            : (d.address.isNotEmpty ? d.address : null);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AddTripSectionTitle(
              isDeparture ? loc.addTripDeparture : loc.addTripArrival,
              leading: RouteEndpointMarker(
                colour: widget.colour,
                filled: !isDeparture,
              ),
              trailing: SizedBox(
                width: 190,
                child: AdaptiveSegmentedButton.build<bool>(
                  context: context,
                  segments: [
                    AdaptiveSegmentedButtonSegment(
                      value: false,
                      label: Text(loc.addTripModeByName),
                    ),
                    AdaptiveSegmentedButtonSegment(
                      value: true,
                      label: Text(loc.addTripModeManual),
                    ),
                  ],
                  selectedValue: manual,
                  onChanged: _end.setManual,
                ),
              ),
            ),
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                shape: RoundedSuperellipseBorder(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(GlassFormGroup.radius),
                  ),
                  side: error
                      ? BorderSide(
                          color: CupertinoColors.systemRed.resolveFrom(context),
                          width: 1.5,
                        )
                      : BorderSide.none,
                ),
              ),
              child: GlassFormGroup(children: rows),
            ),
            if (footnote != null)
              AddTripFootnote(
                footnote,
                color: error
                    ? CupertinoColors.systemRed.resolveFrom(context)
                    : null,
              ),
          ],
        );
      },
    );
  }

  /// The map reports its centre on every move, its own too (a rebuild, the
  /// recentring on typed coordinates): only a real move is written, and the
  /// coordinate fields are not rewritten while one of them is being typed
  /// in, or typing would loop through the map and lose the text.
  void _onMapMoved(double lat, double long) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_end.manual) return;
      final d = _end.current;
      const epsilon = 1e-7;
      if (d.lat != null &&
          d.long != null &&
          (d.lat! - lat).abs() < epsilon &&
          (d.long! - long).abs() < epsilon) {
        return;
      }
      if (_latFocus.hasFocus || _longFocus.hasFocus) return;
      _end.moveMarker(lat, long);
      _lat.text = lat.toStringAsFixed(6);
      _long.text = long.toStringAsFixed(6);
    });
  }

  Widget _coordField(
    TextEditingController c,
    FocusNode focus,
    ValueChanged<String> onChanged,
  ) {
    return CupertinoTextField.borderless(
      controller: c,
      focusNode: focus,
      padding: const EdgeInsets.symmetric(vertical: 12),
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*$')),
      ],
      style: AppTheme.monoFont.copyWith(
        fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize,
        fontWeight: FontWeight.w700,
        color: CupertinoColors.label.resolveFrom(context),
      ),
      onChanged: onChanged,
    );
  }
}

/// A row of a form group with a grey label before its field.
class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
              letterSpacing: 0,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: child),
        ],
      ),
    );
  }
}
