import 'package:flutter/cupertino.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/material.dart' show Colors, Theme;
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/tokens/app_text_sizes.dart';

// The app's one iOS inset grouped list, built on liquid_glass_widgets:
// [AppListTile] is the package's [lg.GlassListTile] (press highlight, swipe
// actions, context menu) and [AppGroupedSection] its section card. The card
// is drawn here rather than by [lg.GlassGroupedSection] because the
// package's solid card has fixed system colours (#1C1C1E in dark mode), not
// the app's surface.
//
// The lists of items, the forms and the settings all use it. Their rows do
// not have the same measures (see the screenshots of the merge): they are
// the three looks of [AppListTile] ([AppListTile.new], [AppListTile.form],
// [AppListTile.settings]), not three widgets.

/// One button revealed by swiping an [AppListTile] to the left.
class SwipeAction {
  const SwipeAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.isDestructive = false,
    this.onFullSwipe,
  });

  final IconData icon;
  final String label;

  /// Runs on a tap of the button, and on a full swipe unless [onFullSwipe]
  /// is given.
  final VoidCallback onPressed;

  /// Runs instead of [onPressed] when the row is swiped all the way (only
  /// for the first action, the one against the edge). A Delete can skip its
  /// confirmation there, as in iOS Mail, and keep it on a tap.
  final VoidCallback? onFullSwipe;

  /// The button's tint; red when [isDestructive] and none is given.
  final Color? color;
  final bool isDestructive;
}

/// One action of an [AppListTile]'s context menu (long press).
class AppContextMenuAction {
  const AppContextMenuAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isDestructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isDestructive;
}

/// Coordinates the swipeable [AppListTile]s below it: one open at a time,
/// closed when the list scrolls.
class SwipeActionsScope extends StatelessWidget {
  const SwipeActionsScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => lg.GlassSwipeActionScope(child: child);
}

/// An inset grouped section: a solid card with big continuous corners in the
/// app's surface colour, hairlines between the rows (inset on both sides),
/// and each row told which corners it shares with the card, so its press
/// highlight, swipe buttons and context menu lift keep them. The hairlines
/// touching a row swiped open hide, as in Apple's lists.
class AppGroupedSection extends StatefulWidget {
  const AppGroupedSection({
    super.key,
    required this.children,
    this.dividerIndent = 16,
    this.hidesDivider,
  });

  final List<Widget> children;

  /// Start inset of the hairlines (where the rows' text starts): 16 for
  /// plain rows, more for rows that lead with an icon, as in iOS lists.
  final double dividerIndent;

  /// Says for a child that no hairline is drawn under it (e.g. a row whose
  /// legend is the next child).
  final bool Function(Widget child)? hidesDivider;

  /// Corner radius of the card (big continuous corners, as iOS 26 lists).
  static const double radius = 26;

  @override
  State<AppGroupedSection> createState() => _AppGroupedSectionState();
}

class _AppGroupedSectionState extends State<AppGroupedSection> {
  /// Rows swiped open (or being swiped).
  final Set<int> _open = {};

  void _setOpen(int index, bool open) {
    if (!mounted || _open.contains(index) == open) return;
    void apply() {
      if (!mounted) return;
      setState(() => open ? _open.add(index) : _open.remove(index));
    }

    // A row may report while the tree is building (e.g. closed on rebuild).
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  @override
  Widget build(BuildContext context) {
    const corner = Radius.circular(AppGroupedSection.radius);
    final separator = CupertinoColors.separator.resolveFrom(context);
    final children = widget.children;
    final surface = Theme.of(context).colorScheme.surface;
    // The card is painted row by row: under a row swiped open, the page
    // shows through (as in Reminders), around the buttons.
    final page = CupertinoTheme.of(context).scaffoldBackgroundColor;
    return ClipRSuperellipse(
      borderRadius: const BorderRadius.all(corner),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0)
              ColoredBox(
                color: surface,
                child: lg.GlassDivider(
                  indent: widget.dividerIndent,
                  endIndent: 16,
                  color:
                      _open.contains(i - 1) ||
                          _open.contains(i) ||
                          (widget.hidesDivider?.call(children[i - 1]) ?? false)
                      ? separator.withValues(alpha: 0)
                      : separator,
                ),
              ),
            ColoredBox(
              color: _open.contains(i) ? page : surface,
              child: lg.InheritedGlassSectionRow(
                corners: BorderRadius.vertical(
                  top: i == 0 ? corner : Radius.zero,
                  bottom: i == children.length - 1 ? corner : Radius.zero,
                ),
                child: _SectionRowSlot(
                  onOpenChanged: (open) => _setOpen(i, open),
                  child: children[i],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Lets a row of an [AppGroupedSection] report that it is swiped open.
class _SectionRowSlot extends InheritedWidget {
  const _SectionRowSlot({required this.onOpenChanged, required super.child});

  final ValueChanged<bool> onOpenChanged;

  static _SectionRowSlot? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SectionRowSlot>();

  @override
  bool updateShouldNotify(_SectionRowSlot oldWidget) => false;
}

/// The measures of one look of [AppListTile].
enum _TileLook {
  /// A list of items: the package's measures.
  list(minHeight: 0, verticalPadding: 12, leadingGap: 12),

  /// A form row: a short row with a 17 pt title.
  form(minHeight: 48, verticalPadding: 6, leadingGap: 12),

  /// A settings row: taller, with an icon square and a subtitle.
  settings(minHeight: 52, verticalPadding: 10, leadingGap: 14);

  const _TileLook({
    required this.minHeight,
    required this.verticalPadding,
    required this.leadingGap,
  });

  final double minHeight;
  final double verticalPadding;
  final double leadingGap;
}

/// A row of an [AppGroupedSection]: the package's [lg.GlassListTile] with
/// the app's fonts, swipe actions on the trailing side (the first one
/// against the edge, run by a full swipe) and a context menu on long press
/// (icons leading, as on iOS 26).
///
/// Three looks, which the screens had as three widgets:
/// - [AppListTile.new], a list of items: 16 pt semibold title (regular with
///   [boldTitle] false), a subtitle, the package's paddings;
/// - [AppListTile.form], a form row: 17 pt regular title, at least 48 pt
///   high;
/// - [AppListTile.settings], a settings row: an icon square, 17 pt title and
///   13 pt subtitle, at least 52 pt high, a grey trailing value.
class AppListTile extends StatefulWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.swipeActions = const [],
    this.contextMenuActions = const [],
    this.boldTitle = true,
    this.background,
  }) : _look = _TileLook.list,
       _title = null,
       _subtitle = null,
       enabled = true,
       destructive = false;

  /// A form row: [title] at 17 pt, an optional [leading] icon and a
  /// [trailing] control or [AppDisclosure].
  const AppListTile.form({
    super.key,
    required String title,
    this.leading,
    this.trailing,
    this.onTap,
  }) : _look = _TileLook.form,
       _title = title,
       _subtitle = null,
       title = const SizedBox.shrink(),
       subtitle = null,
       swipeActions = const [],
       contextMenuActions = const [],
       boldTitle = false,
       background = null,
       enabled = true,
       destructive = false;

  /// A settings row: [icon] (the coloured square), [title] and [subtitle],
  /// and a [trailing] whose plain text is grey. Not [enabled], it is greyed
  /// and inert; [destructive], its title is red.
  const AppListTile.settings({
    super.key,
    required Widget icon,
    required String title,
    String? subtitle,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
  }) : _look = _TileLook.settings,
       _title = title,
       _subtitle = subtitle,
       leading = icon,
       title = const SizedBox.shrink(),
       subtitle = null,
       swipeActions = const [],
       contextMenuActions = const [],
       boldTitle = false,
       background = null;

  final _TileLook _look;

  /// The title and subtitle of a form or settings row.
  final String? _title;
  final String? _subtitle;

  /// Settings row only: false greys the row and makes it inert.
  final bool enabled;

  /// Settings row only: a red title (e.g. "Delete account").
  final bool destructive;

  /// The package's iOS disclosure chevron, for [trailing].
  static Widget get chevron => lg.GlassListTile.chevron;

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final List<SwipeAction> swipeActions;
  final List<AppContextMenuAction> contextMenuActions;

  /// Semibold title (a list of items); regular for a plain menu row.
  final bool boldTitle;

  /// Fills the row instead of the section's surface (e.g. a selected row).
  /// Left out while the row is swiped open, so the page shows around the
  /// buttons as for the other rows.
  final Color? background;

  @override
  State<AppListTile> createState() => _AppListTileState();
}

class _AppListTileState extends State<AppListTile> {
  // The package runs the edge action with the same callback on a tap and on
  // a full swipe; its state still reads "full swipe" when a swipe runs it.
  var _swipeState = lg.GlassSwipeState.idle;

  void _onSwipeStateChanged(lg.GlassSwipeState state) {
    final wasIdle = _swipeState == lg.GlassSwipeState.idle;
    _swipeState = state;
    final isIdle = state == lg.GlassSwipeState.idle;
    if (widget.background == null || wasIdle == isIdle) return;
    void apply() {
      if (mounted) setState(() {});
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  /// The content of a form or settings row. The leading widget and the
  /// subtitle are laid out here, in the package tile's title: the package
  /// gives its own leading a fixed gap and a minimum width, and starts its
  /// subtitle under the leading, not under the title.
  Widget _formContent(BuildContext context) {
    final look = widget._look;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final disabled = CupertinoColors.tertiaryLabel.resolveFrom(context);
    final titleColor = !widget.enabled
        ? disabled
        : widget.destructive
        ? CupertinoColors.destructiveRed.resolveFrom(context)
        : label;
    final subtitle = widget._subtitle;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: look.minHeight - 2 * look.verticalPadding,
      ),
      child: Row(
        children: [
          if (widget.leading != null) ...[
            widget.leading!,
            SizedBox(width: look.leadingGap),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget._title!,
                  style: TextStyle(
                    fontSize: AppTextSizes.body,
                    color: titleColor,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: AppTextSizes.footnote,
                      color: widget.enabled ? secondary : disabled,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final look = widget._look;
    final isList = look == _TileLook.list;
    // The app's font, without San Francisco's tracking.
    final labelStyle = CupertinoTheme.of(
      context,
    ).textTheme.tabLabelTextStyle.copyWith(letterSpacing: 0);
    // A form or settings row keeps the text style around it (the package
    // replaces it by its title style).
    final ambient = DefaultTextStyle.of(context).style;
    Widget? trailing = widget.trailing;
    if (trailing != null && look == _TileLook.settings) {
      // A plain text value reads grey, at the title's size.
      trailing = DefaultTextStyle.merge(
        style: TextStyle(
          fontSize: AppTextSizes.body,
          color: widget.enabled
              ? CupertinoColors.secondaryLabel.resolveFrom(context)
              : CupertinoColors.tertiaryLabel.resolveFrom(context),
        ),
        child: trailing,
      );
    }
    final tile = lg.GlassListTile(
      leading: isList ? widget.leading : null,
      title: isList ? widget.title : _formContent(context),
      subtitle: widget.subtitle,
      trailing: trailing,
      onTap: widget.enabled ? widget.onTap : null,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: look.verticalPadding,
      ),
      // The row swiped open turns a little darker (lighter in dark mode), as
      // in Reminders: an opaque tint of the card, not the package's grey,
      // which reads as a grey slab on the app's cream.
      swipeBackgroundColor: Color.alphaBlend(
        CupertinoColors.systemFill.resolveFrom(context),
        Theme.of(context).colorScheme.surface,
      ),
      onSwipeStateChanged: (state) {
        _onSwipeStateChanged(state);
        _SectionRowSlot.maybeOf(
          context,
        )?.onOpenChanged(state != lg.GlassSwipeState.idle);
      },
      titleStyle: isList
          ? text.bodyLarge?.copyWith(
              fontWeight: widget.boldTitle ? FontWeight.w600 : FontWeight.w400,
              color: CupertinoColors.label.resolveFrom(context),
            )
          : ambient,
      subtitleStyle: text.bodyMedium?.copyWith(
        color: CupertinoColors.secondaryLabel.resolveFrom(context),
      ),
      trailingSwipeActions: [
        for (final a in widget.swipeActions)
          lg.GlassSwipeAction(
            icon: Icon(a.icon),
            label: Text(a.label, style: labelStyle),
            semanticLabel: a.label,
            backgroundColor: a.color,
            isDestructive: a.isDestructive,
            onTap: a.onFullSwipe == null
                ? a.onPressed
                : () => _swipeState == lg.GlassSwipeState.fullSwipeTrailing
                      ? a.onFullSwipe!()
                      : a.onPressed(),
          ),
      ],
      contextMenuActions: widget.contextMenuActions.isEmpty
          ? null
          : [
              for (final a in widget.contextMenuActions)
                lg.GlassContextMenuAction(
                  icon: Icon(a.icon),
                  isDestructive: a.isDestructive,
                  onPressed: a.onPressed,
                  child: Text(
                    a.label,
                    style: const TextStyle(letterSpacing: 0),
                  ),
                ),
            ],
    );
    // Always the same tree, so the tile keeps its swipe state when the
    // fill comes and goes.
    final background = widget.background;
    return ColoredBox(
      color: background == null || _swipeState != lg.GlassSwipeState.idle
          ? Colors.transparent
          : background,
      child: tile,
    );
  }
}

/// Trailing of a row that opens another view: an optional grey value, then
/// a small chevron. The value takes at most [maxWidthFactor] of the screen
/// width (less in the settings, whose rows lead with an icon).
class AppDisclosure extends StatelessWidget {
  const AppDisclosure({super.key, this.value, this.maxWidthFactor = 0.55});

  final String? value;
  final double maxWidthFactor;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * maxWidthFactor,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Flexible(
              child: Text(
                value!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppTextSizes.body,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
            ),
          const SizedBox(width: 6),
          Icon(
            CupertinoIcons.chevron_forward,
            size: AppTextSizes.subheadline,
            color: CupertinoColors.tertiaryLabel.resolveFrom(context),
          ),
        ],
      ),
    );
  }
}

/// Background of a section header pinned over a scrolling list: the page's
/// colour, and once rows scroll beneath it ([overlaps]) the package's
/// progressive blur (iOS 26 scroll edge effect) under a lighter wash.
class PinnedHeaderBackground extends StatelessWidget {
  const PinnedHeaderBackground({
    super.key,
    required this.overlaps,
    required this.child,
  });

  final bool overlaps;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final background = CupertinoTheme.of(context).scaffoldBackgroundColor;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (overlaps) const lg.ProgressiveBlur(maxSigma: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                background,
                background.withValues(alpha: overlaps ? 0.75 : 1),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
