import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_controller.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_path_body.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';

/// The path editor, Material view (Android): the Map / Details tabs as the
/// app bar's title and, once the route differs from the one the page opened
/// with, a filled Save button. State and actions are in
/// [EditTripPathController].
class EditTripPathMaterialView extends StatefulWidget {
  const EditTripPathMaterialView({super.key});

  @override
  State<EditTripPathMaterialView> createState() =>
      _EditTripPathMaterialViewState();
}

class _EditTripPathMaterialViewState extends State<EditTripPathMaterialView> {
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
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(loc.editPathExitDialogTitle),
        content: Text(loc.editPathExitDialogContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(loc.editPathExitDialogConfirm),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  void _showRouterHelp() {
    final loc = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(loc.helpTitle),
        content: SingleChildScrollView(child: Text(loc.addTripPathHelp)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = context.watch<EditTripPathController>();

    final tabs = Semantics(
      label: loc.editPathTitle,
      child: AdaptiveSegmentedButton.build<EditPathTab>(
        context: context,
        showSelectedIcon: false,
        segments: [
          AdaptiveSegmentedButtonSegment(
            value: EditPathTab.map,
            icon: const Icon(Icons.map_outlined),
            label: Text(loc.editPathTabMap),
          ),
          AdaptiveSegmentedButtonSegment(
            value: EditPathTab.details,
            icon: const Icon(Icons.tune),
            label: Text(loc.editPathTabDetails),
          ),
        ],
        selectedValue: c.tab,
        onChanged: c.selectTab,
      ),
    );

    return PopScope(
      canPop: !c.modified,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: tabs,
          actions: [
            if (c.modified)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilledButton(
                  onPressed: c.saving ? null : _save,
                  child: Text(loc.editPathSaveButton),
                ),
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: EditTripPathBody(onRouterHelp: _showRouterHelp),
        ),
      ),
    );
  }
}
