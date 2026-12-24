import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:trainlog_app/ui/cupertino/app_large_title.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';

/// An iOS page that draws its own header, as the inbox and the ranking's
/// pages do: a round glass back button and the [trailing] glass actions, the
/// large title with an optional [subtitle], then the scrolling [slivers].
class GlassBarePage extends StatelessWidget {
  const GlassBarePage({
    super.key,
    required this.title,
    required this.slivers,
    this.titleLeading,
    this.subtitle,
    this.trailing,
    this.onRefresh,
  });

  final String title;

  /// Drawn before the title (a tag's colour, a ticket's logo).
  final Widget? titleLeading;
  final String? subtitle;
  final Widget? trailing;
  final Future<void> Function()? onRefresh;
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ColoredBox(
      color: CupertinoDynamicColor.resolve(
        CupertinoTheme.of(context).scaffoldBackgroundColor,
        context,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: media.padding.top),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                GlassIconButton(
                  icon: CupertinoIcons.chevron_back,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                ?trailing,
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 16, 0),
            child: Row(
              children: [
                if (titleLeading != null) ...[
                  titleLeading!,
                  const SizedBox(width: 10),
                ],
                Expanded(child: AppLargeTitle(title)),
              ],
            ),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
              child: Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  letterSpacing: 0,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                if (onRefresh != null)
                  CupertinoSliverRefreshControl(onRefresh: onRefresh),
                ...slivers,
                SliverPadding(
                  padding: EdgeInsets.only(bottom: media.padding.bottom + 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A message in place of the page's content: loading, empty, failed.
class GlassPageMessage extends StatelessWidget {
  const GlassPageMessage(this.text, {super.key});

  /// Null while loading.
  final String? text;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
      child: Center(
        child: text == null
            ? const CupertinoActivityIndicator()
            : Text(
                text!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  letterSpacing: 0,
                ),
              ),
      ),
    ),
  );
}

/// A titled group of such a page, with the iOS section title (as written,
/// Space Grotesk bold, amber).
class GlassPageSection extends StatelessWidget {
  const GlassPageSection({
    super.key,
    this.title,
    this.trailing,
    required this.child,
  });

  final String? title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) GlassPageSectionTitle(title!, trailing: trailing),
            child,
          ],
        ),
      ),
    );
  }
}

class GlassPageSectionTitle extends StatelessWidget {
  const GlassPageSectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleMedium
                  ?.merge(AppTheme.displayFont)
                  .copyWith(color: theme.colorScheme.primary, letterSpacing: 0),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// The content of an iOS form sheet (`showAppleFormSheet`): ✕, the title and
/// an amber ✓ that saves, level with the grab handle, over the scrolling
/// [children], kept above the keyboard.
class GlassFormSheet extends StatelessWidget {
  const GlassFormSheet({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    required this.saveLabel,
    this.isSaving = false,
  });

  final String title;
  final List<Widget> children;

  /// Null while the form cannot be saved.
  final VoidCallback? onSave;
  final String saveLabel;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
          child: Row(
            children: [
              GlassIconButton(
                icon: CupertinoIcons.xmark,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CupertinoTheme.of(
                    context,
                  ).textTheme.navTitleTextStyle,
                ),
              ),
              if (isSaving)
                const SizedBox.square(
                  dimension: 44,
                  child: CupertinoActivityIndicator(),
                )
              else
                Opacity(
                  opacity: onSave == null ? 0.4 : 1,
                  child: GlassIconButton(
                    icon: CupertinoIcons.checkmark,
                    tooltip: saveLabel,
                    prominent: true,
                    onPressed: onSave,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              MediaQuery.viewInsetsOf(context).bottom +
                  MediaQuery.paddingOf(context).bottom +
                  24,
            ),
            children: children,
          ),
        ),
      ],
    );
  }
}
