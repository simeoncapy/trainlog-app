import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_controller.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_path_body.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_app_bar.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';

/// The path editor, iOS view: the title next to the back button and, at the
/// trailing end, Map / Details in one glass capsule and Save as a round
/// glass button. State and actions are in [EditTripPathController].
class EditTripPathCupertinoView extends StatefulWidget {
  const EditTripPathCupertinoView({super.key});

  @override
  State<EditTripPathCupertinoView> createState() =>
      _EditTripPathCupertinoViewState();
}

class _EditTripPathCupertinoViewState
    extends State<EditTripPathCupertinoView> {
  /// Keeps the drawn route in the form and closes the page.
  Future<void> _save() async {
    final loc = AppLocalizations.of(context)!;
    final result = await context.read<EditTripPathController>().save();
    if (!mounted) return;

    final message = switch (result) {
      EditPathSaveResult.busy => null,
      EditPathSaveResult.saved => null,
      EditPathSaveResult.unsupported => loc.editPathUnsupported,
      EditPathSaveResult.notReady => loc.editPathRouteNotReady,
      EditPathSaveResult.routingError =>
        loc.addTripPathRoutingErrorBannerMessage,
    };
    if (message != null) {
      AdaptiveInformationMessage.showInfo(message, replace: true);
    } else if (result == EditPathSaveResult.saved) {
      Navigator.of(context).pop(true);
    }
  }

  /// Asked when leaving with a route that was changed but not saved.
  Future<void> _confirmLeave() async {
    final loc = AppLocalizations.of(context)!;
    final leave = await AdaptiveDialog.confirm(
      context: context,
      title: loc.editPathExitDialogTitle,
      message: loc.editPathExitDialogContent,
      confirmLabel: loc.editPathExitDialogConfirm,
      destructive: true,
      // A centred alert, not an action sheet, like the Android dialog.
      useActionSheetOnIOS: false,
    );
    if (leave && mounted) Navigator.of(context).pop();
  }

  void _showRouterHelp() {
    final loc = AppLocalizations.of(context)!;
    AdaptiveDialog.show(
      context: context,
      title: loc.helpTitle,
      message: loc.addTripPathHelp,
      actions: [
        AdaptiveDialogAction(
          label: MaterialLocalizations.of(context).closeButtonLabel,
          result: AdaptiveDialogResult.primary,
          isDefault: true,
        ),
      ],
    );
  }

  /// Trailing actions, like the trips page's: the Map / Details views
  /// grouped in one glass capsule, then Save on its own at the far right.
  /// Save stays in place (greyed out) until the route changes, so the bar
  /// doesn't shift, then turns blue.
  Widget _trailing(EditTripPathController c, AppLocalizations loc) {
    final selected = Theme.of(context).colorScheme.secondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassButtonGroup(
          children: [
            GlassGroupItem(
              icon: CupertinoIcons.map,
              semanticLabel: loc.editPathTabMap,
              color: c.tab == EditPathTab.map ? selected : null,
              onPressed: () => c.selectTab(EditPathTab.map),
            ),
            GlassGroupItem(
              icon: CupertinoIcons.slider_horizontal_3,
              semanticLabel: loc.editPathTabDetails,
              color: c.tab == EditPathTab.details ? selected : null,
              onPressed: () => c.selectTab(EditPathTab.details),
            ),
          ],
        ),
        const SizedBox(width: 8),
        // Plain glass with a blue checkmark: the amber "prominent" glass only
        // reads as amber over the map, and turns maroon over a dark page.
        GlassIconButton(
          icon: CupertinoIcons.checkmark,
          iconSize: 22,
          tooltip: loc.editPathSaveButton,
          color: c.modified
              ? selected
              : CupertinoColors.secondaryLabel.resolveFrom(context),
          // The package fades a disabled glass button to near invisible;
          // keep it drawn (grey) and ignore taps until there is a change.
          onPressed: () {
            if (c.modified && !c.saving) _save();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = context.watch<EditTripPathController>();

    return PopScope(
      canPop: !c.modified,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AdaptiveAppBar(
          title: loc.editPathTitle,
          // iOS 26 layout: title next to the back button, actions
          // trailing; a long title ends with an ellipsis.
          cupertinoLeadingTitle: true,
          onBack: () => Navigator.of(context).maybePop(),
          cupertinoTrailing: _trailing(c, loc),
        ),
        body: SafeArea(
          top: false,
          child: EditTripPathBody(onRouterHelp: _showRouterHelp),
        ),
      ),
    );
  }
}
