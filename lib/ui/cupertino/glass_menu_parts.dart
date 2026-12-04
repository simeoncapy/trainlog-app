import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_text_sizes.dart';

/// One choice of a Liquid Glass menu: a check mark when [checked], the
/// [label], and an optional [trailing] icon. With a [leading] icon (e.g. the
/// vehicles' icons), the icon takes the leading slot and the check mark
/// moves to the trailing side.
class AppMenuEntry {
  const AppMenuEntry({
    required this.label,
    required this.onTap,
    this.checked = false,
    this.trailing,
    this.leading,
    this.subtitle,
    this.submenu,
    this.maxLines = 1,
  });

  /// An entry opening a submenu (e.g. "Year" in a filter menu), showing the
  /// current choice as its [subtitle].
  const AppMenuEntry.submenu({
    required this.label,
    required List<AppMenuSection> this.submenu,
    this.subtitle,
    this.leading,
  })  : onTap = _noop,
        checked = false,
        trailing = null,
        maxLines = 1;

  static void _noop() {}

  final String label;
  final VoidCallback onTap;
  final bool checked;
  final Widget? trailing;
  final Widget? leading;

  /// Smaller text under the label.
  final String? subtitle;

  /// The choices opened by this entry, on a card over the menu.
  final List<AppMenuSection>? submenu;

  /// Lines the label may take. The menu sizes each item from it, so only a
  /// long label asks for two (else an empty band shows under the item).
  final int maxLines;
}

/// A group of [AppMenuEntry]s, with an optional caption above it (as in the
/// sort menus of Files or Mail). Sections are separated by a divider.
class AppMenuSection {
  const AppMenuSection({this.title, required this.entries});

  final String? title;
  final List<AppMenuEntry> entries;
}

/// The items of every Liquid Glass menu of the app, built from [sections]:
/// the one place that says how a choice looks (17 pt label, the check mark
/// in a leading slot so the labels line up, the caption of a section).
///
/// [checkSlot] false leaves the leading slot out, for a menu of plain
/// actions where nothing is ever checked.
List<Widget> buildAppMenuItems(
  BuildContext context,
  List<AppMenuSection> sections, {
  bool checkSlot = true,
}) {
  final label = CupertinoColors.label.resolveFrom(context);
  final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
  final caption = Theme.of(context).textTheme.bodySmall?.copyWith(
    color: secondary,
    letterSpacing: 0,
  );
  const check = Icon(CupertinoIcons.checkmark, size: AppTextSizes.body);
  return [
    for (var i = 0; i < sections.length; i++) ...[
      if (i > 0) const lg.GlassMenuDivider(),
      if (sections[i].title != null)
        // The package's caption is upper case; iOS menus write it as is.
        lg.GlassMenuLabel(
          height: 28,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(sections[i].title!, style: caption),
          ),
        ),
      for (final e in sections[i].entries)
        lg.GlassMenuItem(
          title: e.label,
          maxLines: e.maxLines,
          titleStyle: TextStyle(fontSize: AppTextSizes.body, color: label),
          subtitle: e.subtitle,
          subtitleStyle: e.subtitle == null
              ? null
              : TextStyle(fontSize: AppTextSizes.menuSubtitle, color: secondary),
          submenu: e.submenu == null
              ? null
              : buildAppMenuItems(context, e.submenu!, checkSlot: checkSlot),
          // Same slot width with or without the check, so labels line up.
          icon: checkSlot
              ? SizedBox(
                  width: 20,
                  child: e.leading != null
                      ? Center(child: e.leading)
                      : e.checked
                      ? check
                      : null,
                )
              : null,
          iconSize: AppTextSizes.body,
          trailing: e.submenu != null
              ? null
              : e.leading != null && e.checked
              ? check
              : e.trailing,
          semanticsChecked: checkSlot ? e.checked : null,
          onTap: e.onTap,
        ),
    ],
  ];
}

/// The app's Liquid Glass menu: the package's [lg.GlassMenu] morphing out of
/// its trigger, with the app's measures and the items of
/// [buildAppMenuItems]. Every menu of the iOS views is one of these.
///
/// Give the [trigger], or a [triggerBuilder] for a control that opens the
/// menu itself (a button with its own press response). A [controller] lets
/// something else open it too (a whole row).
class AppGlassMenu extends StatelessWidget {
  const AppGlassMenu({
    super.key,
    required this.sections,
    this.trigger,
    this.triggerBuilder,
    this.controller,
    this.semanticLabel,
    this.triggerSemanticLabel,
    this.menuWidth = 250,
    this.alignment = lg.GlassMenuAlignment.topRight,
    this.checkSlot = true,
  }) : assert(trigger != null || triggerBuilder != null);

  final List<AppMenuSection> sections;
  final Widget? trigger;
  final Widget Function(BuildContext context, VoidCallback toggle)?
  triggerBuilder;
  final lg.GlassMenuController? controller;

  /// Names the open menu for screen readers.
  final String? semanticLabel;

  /// Names the trigger, when it does not name itself.
  final String? triggerSemanticLabel;
  final double menuWidth;

  /// The corner of the trigger the menu grows from.
  final lg.GlassMenuAlignment alignment;

  /// See [buildAppMenuItems].
  final bool checkSlot;

  @override
  Widget build(BuildContext context) {
    return lg.GlassMenu(
      controller: controller,
      semanticLabel: triggerSemanticLabel,
      trigger: trigger,
      triggerBuilder: triggerBuilder,
      menuWidth: menuWidth,
      menuAlignment: alignment,
      autoAdjustToScreen: true,
      menuPadding: const EdgeInsets.all(12),
      menuSemanticLabel: semanticLabel,
      items: buildAppMenuItems(context, sections, checkSlot: checkSlot),
    );
  }
}

/// A [FilterCapsule] with a chevron that opens a Liquid Glass menu morphing
/// out of it (e.g. the Ranking page's "Vehicle" category).
class GlassMenuCapsule extends StatelessWidget {
  const GlassMenuCapsule({
    super.key,
    required this.label,
    required this.selected,
    required this.sections,
    required this.semanticLabel,
    this.leading,
    this.leadingColor,
    this.selectedColor,
    this.menuWidth = 230,
  });

  final String label;
  final bool selected;
  final List<AppMenuSection> sections;
  final String semanticLabel;
  final IconData? leading;
  final Color? leadingColor;
  final Color? selectedColor;
  final double menuWidth;

  @override
  Widget build(BuildContext context) {
    return AppGlassMenu(
      sections: sections,
      semanticLabel: semanticLabel,
      menuWidth: menuWidth,
      alignment: lg.GlassMenuAlignment.topLeft,
      triggerBuilder: (context, toggle) => FilterCapsule(
        label: label,
        selected: selected,
        onTap: toggle,
        leading: leading,
        leadingColor: leadingColor,
        selectedColor: selectedColor,
        trailing: CupertinoIcons.chevron_down,
        semanticLabel: semanticLabel,
      ),
    );
  }
}

/// An icon for a [GlassButtonGroup] that opens a Liquid Glass menu (e.g. the
/// sort menu of a navigation bar).
class GlassMenuGroupItem extends StatelessWidget {
  const GlassMenuGroupItem({
    super.key,
    required this.icon,
    required this.sections,
    required this.semanticLabel,
    this.menuWidth = 250,
  });

  final IconData icon;
  final List<AppMenuSection> sections;
  final String semanticLabel;
  final double menuWidth;

  @override
  Widget build(BuildContext context) {
    return AppGlassMenu(
      sections: sections,
      semanticLabel: semanticLabel,
      triggerSemanticLabel: semanticLabel,
      menuWidth: menuWidth,
      trigger: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Icon(
          icon,
          size: 20,
          color: CupertinoColors.label.resolveFrom(context),
        ),
      ),
    );
  }
}

/// A round glass icon button (the app's [GlassIconButton], 44 pt) that opens
/// a Liquid Glass menu, for a single action where a [GlassButtonGroup] of one
/// item would be a narrow capsule.
class GlassMenuIconButton extends StatelessWidget {
  const GlassMenuIconButton({
    super.key,
    required this.icon,
    required this.sections,
    required this.semanticLabel,
    this.menuWidth = 250,
  });

  final IconData icon;
  final List<AppMenuSection> sections;
  final String semanticLabel;
  final double menuWidth;

  @override
  Widget build(BuildContext context) {
    return AppGlassMenu(
      sections: sections,
      semanticLabel: semanticLabel,
      menuWidth: menuWidth,
      triggerBuilder: (context, toggle) => GlassIconButton(
        icon: icon,
        tooltip: semanticLabel,
        onPressed: toggle,
      ),
    );
  }
}

/// A heading that opens a Liquid Glass menu: the [label] in the iOS section
/// title style (Space Grotesk bold, amber) with a chevron, as the chart
/// titles of Health.
class GlassMenuHeading extends StatelessWidget {
  const GlassMenuHeading({
    super.key,
    required this.label,
    required this.sections,
    required this.semanticLabel,
    this.style,
    this.menuWidth = 240,
  });

  final String label;
  final List<AppMenuSection> sections;
  final String semanticLabel;
  final TextStyle? style;
  final double menuWidth;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? DefaultTextStyle.of(context).style;
    return AppGlassMenu(
      sections: sections,
      semanticLabel: semanticLabel,
      menuWidth: menuWidth,
      alignment: lg.GlassMenuAlignment.topLeft,
      triggerBuilder: (context, toggle) => Semantics(
        button: true,
        label: semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                CupertinoIcons.chevron_down,
                size: (style.fontSize ?? AppTextSizes.body) * 0.7,
                color: style.color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
