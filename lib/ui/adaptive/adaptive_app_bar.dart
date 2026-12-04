import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/adaptive/widget/adaptive_app_bar_square_button.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

/// The app bar of a pushed page: a Material [AppBar], or on iOS a bar that
/// blends into the page with glass buttons.
///
/// iOS: not the package's `GlassAppBar`. Tried side by side (same height,
/// padding, title style and glass buttons): it draws the same bar, but a
/// long title is cut on one line and runs against the buttons without a
/// gap, where this one wraps it, and [CupertinoNavigationBar] also brings
/// the title's transition between routes. Not identical, so not switched.
class AdaptiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  /// Optional rich title rendered instead of [title] (e.g. a flag + name row).
  /// When provided, [title] is ignored for display.
  final Widget? titleWidget;
  final VoidCallback? onBack;
  final List<Widget> materialActions;
  final Widget? cupertinoTrailing; // use this if you want iOS-style trailing

  /// iOS only: show the title on the leading side, next to the back button,
  /// instead of centred (iOS 26 toolbars with several trailing items).
  final bool cupertinoLeadingTitle;

  const AdaptiveAppBar({
    super.key,
    required this.title,
    this.titleWidget,
    this.onBack,
    this.materialActions = const [],
    this.cupertinoTrailing,
    this.cupertinoLeadingTitle = false,
  });

  @override
  Size get preferredSize => Size.fromHeight(
        AppPlatform.isApple
            ? kMinInteractiveDimensionCupertino + 8
            : kToolbarHeight,
      );

  /// Square back button matching the size used by [AdaptiveAppBarSquareButton]
  /// elsewhere (e.g. the menu page top bar).
  Widget _backButton(BuildContext context) {
    return AdaptiveAppBarSquareButton(
      icon: Icons.chevron_left,
      onPressed: onBack!,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    );
  }

  /// iOS 26 bar with the title on the leading side: back button, title
  /// (ellipsized when the trailing items need the room), then trailing.
  Widget _leadingTitleBar(BuildContext context) {
    final cupertino = CupertinoTheme.of(context);
    return ColoredBox(
      color: cupertino.scaffoldBackgroundColor,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: preferredSize.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                if (onBack != null) ...[
                  GlassIconButton(
                    icon: CupertinoIcons.chevron_back,
                    size: 40,
                    onPressed: onBack,
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: DefaultTextStyle(
                    style: cupertino.textTheme.navTitleTextStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: titleWidget ?? Text(title),
                  ),
                ),
                if (cupertinoTrailing != null) ...[
                  const SizedBox(width: 8),
                  cupertinoTrailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isApple && cupertinoLeadingTitle) {
      return _leadingTitleBar(context);
    }
    if (AppPlatform.isApple) {
      // iOS 26: no hairline, the bar blends into the page and its controls
      // float as glass buttons.
      return CupertinoNavigationBar(
        backgroundColor: CupertinoTheme.of(context).scaffoldBackgroundColor,
        border: null,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        middle: titleWidget ?? Text(title),
        leading: onBack == null
            ? null
            : Center(
                widthFactor: 1,
                child: GlassIconButton(
                  icon: CupertinoIcons.chevron_back,
                  size: 40,
                  onPressed: onBack,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                ),
              ),
        trailing: cupertinoTrailing,
      );
    }

    return AppBar(
      title: titleWidget ?? Text(title),
      leading: onBack == null ? null : Center(child: _backButton(context)),
      actions: materialActions,
    );
  }
}
