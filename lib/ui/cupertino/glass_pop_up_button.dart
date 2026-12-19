import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_menu_parts.dart';
import 'package:trainlog_app/ui/tokens/app_text_sizes.dart';

/// One choice of a [GlassPopUpButton]. [dividerBefore] separates it from the
/// choices above (e.g. "Custom…").
class GlassMenuChoice<T> {
  const GlassMenuChoice({
    required this.value,
    required this.label,
    this.menuLabel,
    this.menuIcon,
    this.dividerBefore = false,
  });

  /// Optional icon on the trailing side of the menu item (iOS style).
  final IconData? menuIcon;

  final T value;

  /// Shown as the button's value.
  final String label;

  /// Shown in the menu when it differs (e.g. "Custom…" vs "Custom").
  final String? menuLabel;
  final bool dividerBefore;
}

/// iOS 26 "pop-up button": the current value with up/down chevrons, opening
/// a Liquid Glass menu ([AppGlassMenu]) that morphs out of it. The selected
/// choice carries a check mark.
///
/// [builder] places the button: it receives the button and the callback
/// that opens the menu (null when disabled), so a whole row can open it.
/// The value takes at most [maxWidthFactor] of the screen width.
class GlassPopUpButton<T> extends StatefulWidget {
  const GlassPopUpButton({
    super.key,
    required this.choices,
    required this.selected,
    required this.onChanged,
    required this.semanticLabel,
    required this.builder,
    this.enabled = true,
    this.menuWidth = 250,
    this.maxWidthFactor = 0.34,
  });

  final List<GlassMenuChoice<T>> choices;
  final T? selected;
  final ValueChanged<T> onChanged;
  final String semanticLabel;
  final bool enabled;
  final double menuWidth;
  final double maxWidthFactor;
  final Widget Function(BuildContext context, Widget button, VoidCallback? open)
  builder;

  @override
  State<GlassPopUpButton<T>> createState() => _GlassPopUpButtonState<T>();
}

class _GlassPopUpButtonState<T> extends State<GlassPopUpButton<T>> {
  final lg.GlassMenuController _menu = lg.GlassMenuController();

  /// The choices as menu sections: a new one at each [dividerBefore].
  List<AppMenuSection> _sections() {
    final sections = <List<AppMenuEntry>>[[]];
    final label = CupertinoColors.label.resolveFrom(context);
    for (final c in widget.choices) {
      if (c.dividerBefore && sections.last.isNotEmpty) sections.add([]);
      final text = c.menuLabel ?? c.label;
      sections.last.add(
        AppMenuEntry(
          label: text,
          // Only long labels get a second line.
          maxLines: text.length > 30 ? 2 : 1,
          checked: c.value == widget.selected,
          trailing: c.menuIcon == null
              ? null
              : Icon(c.menuIcon, size: 18, color: label),
          onTap: () => widget.onChanged(c.value),
        ),
      );
    }
    return [for (final entries in sections) AppMenuSection(entries: entries)];
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.choices
        .where((c) => c.value == widget.selected)
        .map((c) => c.label)
        .firstOrNull;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final width = MediaQuery.sizeOf(context).width;

    final trigger = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width * widget.maxWidthFactor),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                current ?? '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(fontSize: AppTextSizes.body, color: secondary),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              CupertinoIcons.chevron_up_chevron_down,
              size: 14,
              color: secondary,
            ),
          ],
        ),
      ),
    );

    if (!widget.enabled) return widget.builder(context, trigger, null);

    final button = AppGlassMenu(
      controller: _menu,
      trigger: trigger,
      // Wider for long labels (e.g. path display order).
      menuWidth:
          widget.choices.any((c) => (c.menuLabel ?? c.label).length > 24)
          ? width - 48
          : widget.menuWidth,
      semanticLabel: widget.semanticLabel,
      sections: _sections(),
    );
    return widget.builder(context, button, _menu.open);
  }
}

/// A form row ([AppListTile.form]) whose value is a [GlassPopUpButton]; the
/// whole row opens the menu.
class GlassFormMenuRow<T> extends StatelessWidget {
  const GlassFormMenuRow({
    super.key,
    required this.title,
    required this.choices,
    required this.selected,
    required this.onChanged,
    this.menuWidth = 250,
  });

  final String title;
  final List<GlassMenuChoice<T>> choices;
  final T selected;
  final ValueChanged<T> onChanged;
  final double menuWidth;

  @override
  Widget build(BuildContext context) {
    return GlassPopUpButton<T>(
      choices: choices,
      selected: selected,
      onChanged: onChanged,
      semanticLabel: title,
      menuWidth: menuWidth,
      maxWidthFactor: 0.55,
      builder: (context, button, open) =>
          AppListTile.form(title: title, onTap: open, trailing: button),
    );
  }
}
