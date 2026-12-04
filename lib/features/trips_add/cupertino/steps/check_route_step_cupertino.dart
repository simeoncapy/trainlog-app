import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons, Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/trips_add/check_route_step_controller.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_switch.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_info_popover.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/widgets/shimmer_box.dart';
import 'package:trainlog_app/widgets/trainlog_router_page.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

/// "Check the route", iOS: the routing engine as a switch row with its ⓘ
/// popover (rail vehicles), the routing map in a rounded card that opens
/// full screen, the itinerary (departure and arrival with their local
/// times) and the summary as inset groups, figures in Space Mono.
///
/// The web view is built once and moved between the card and the full
/// screen, so the route the user adjusted is never lost.
class CheckRouteStepCupertino extends StatelessWidget {
  const CheckRouteStepCupertino({
    super.key,
    required this.routingController,
    this.onLoading,
    this.onRoutingError,
  });

  final TrainlogWebPageController routingController;
  final ValueChanged<bool>? onLoading;
  final ValueChanged<bool>? onRoutingError;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CheckRouteStepController(
        model: context.read<TripFormModel>(),
        onLoading: onLoading,
        onRoutingError: onRoutingError,
      ),
      child: _CheckRouteBody(routingController: routingController),
    );
  }
}

class _CheckRouteBody extends StatefulWidget {
  const _CheckRouteBody({required this.routingController});

  final TrainlogWebPageController routingController;

  @override
  State<_CheckRouteBody> createState() => _CheckRouteBodyState();
}

class _CheckRouteBodyState extends State<_CheckRouteBody> {
  static const _nbsp = ' ';
  static const double _mapHeight = 300;
  static const _radius = BorderRadius.all(Radius.circular(26));

  final GlobalKey _webViewKey = GlobalKey();
  final OverlayPortalController _fullScreen = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  void _toggleFullScreen() => setState(_fullScreen.toggle);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final model = context.watch<TripFormModel>();
    final c = context.watch<CheckRouteStepController>();
    final palette = MapColorPaletteHelper.getPalette(
      context.select<SettingsProvider, MapColorPalette>(
        (s) => s.mapColorPalette,
      ),
    );
    final vehicle = model.vehicleType ?? VehicleType.train;
    final colour = palette[vehicle] ?? AppColors.amber;

    final map = KeyedSubtree(
      key: _webViewKey,
      child: _MapContent(
        controller: widget.routingController,
        vehicle: vehicle,
      ),
    );

    return OverlayPortal(
      controller: _fullScreen,
      overlayChildBuilder: (context) => _fullScreenMap(context, map),
      child: AddTripStepPage(
        title: loc.addTripCheckRouteTitle,
        subtitle: loc.addTripCheckRouteSubtitle,
        keepChildrenAlive: true,
        children: [
          if (CheckRouteStepController.hasRouterChoice(vehicle)) ...[
            AppGroupedSection(
              children: [
                AppListTile.form(
                  title: loc.addTripPathUseNewRouter,
                  leading: Icon(
                    Icons.alt_route,
                    size: 20,
                    color: CupertinoTheme.of(context).primaryColor,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GlassInfoButton(
                        semanticLabel: loc.helpTitle,
                        width: 300,
                        maxHeight: 360,
                        // It opens over the routing web view.
                        overPlatformView: true,
                        padding: const EdgeInsets.only(right: 10),
                        child: Text(
                          loc.addTripPathHelp,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(letterSpacing: 0),
                        ),
                      ),
                      AdaptiveSwitch(
                        key: const ValueKey('check-new-router'),
                        value: c.isNewRouter,
                        onChanged: c.setNewRouter,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            height: _mapHeight,
            child: ClipRSuperellipse(
              borderRadius: _radius,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _fullScreen.isShowing
                        ? ColoredBox(
                            color: CupertinoColors.systemGrey5.resolveFrom(
                              context,
                            ),
                            child: Center(
                              child: Icon(
                                CupertinoIcons.map,
                                size: 32,
                                color: CupertinoColors.secondaryLabel
                                    .resolveFrom(context),
                              ),
                            ),
                          )
                        : map,
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GlassIconButton(
                      key: const ValueKey('check-map-full-screen'),
                      icon: CupertinoIcons.fullscreen,
                      size: 40,
                      iconSize: 18,
                      onPressed: _toggleFullScreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (c.hasRoutingError)
            AddTripFootnote(
              loc.addTripPathRoutingErrorBannerMessage,
              color: CupertinoColors.systemRed.resolveFrom(context),
            ),
          AddTripSectionTitle(loc.graphTypeItinerary),
          AppGroupedSection(
            dividerIndent: 48, // under the text, past the icons
            children: [
              _StopRow(
                name: model.departureStationName ?? '',
                time: model.dateType == DateType.precise
                    ? model.departureDateLocal
                    : null,
                marker: RouteEndpointMarker(colour: colour, filled: false),
              ),
              _StopRow(
                name: model.arrivalStationName ?? '',
                time: model.dateType == DateType.precise
                    ? model.arrivalDateLocal
                    : null,
                marker: RouteEndpointMarker(colour: colour, filled: true),
              ),
            ],
          ),
          AddTripSectionTitle(loc.addTripSummaryTitle),
          _summary(context, loc, model, c, vehicle, colour),
        ],
      ),
    );
  }

  Widget _summary(
    BuildContext context,
    AppLocalizations loc,
    TripFormModel model,
    CheckRouteStepController c,
    VehicleType vehicle,
    Color colour,
  ) {
    final locale = Localizations.localeOf(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final mono = AppTheme.monoFont.copyWith(
      fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize,
      color: CupertinoColors.label.resolveFrom(context),
    );
    final notSet = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(color: secondary, letterSpacing: 0);
    final theoretical = c.theoreticalDuration;

    Widget routerMetric(String? value) {
      if (value != null) return Text(value, style: mono);
      if (c.hasRoutingError) return Text('—', style: notSet);
      return const ShimmerBox(width: 60, height: 16);
    }

    Icon icon(IconData data) => Icon(data, size: 20, color: secondary);

    return AppGroupedSection(
      dividerIndent: 48, // under the text, past the icons
      children: [
        AppListTile.form(
          title: loc.addTripSummaryVehicle,
          leading: IconTheme(
            data: IconThemeData(color: colour, size: 20),
            child: vehicle.icon(),
          ),
          trailing: Text(vehicle.label(context), style: notSet),
        ),
        if (model.selectedOperators.isNotEmpty)
          AppListTile.form(
            title: loc.operator,
            leading: icon(CupertinoIcons.building_2_fill),
            trailing: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180),
              child: Text(
                model.selectedOperators.join(', '),
                style: notSet,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        AppListTile.form(
          title: loc.distance,
          leading: icon(Icons.straighten),
          trailing: routerMetric(
            c.distanceM == null
                ? null
                : '${NumberFormatter.precise(c.distanceM! / 1000, locale: locale, maxDecimals: 1)}'
                      '${_nbsp}km',
          ),
        ),
        AppListTile.form(
          title: loc.addTripSummaryTheoreticalDuration,
          leading: icon(CupertinoIcons.clock),
          trailing: Text(
            theoretical != null
                ? formatDurationFixed(theoretical)
                : loc.addTripDurationNotSet,
            style: theoretical != null ? mono : notSet,
          ),
        ),
        AppListTile.form(
          title: loc.addTripSummaryEstimatedDuration,
          leading: icon(Icons.route_outlined),
          trailing: routerMetric(
            c.durationS == null
                ? null
                : formatDurationFixed(Duration(seconds: c.durationS!.toInt())),
          ),
        ),
        if (model.price != null)
          AppListTile.form(
            title: loc.addTripPrice,
            leading: icon(CupertinoIcons.tag),
            trailing: Text(
              '${NumberFormatter.precise(model.price ?? 0, locale: locale, maxDecimals: 2)}'
              '$_nbsp${model.currencyCode ?? ''}',
              style: mono,
            ),
          ),
      ],
    );
  }

  Widget _fullScreenMap(BuildContext context, Widget map) {
    return Positioned.fill(
      child: ColoredBox(
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Stack(
          children: [
            Positioned.fill(child: map),
            Positioned(
              top: 0,
              right: 0,
              child: SafeArea(
                minimum: const EdgeInsets.only(top: 8, right: 16),
                child: GlassIconButton(
                  key: const ValueKey('check-map-exit-full-screen'),
                  icon: CupertinoIcons.fullscreen_exit,
                  onPressed: _toggleFullScreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The routing web view, with a spinner while it computes.
class _MapContent extends StatelessWidget {
  const _MapContent({required this.controller, required this.vehicle});

  final TrainlogWebPageController controller;
  final VehicleType vehicle;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CheckRouteStepController>();
    return Stack(
      children: [
        Positioned.fill(
          child: TrainlogRouterPage(
            tripData: c.model.toJson(),
            vehicleType: vehicle,
            isNewRouter: c.isNewRouter,
            controller: controller,
            onRouteInfoChanged: (data) => c.routeInfoChanged(
              distanceM: data.distanceM,
              durationS: data.durationS,
            ),
            onLoading: c.loadingChanged,
            onRoutingError: c.routingErrorChanged,
          ),
        ),
        if (c.isLoading)
          Positioned.fill(
            child: IgnorePointer(
              child: ColoredBox(
                color: CupertinoColors.black.withValues(alpha: 0.15),
                child: const Center(child: CupertinoActivityIndicator()),
              ),
            ),
          ),
      ],
    );
  }
}

/// A stop of the itinerary: its marker, its name and its local time.
class _StopRow extends StatelessWidget {
  const _StopRow({required this.name, required this.marker, this.time});

  final String name;
  final Widget marker;
  final DateTime? time;

  @override
  Widget build(BuildContext context) {
    return AppListTile.form(
      title: name,
      leading: SizedBox(width: 20, child: Center(child: marker)),
      trailing: time == null
          ? null
          : Text(
              formatDateTime(context, time!),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: AppTheme.monoFont.fontFamily,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
    );
  }
}
