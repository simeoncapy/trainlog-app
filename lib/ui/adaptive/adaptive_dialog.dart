import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

enum AdaptiveDialogResult {
  primary,
  secondary,
  neutral,
  cancelled,
}

class AdaptiveDialogAction {
  final String label;
  final AdaptiveDialogResult result;

  /// Material: Elevated/TextButton style is decided in the builder below.
  /// Cupertino: will map to isDefaultAction/isDestructiveAction.
  final bool isDefault;
  final bool isDestructive;

  const AdaptiveDialogAction({
    required this.label,
    required this.result,
    this.isDefault = false,
    this.isDestructive = false,
  });

  static AdaptiveDialogAction ok(BuildContext context) => AdaptiveDialogAction(
        label: MaterialLocalizations.of(context).okButtonLabel,
        result: AdaptiveDialogResult.primary,
        isDefault: true,
      );

  static AdaptiveDialogAction cancel(BuildContext context) => AdaptiveDialogAction(
        label: MaterialLocalizations.of(context).cancelButtonLabel,
        result: AdaptiveDialogResult.cancelled,
      );
}

class AdaptiveDialog {
  /// Corner radius of the iOS platter of [showCustom], as the package's
  /// alert.
  static const double _customDialogRadius = 34;

  /// Whether the route on top of the root navigator is already a dialog: a
  /// Material alert ([DialogRoute]), the Liquid Glass alert or action sheet
  /// ([CupertinoDialogRoute], [showCustom] on iOS included), or a Cupertino
  /// modal popup (the classic action sheet).
  ///
  /// A dialog is not shown over another one. A page or a sheet on top does
  /// not count: a page pushed on the root navigator (settings, Geolog, the
  /// trip form) and a bottom sheet (trip details) show their own dialogs.
  /// "The root navigator can pop" was the former test, and hid them all.
  ///
  /// The route's class is tested, not [RawDialogRoute]: the Liquid Glass
  /// sheets are raw dialog routes too.
  static bool isDialogOnTop(BuildContext context) {
    final navigator = Navigator.maybeOf(context, rootNavigator: true);
    if (navigator == null) return false;
    Route<dynamic>? top;
    // Reads the current route without popping anything: the predicate
    // accepts the first route it is given.
    navigator.popUntil((route) {
      top = route;
      return true;
    });
    return top is DialogRoute ||
        top is CupertinoDialogRoute ||
        top is CupertinoModalPopupRoute;
  }

  static Future<AdaptiveDialogResult> show({
    required BuildContext context,
    String? title,
    required String message,

    /// Optional widget displayed under the message (e.g. a toggle).
    Widget? content,

    /// If null, uses loc.dialogueDefaultInfoTitle for title.
    /// If you want no title at all, pass title: "" (empty).
    List<AdaptiveDialogAction>? actions,

    /// iOS: for destructive confirmations, ActionSheet is often nicer.
    bool useActionSheetOnIOS = false,

    /// If true, tapping outside closes (Material: barrierDismissible; iOS AlertDialog: false by convention).
    bool barrierDismissible = false,
  }) async {
    // Never stack a dialog on another one: the request is dropped, as if
    // cancelled.
    if (isDialogOnTop(context)) return AdaptiveDialogResult.cancelled;

    final loc = AppLocalizations.of(context)!;

    final resolvedTitle = (title == null)
        ? loc.dialogueDefaultInfoTitle
        : title; // allow "" to mean "no title text"

    final resolvedActions = actions ??
        <AdaptiveDialogAction>[
          AdaptiveDialogAction.ok(context),
        ];

    if (AppPlatform.isApple) {
      if (useActionSheetOnIOS) {
        return _showCupertinoActionSheet(
          context: context,
          title: resolvedTitle,
          message: message,
          content: content,
          actions: resolvedActions,
          barrierDismissible: barrierDismissible,
        );
      }
      return _showCupertinoAlert(
        context: context,
        title: resolvedTitle,
        message: message,
        content: content,
        actions: resolvedActions,
      );
    }

    return _showMaterialAlert(
      context: context,
      title: resolvedTitle,
      message: message,
      content: content,
      actions: resolvedActions,
      barrierDismissible: barrierDismissible,
    );
  }

  /// Message text, optionally followed by extra content underneath.
  /// Cupertino surfaces have no Material ancestor, so the extra content is
  /// wrapped in a transparent Material to support Material widgets (switches…).
  static Widget _buildBody({
    required String message,
    required Widget? content,
    bool wrapContentInMaterial = false,
  }) {
    if (content == null) return Text(message);

    final extra = wrapContentInMaterial
        ? Material(type: MaterialType.transparency, child: content)
        : content;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        const SizedBox(height: 12),
        extra,
      ],
    );
  }

  // -----------------------
  // MATERIAL
  // -----------------------
  static Future<AdaptiveDialogResult> _showMaterialAlert({
    required BuildContext context,
    required String title,
    required String message,
    Widget? content,
    required List<AdaptiveDialogAction> actions,
    required bool barrierDismissible,
  }) async {
    final result = await showDialog<AdaptiveDialogResult>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) {
        return AlertDialog(
          title: title.isEmpty ? null : Text(title),
          content: _buildBody(message: message, content: content),
          actions: actions.map((a) {
            final isCancel = a.result == AdaptiveDialogResult.cancelled;

            // Style choices:
            // - Cancel: TextButton
            // - Destructive: ElevatedButton with error colors
            // - Default/Primary: ElevatedButton
            if (isCancel) {
              return TextButton(
                onPressed: () => Navigator.of(context, rootNavigator: true).pop(a.result),
                child: Text(a.label),
              );
            }

            if (a.isDestructive) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                onPressed: () => Navigator.of(context, rootNavigator: true).pop(a.result),
                child: Text(a.label),
              );
            }

            // Primary/neutral use ElevatedButton for “choice” emphasis
            return ElevatedButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(a.result),
              child: Text(a.label),
            );
          }).toList(),
        );
      },
    );

    return result ?? AdaptiveDialogResult.cancelled;
  }

  // -----------------------
  // CUPERTINO ALERT (the package's Liquid Glass alert platter)
  // -----------------------
  static Future<AdaptiveDialogResult> _showCupertinoAlert({
    required BuildContext context,
    required String title,
    required String message,
    Widget? content,
    required List<AdaptiveDialogAction> actions,
  }) async {
    final result = await lg.GlassDialog.show<AdaptiveDialogResult>(
      context: context,
      title: title.isEmpty ? null : title,
      message: message,
      content: content == null
          ? null
          : Material(type: MaterialType.transparency, child: content),
      actions: [
        for (final a in actions)
          lg.GlassDialogAction(
            label: a.label,
            isPrimary: a.isDefault,
            isDestructive: a.isDestructive,
            onPressed: () =>
                Navigator.of(context, rootNavigator: true).pop(a.result),
          ),
      ],
    );

    return result ?? AdaptiveDialogResult.cancelled;
  }

  // -----------------------
  // CUPERTINO ACTION SHEET (the package's Liquid Glass action sheet)
  // -----------------------
  static Future<AdaptiveDialogResult> _showCupertinoActionSheet({
    required BuildContext context,
    required String title,
    required String message,
    Widget? content,
    required List<AdaptiveDialogAction> actions,
    required bool barrierDismissible,
  }) async {
    // The package's sheet has no room for extra content: keep it an alert.
    if (content != null) {
      return _showCupertinoAlert(
        context: context,
        title: title,
        message: message,
        content: content,
        actions: actions,
      );
    }

    // iOS convention: Cancel is the sheet's own last button. The sheet
    // closes itself after an action, so the choice is kept rather than
    // popped.
    final cancel = actions
        .where((a) => a.result == AdaptiveDialogResult.cancelled)
        .firstOrNull;
    var result = AdaptiveDialogResult.cancelled;
    await lg.showGlassActionSheet<void>(
      context: context,
      title: title.isEmpty ? null : title,
      message: message.isEmpty ? null : message,
      barrierDismissible: barrierDismissible,
      showCancelButton: cancel != null,
      cancelLabel: cancel?.label ?? '',
      actions: [
        for (final a in actions)
          if (a.result != AdaptiveDialogResult.cancelled)
            lg.GlassActionSheetAction(
              label: a.label,
              style: a.isDestructive
                  ? lg.GlassActionSheetStyle.destructive
                  : lg.GlassActionSheetStyle.defaultStyle,
              onPressed: () => result = a.result,
            ),
      ],
    );

    return result;
  }

  // Convenience: confirm dialog
  static Future<bool> confirm({
    required BuildContext context,
    String? title,
    required String message,
    Widget? content,
    String? confirmLabel,
    bool destructive = false,
    bool useActionSheetOnIOS = true,
  }) async {
    final res = await show(
      context: context,
      title: title,
      message: message,
      content: content,
      useActionSheetOnIOS: useActionSheetOnIOS && destructive,
      actions: [
        AdaptiveDialogAction.cancel(context),
        AdaptiveDialogAction(
          label: confirmLabel ?? MaterialLocalizations.of(context).okButtonLabel,
          result: AdaptiveDialogResult.primary,
          isDefault: true,
          isDestructive: destructive,
        ),
      ],
    );

    return res == AdaptiveDialogResult.primary;
  }

  /// Confirms a deletion, the same way on every page. iOS: an action sheet
  /// with Delete in the destructive red and a separate Cancel, as Photos
  /// and Mail confirm a deletion; a tap outside cancels it. Material: the
  /// [confirm] alert, with [confirmLabel] (OK when null).
  static Future<bool> confirmDelete({
    required BuildContext context,
    String? title,
    required String message,
    String? confirmLabel,
  }) async {
    if (!AppPlatform.isApple) {
      return confirm(
        context: context,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        destructive: true,
        );
    }
    final loc = AppLocalizations.of(context)!;
    final result = await show(
      context: context,
      title: title,
      message: message,
      useActionSheetOnIOS: true,
      barrierDismissible: true,
      actions: [
        AdaptiveDialogAction(
          label: loc.deleteButton,
          result: AdaptiveDialogResult.primary,
          isDestructive: true,
        ),
        AdaptiveDialogAction(
          label: CupertinoLocalizations.of(context).cancelButtonLabel,
          result: AdaptiveDialogResult.cancelled,
          isDefault: true,
        ),
      ],
    );
    return result == AdaptiveDialogResult.primary;
  }

  /// Close the dialog shown by AdaptiveDialog (always uses rootNavigator).
  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.of(context, rootNavigator: true).pop(result);
  }

  /// Show a dialog/popup with a fully custom child.
  /// - Material: Dialog
  /// - iOS: a Liquid Glass platter, in the route of the package's alert
  ///
  /// iOS: the package's alert ([lg.GlassDialog]) writes its own title and
  /// message and always adds a row of one to three buttons, so a child that
  /// brings its own buttons (the changelog, the account deletion) would get
  /// a second row. The child is laid on the same material instead, the
  /// package's glass card, in a [CupertinoDialogRoute] as the alert.
  static Future<T?> showCustom<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    double maxWidth = 500,
    double maxHeightFactor = 0.6,
    EdgeInsetsGeometry insetPadding = const EdgeInsets.all(16),
  }) async {
    if (AppPlatform.isApple) {
      return Navigator.of(context, rootNavigator: true).push<T>(
        CupertinoDialogRoute<T>(
          context: context,
          barrierDismissible: barrierDismissible,
          builder: (ctx) {
            final maxH = MediaQuery.of(ctx).size.height * maxHeightFactor;
            // Stays clear of the keyboard, as the package's alert.
            return AnimatedPadding(
              padding: MediaQuery.viewInsetsOf(ctx),
              duration: const Duration(milliseconds: 100),
              curve: Curves.decelerate,
              child: SafeArea(
                child: Center(
                  child: Padding(
                    padding: insetPadding,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: maxWidth,
                        maxHeight: maxH,
                      ),
                      child: lg.GlassContainer.card(
                        useOwnLayer: true,
                        shape: const lg.LiquidRoundedSuperellipse(
                          borderRadius: _customDialogRadius,
                        ),
                        clipBehavior: Clip.antiAlias,
                        padding: EdgeInsets.zero,
                        // For the Material widgets of the child (text
                        // fields, ink).
                        child: Material(
                          color: Colors.transparent,
                          child: builder(ctx),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return showDialog<T>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: barrierDismissible,
      builder: (ctx) {
        final maxH = MediaQuery.of(ctx).size.height * maxHeightFactor;
        return Dialog(
          //insetPadding: insetPadding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: maxH,
            ),
            child: builder(ctx),
          ),
        );
      },
    );
  }
}
