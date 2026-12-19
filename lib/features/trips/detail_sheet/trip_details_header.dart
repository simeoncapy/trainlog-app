import 'package:flutter/material.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_common.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/widget/adaptive_app_bar_square_button.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/ui/models/trip_visibility_view.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

/// Header row of the trip details sheet: a coloured vehicle-type tile, the line
/// name (or a localized fallback) with the departure date underneath, a
/// trailing visibility chip and a square close button.
class TripDetailsHeader extends StatelessWidget {
  final Trips trip;

  /// Closes the sheet. Falls back to popping the current route when null.
  final VoidCallback? onClose;

  const TripDetailsHeader({super.key, required this.trip, this.onClose});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final routeColor = tripRouteColor(context, trip);

    // Line name when available, otherwise the existing "Trip in [vehicle]"
    // fallback format.
    final hasLine = trip.lineName.trim().isNotEmpty;
    final title = hasLine
        ? trip.lineName.trim()
        : l10n.tripsDetailTitle(trip.type.label(context).toLowerCase());

    final icon = trip.type.icon();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Coloured vehicle-type tile.
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: routeColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon.icon,
            color: Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        // Title + date.
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.displayFont.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              _DateLine(trip: trip),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _VisibilityChip(trip: trip),
        const SizedBox(width: 8),
        AdaptiveAppBarSquareButton(
          icon: TripDetailsStyle.of(context).closeIcon,
          onPressed: onClose ?? () => Navigator.of(context).maybePop(),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          size: 36,
          iconSize: 20,
        ),
      ],
    );
  }
}

class _DateLine extends StatelessWidget {
  final Trips trip;

  const _DateLine({required this.trip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = detailMutedColor(context);

    final dateText = trip.isUnknownPastFuture
        ? l10n.tripsDetailsNoDate
        : formatDateTime(context, trip.startDatetime, hasTime: false);

    return Text(
      dateText,
      style: TextStyle(fontSize: 13, color: muted),
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _VisibilityChip extends StatelessWidget {
  final Trips trip;

  const _VisibilityChip({required this.trip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fg = detailMutedColor(context);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(trip.visibility.icon(), size: 14, color: fg),
        const SizedBox(width: 4),
        Text(
          trip.visibility.label(l10n),
          style: TextStyle(fontSize: 12, color: fg, fontWeight: FontWeight.w500),
        ),
      ],
    );
    final chip = TripDetailsStyle.of(context).chip;
    if (chip != null) return chip(context, content);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: detailFillDecoration(context, capsule: true),
      child: content,
    );
  }
}
