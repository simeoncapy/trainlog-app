import 'package:flutter/material.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';

/// Asks before a form page with unsaved changes closes, whichever way it is
/// closed (its ✕, the Android back button): an alert on Android, the Liquid
/// Glass action sheet on iOS, with "Discard changes" in red.
///
/// [needsConfirmation] is read when the page is about to close, so it sees
/// the form as it is then. A page that pops itself (after a save) is not
/// asked about.
class DiscardChangesScope extends StatelessWidget {
  const DiscardChangesScope({
    super.key,
    required this.needsConfirmation,
    required this.child,
  });

  final bool Function() needsConfirmation;
  final Widget child;

  /// The confirmation alone: true when the user chose to discard.
  static Future<bool> confirm(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;
    final result = await AdaptiveDialog.show(
      context: context,
      title: loc.discardChangesTitle,
      message: loc.discardChangesMessage,
      useActionSheetOnIOS: true,
      barrierDismissible: true,
      // These pages sit on the root navigator, which can therefore always
      // pop: without this the confirmation would silently be skipped.
      skipWhenRootCanPop: false,
      actions: [
        AdaptiveDialogAction(
          label: loc.discardChangesKeepEditing,
          result: AdaptiveDialogResult.cancelled,
        ),
        AdaptiveDialogAction(
          label: loc.discardChangesConfirm,
          result: AdaptiveDialogResult.primary,
          isDestructive: true,
        ),
      ],
    );
    return result == AdaptiveDialogResult.primary;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      // Changes are not tracked as they happen (text fields write straight
      // into the form), so every pop asked for is checked here.
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (needsConfirmation() && !await confirm(context)) return;
        navigator.pop(result);
      },
      child: child,
    );
  }
}
