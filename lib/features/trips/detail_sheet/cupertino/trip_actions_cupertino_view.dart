import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_actions.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/cupertino/app_action_tile.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

/// Trip actions, iOS view: a row of four equal tiles, icon above label, like
/// the action row of an Apple Maps place. Edit is filled with the accent,
/// Duplicate and Share are tinted with it, Delete is tinted with the system
/// destructive red and confirms with an action sheet.
class TripActionsCupertinoView extends StatelessWidget {
  const TripActionsCupertinoView({super.key, required this.callbacks});

  final TripActionCallbacks callbacks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final accent = cs.primary;
    final destructive = CupertinoColors.systemRed.resolveFrom(context);

    final tiles = [
      AppActionTile(
        icon: AdaptiveIcons.edit,
        label: l10n.tripsDetailsEditButton,
        background: accent,
        foreground: cs.onPrimary,
        onTap: callbacks.onEdit,
      ),
      AppActionTile(
        icon: AdaptiveIcons.copy,
        label: l10n.duplicateBtnLabel,
        background: accent.withValues(alpha: 0.16),
        foreground: accent,
        onTap: callbacks.onDuplicate,
      ),
      AppActionTile(
        icon: AdaptiveIcons.share,
        label: MaterialLocalizations.of(context).shareButtonLabel,
        background: accent.withValues(alpha: 0.16),
        foreground: accent,
        onTap: callbacks.onShare,
      ),
      AppActionTile(
        icon: AdaptiveIcons.delete,
        label: l10n.deleteButton,
        background: destructive.withValues(alpha: 0.16),
        foreground: destructive,
        onTap: () =>
            callbacks.onDelete(() => confirmTripDeleteCupertino(context)),
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: tiles[i]),
        ],
      ],
    );
  }
}

/// The iOS deletion confirmation ([AdaptiveDialog.confirmDelete]): an
/// action sheet with Delete in red and a separate Cancel. It keeps the theme
/// of the sheet it is opened from (e.g. the map's), not the app's.
Future<bool> confirmTripDeleteCupertino(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return AdaptiveDialog.confirmDelete(
    context: context,
    title: l10n.tripsDetailsDeleteDialogTitle,
    message: l10n.tripsDetailsDeleteDialogMessage,
    // Opened from the trip sheet or the trips list's context menu, both on
    // the root navigator.
    skipWhenRootCanPop: false,
  );
}
