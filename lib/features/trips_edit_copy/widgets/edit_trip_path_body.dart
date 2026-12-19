import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/trips_add/widgets/route_itinerary_card.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_switch.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/widgets/error_banner.dart';
import 'package:trainlog_app/widgets/shimmer_box.dart';
import 'package:trainlog_app/widgets/trainlog_router_page.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';

/// The two tabs of the path editor, drawn the same in both designs under
/// each design's own app bar: the routing web page, and the "Details" (the
/// drawing mode, the router choice and the route's summary). State and
/// actions are in [EditTripPathController].
class EditTripPathBody extends StatelessWidget {
  const EditTripPathBody({super.key, required this.onRouterHelp});

  /// Opens the explanation of the two routers, as the design shows it.
  final VoidCallback onRouterHelp;

  static const _nbsp = '\u00A0'; // non-breaking space

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = context.watch<EditTripPathController>();

    // Both tabs stay built: the web view, and the route drawn on it,
    // must survive a look at the details.
    return IndexedStack(
      index: c.tab.index,
      children: [
        _mapTab(c, loc),
        _detailsTab(context, c, loc),
      ],
    );
  }

  Widget _mapTab(EditTripPathController c, AppLocalizations loc) {
    final error = c.unsupported
        ? loc.editPathUnsupported
        : c.routingError
            ? loc.addTripPathRoutingErrorBannerMessage
            : null;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned.fill(
          child: TrainlogRouterPage(
            tripData: c.tripData,
            vehicleType: c.vehicleType,
            controller: c.web,
            onRouteInfoChanged: (_) => c.refreshRoute(),
            onLoading: c.loadingChanged,
            onRoutingError: c.routingErrorChanged,
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: ErrorBanner(
              message: error,
              severity: ErrorSeverity.error,
              compact: false,
            ),
          ),
        if (c.loading || c.saving)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                color: Colors.black26,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _detailsTab(
    BuildContext context,
    EditTripPathController c,
    AppLocalizations loc,
  ) {
    final theme = Theme.of(context);
    final form = context.watch<TripFormModel>();
    final settings = context.watch<SettingsProvider>();
    final colours = MapColorPaletteHelper.getPalette(settings.mapColorPalette);
    final routeColour = colours[c.vehicleType] ?? theme.colorScheme.primary;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        if (c.routingError) ...[
          ErrorBanner(
            message: loc.addTripPathRoutingErrorBannerMessage,
            severity: ErrorSeverity.error,
            compact: false,
          ),
          const SizedBox(height: 16),
        ],
        if (c.supportsFreehand) ...[
          TripFormSectionLabel(loc.editPathModeTitle),
          const SizedBox(height: 8),
          AdaptiveSegmentedButton.build<bool>(
            context: context,
            segments: [
              AdaptiveSegmentedButtonSegment(
                value: false,
                icon: const Icon(Icons.alt_route),
                label: Text(loc.editPathModeRouter),
              ),
              AdaptiveSegmentedButtonSegment(
                value: true,
                icon: const Icon(Icons.draw_outlined),
                label: Text(loc.editPathModeFreehand),
              ),
            ],
            selectedValue: c.freehand,
            onChanged: c.setFreehand,
          ),
          const SizedBox(height: 16),
        ],
        if (c.supportsRouterChoice && !c.freehand && c.isNewRouter != null) ...[
          _routerCard(c, loc, theme),
          const SizedBox(height: 24),
        ],
        TripFormSectionLabel(loc.addTripSummaryTitle),
        const SizedBox(height: 8),
        _summaryCard(context, c, loc, theme),
        const SizedBox(height: 24),
        TripFormSectionLabel(loc.editPathRouteTitle),
        const SizedBox(height: 8),
        RouteItineraryCard(
          stops: _itineraryStops(c, form, loc),
          markerColour: routeColour,
        ),
      ],
    );
  }

  /// The new / legacy router switch, as on the add-trip route check.
  Widget _routerCard(
    EditTripPathController c,
    AppLocalizations loc,
    ThemeData theme,
  ) {
    final isNewRouter = c.isNewRouter ?? true;

    return TripFormCard(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      children: [
        Row(
          children: [
            Icon(
              Icons.alt_route,
              size: 18,
              color: isNewRouter
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                loc.addTripPathUseNewRouter,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            IconButton(
              onPressed: onRouterHelp,
              icon: const Icon(Icons.help_outline),
              iconSize: 20,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                backgroundColor: theme.colorScheme.secondaryContainer,
                foregroundColor: theme.colorScheme.onSecondaryContainer,
                shape: const CircleBorder(),
              ),
            ),
            const SizedBox(width: 4),
            AdaptiveSwitch(value: isNewRouter, onChanged: c.setNewRouter),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard(
    BuildContext context,
    EditTripPathController c,
    AppLocalizations loc,
    ThemeData theme,
  ) {
    final locale = Localizations.localeOf(context);
    final distanceM = c.distanceM;
    final durationS = c.durationS;

    final valueStyle = AppTheme.monoFont.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.onSurface,
    );

    Widget metric(String? value) {
      if (value != null) return Text(value, style: valueStyle);
      if (c.routingError) return Text('—', style: valueStyle);
      return const ShimmerBox(width: 60, height: 16);
    }

    return TripFormCard(
      children: [
        _SummaryRow(
          icon: Icons.straighten,
          label: loc.distance,
          value: metric(
            distanceM == null
                ? null
                : '${NumberFormatter.precise(distanceM / 1000, locale: locale, maxDecimals: 1)}${_nbsp}km',
          ),
        ),
        _SummaryRow(
          icon: Icons.route_outlined,
          label: loc.addTripSummaryEstimatedDuration,
          value: metric(
            durationS == null
                ? null
                : formatDurationFixed(Duration(seconds: durationS.toInt())),
          ),
        ),
      ],
    );
  }

  /// Departure, the named intermediate points of the drawn route, arrival.
  List<RouteItineraryStop> _itineraryStops(
    EditTripPathController c,
    TripFormModel form,
    AppLocalizations loc,
  ) {
    return [
      RouteItineraryStop(
        title: form.departureStationName ?? '',
        subtitle: loc.addTripDeparture,
        marker: RouteItineraryMarker.departure,
      ),
      for (final name in c.viaNames)
        RouteItineraryStop(
          title: name,
          subtitle: loc.editPathVia,
          marker: RouteItineraryMarker.via,
        ),
      RouteItineraryStop(
        title: form.arrivalStationName ?? '',
        subtitle: loc.addTripArrival,
        marker: RouteItineraryMarker.arrival,
      ),
    ];
  }
}

/// One line of the summary card: icon, muted label and the value on the right.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          value,
        ],
      ),
    );
  }
}
