import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme, ThemeData, Brightness;
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_text_sizes.dart';

// Apple-only building blocks of the iOS 26 filter sheets (map filter, trips
// search & filter). Android keeps its own Material widgets.

/// iOS 26 sheet bar: a glass close button (✕) on the leading side, the title
/// centred, a glass reset button (↺, `arrow.counterclockwise`) on the
/// trailing side.
class GlassSheetHeader extends StatelessWidget {
  const GlassSheetHeader({
    super.key,
    required this.title,
    required this.onClose,
    this.onReset,
    required this.closeTooltip,
    this.resetTooltip,
    this.subtitle,
  });

  final String title;

  /// A line under the title, e.g. how many trips the filters keep.
  final String? subtitle;
  final VoidCallback onClose;
  final VoidCallback? onReset;
  final String closeTooltip;

  /// Null for a sheet with nothing to reset: no button.
  final String? resetTooltip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
      child: Row(
        children: [
          GlassIconButton(
            icon: CupertinoIcons.xmark,
            tooltip: closeTooltip,
            onPressed: onClose,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppTextSizes.body,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.label.resolveFrom(context),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CupertinoColors.secondaryLabel.resolveFrom(
                          context,
                        ),
                        letterSpacing: 0,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (resetTooltip case final tooltip?)
            GlassIconButton(
              icon: CupertinoIcons.arrow_counterclockwise,
              tooltip: tooltip,
              onPressed: onReset,
            )
          else
            // As wide as the ✕, to keep the title centred.
            const SizedBox(width: 44),
        ],
      ),
    );
  }
}

/// The sheet's main action: a full-width amber capsule with a leading icon
/// and the liquid press response. With a [tint], a secondary action beside
/// it instead: the capsule tinted with that colour, its text in it (e.g.
/// Delete, tinted red). Not [filled], no fill at all: an amber icon and
/// label on the glass under it (the Geolog page's glass bar).
class GlassPrimaryButton extends StatelessWidget {
  const GlassPrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tint,
    this.filled = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? tint;
  final bool filled;

  static const double height = 50;

  @override
  Widget build(BuildContext context) {
    // The package's solid surface (no glass shader): the tinted glass of
    // the package rendered too yellow in light mode and red-orange in dark,
    // with poor contrast, so the main action is a flat amber capsule.
    final tint = this.tint;
    final plain = !filled && tint == null;
    final fg = plain ? AppColors.amber : tint ?? AppColors.navy;
    final enabled = onPressed != null;
    return lg.GlassButton.custom(
      onTap: onPressed ?? () {},
      enabled: enabled,
      label: label,
      height: height,
      width: double.infinity,
      shape: const lg.LiquidRoundedSuperellipse(borderRadius: height / 2),
      surfaceStyle: lg.GlassSurfaceStyle.solid,
      style: plain
          ? lg.GlassButtonStyle.transparent
          : lg.GlassButtonStyle.prominent,
      color: plain
          ? null
          : tint == null
          ? AppColors.amber
          : tint.withValues(alpha: 0.16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: fg),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppTextSizes.body,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section label of a filter sheet with an optional trailing text action
/// (e.g. "Select All").
class GlassFilterSectionHeader extends StatelessWidget {
  const GlassFilterSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: AppTextSizes.subheadline,
                fontWeight: FontWeight.w600,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
          ),
          if (actionLabel != null)
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              minimumSize: const Size(0, 30),
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: TextStyle(
                  fontSize: AppTextSizes.subheadline,
                  color: CupertinoTheme.of(context).primaryColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One iOS filter capsule: fully rounded, no border, grey when off and filled
/// when on (as in Maps, Photos or the App Store).
///
/// [selectedColor] fills it when selected (its text turns white or navy for
/// contrast). [leadingColor] tints the leading icon while unselected, so a
/// vehicle keeps its map colour. [outlined] draws a thin solid outline when
/// unselected (used for future years). [expand] centres the content and lets
/// the capsule fill its cell (aligned grids).
///
/// The plain capsule is the package's [lg.GlassChip] on its solid surface.
/// The package's chip has no outline, no trailing icon and cannot centre or
/// scale its content in a fixed cell, so an [outlined], [expand]ed or
/// [trailing] capsule is drawn here, to the same measures. The contrast
/// colour over [selectedColor] is worked out here in both cases (the chip
/// takes the colours it is given).
class FilterCapsule extends StatelessWidget {
  const FilterCapsule({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.leadingColor,
    this.selectedColor,
    this.outlined = false,
    this.expand = false,
    this.semanticLabel,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? leading;

  /// Small icon after the label (e.g. a chevron on a capsule opening a menu).
  final IconData? trailing;
  final Color? leadingColor;
  final Color? selectedColor;
  final bool outlined;
  final bool expand;
  final String? semanticLabel;

  static const double height = 34;

  @override
  Widget build(BuildContext context) {
    final fill = selectedColor ?? AppColors.amber;
    final onFill = ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
        ? CupertinoColors.white
        : AppColors.navy;
    final label_ = CupertinoColors.label.resolveFrom(context);
    final bg = selected
        ? fill
        : CupertinoColors.tertiarySystemFill.resolveFrom(context);
    final fg = selected ? onFill : label_;
    final iconColor = selected ? onFill : (leadingColor ?? label_);

    final text = Text(
      label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: AppTextSizes.subheadline,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        color: fg,
      ),
    );
    final icon = leading == null
        ? null
        : [Icon(leading, size: 15, color: iconColor), const SizedBox(width: 5)];

    // Expanded (grid cell): natural-size row scaled down to fit the cell.
    // Otherwise (Wrap): the capsule hugs its content.
    final Widget content = expand
        ? FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [...?icon, text],
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...?icon,
              Flexible(child: text),
              if (trailing != null) ...[
                const SizedBox(width: 4),
                Icon(trailing, size: 13, color: fg),
              ],
            ],
          );

    if (!outlined && !expand && trailing == null) {
      return SizedBox(
        height: height,
        child: lg.GlassChip(
          label: label,
          semanticLabel: semanticLabel,
          onTap: onTap,
          selected: selected,
          selectedColor: fill,
          color: bg,
          surfaceStyle: lg.GlassSurfaceStyle.solid,
          icon: leading == null ? null : Icon(leading),
          iconSize: 15,
          iconColor: iconColor,
          spacing: 5,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          labelStyle: text.style,
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: height,
          width: expand ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: expand ? 6 : 13),
          alignment: expand ? Alignment.center : null,
          decoration: ShapeDecoration(
            color: bg,
            shape: StadiumBorder(
              side: outlined && !selected
                  ? BorderSide(
                      color: isDark
                          ? AppColors.iosOutlineDark
                          : AppColors.iosOutlineLight,
                    )
                  : BorderSide.none,
            ),
          ),
          child: content,
        ),
      ),
    );
  }
}

/// iOS page dots (UIPageControl without the capsule), tappable.
///
/// Hand-made: the package's `GlassPageControl` is the iOS 26 control, its
/// dots held in a glass capsule; under the pages of a filter sheet the dots
/// sit bare on the sheet.
class FilterPageDots extends StatelessWidget {
  const FilterPageDots({
    super.key,
    required this.count,
    required this.current,
    required this.onSelect,
  });

  final int count;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final on = CupertinoColors.label.resolveFrom(context).withValues(alpha: 0.75);
    final off = CupertinoColors.label.resolveFrom(context).withValues(alpha: 0.22);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == current ? on : off,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// iOS compact date button (as in Calendar): grey rounded rectangle holding
/// the date, tinted when set ([tinted]; the label colour otherwise, as the
/// system picker). [onClear] adds a small clear button after it.
///
/// Hand-made: the package's compact picker (`GlassDatePicker.compact`) is a
/// button that always holds a date and opens the package's own calendar or
/// wheels. These rows also show a date that is not set yet, clear it, write
/// the date in the app's formats, and open the app's popovers
/// (`showGlassDatePopover`, the time wheels), so only the button is drawn.
class GlassDateButton extends StatelessWidget {
  const GlassDateButton({
    super.key,
    required this.text,
    required this.isSet,
    required this.onTap,
    this.onClear,
    this.tinted = true,
  });

  final String text;
  final bool isSet;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final tint = CupertinoTheme.of(context).primaryColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: ShapeDecoration(
              color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
              shape: const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(9)),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: AppTextSizes.body,
                color: !isSet
                    ? CupertinoColors.secondaryLabel.resolveFrom(context)
                    : tinted
                    ? tint
                    : CupertinoColors.label.resolveFrom(context),
              ),
            ),
          ),
        ),
        if (onClear != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClear,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Icon(
                CupertinoIcons.xmark_circle_fill,
                size: 20,
                color: CupertinoColors.tertiaryLabel.resolveFrom(context),
              ),
            ),
          ),
      ],
    );
  }
}
