import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:trainlog_app/ui/tokens/app_theme.dart';

/// Room the floating glass bar of the wizard takes at the bottom of a step,
/// so the last row of a step scrolls above it. Set by the wizard view.
class AddTripBarInset extends InheritedWidget {
  const AddTripBarInset({
    super.key,
    required this.height,
    required super.child,
  });

  final double height;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AddTripBarInset>()?.height ??
      0;

  @override
  bool updateShouldNotify(AddTripBarInset oldWidget) =>
      oldWidget.height != height;
}

/// One step of the iOS wizard: the large title (Space Grotesk bold) and its
/// optional subtitle, then [children], scrolling above the glass bar.
class AddTripStepPage extends StatelessWidget {
  const AddTripStepPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.keepChildrenAlive = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// Builds every child even off screen (a web view that must keep its
  /// state while scrolled away), instead of a lazy list.
  final bool keepChildrenAlive;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.fromLTRB(
      16,
      8,
      16,
      AddTripBarInset.of(context) + 16,
    );
    final content = [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          title,
          style: CupertinoTheme.of(context).textTheme.navLargeTitleTextStyle,
        ),
      ),
      if (subtitle != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
              letterSpacing: 0,
            ),
          ),
        ),
      const SizedBox(height: 20),
      ...children,
    ];
    if (keepChildrenAlive) {
      return SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: content,
        ),
      );
    }
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: padding,
      children: content,
    );
  }
}

/// Title of a group of rows: as written, Space Grotesk bold, amber (the
/// app's iOS section titles).
class AddTripSectionTitle extends StatelessWidget {
  const AddTripSectionTitle(
    this.text, {
    super.key,
    this.leading,
    this.trailing,
  });

  final String text;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleMedium
                  ?.merge(AppTheme.displayFont)
                  .copyWith(color: theme.colorScheme.primary, letterSpacing: 0),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Grey footnote under a group of rows.
class AddTripFootnote extends StatelessWidget {
  const AddTripFootnote(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: color ?? CupertinoColors.secondaryLabel.resolveFrom(context),
          letterSpacing: 0,
        ),
      ),
    );
  }
}
