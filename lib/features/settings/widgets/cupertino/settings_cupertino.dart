import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_pop_up_button.dart';
import 'package:trainlog_app/ui/tokens/app_text_sizes.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/ui/adaptive/app_steps_tab_bar.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

// iOS 26 renderings of the settings rows: an inset grouped list as in the
// Settings app (big continuous corners, coloured 30 pt icon squares with a
// white glyph, 17 pt titles, hairline separators starting under the title).
// The page uses the facades in settings_group.dart, which pick these or the
// Material ones.
//
// The list itself is the app's grouped list (app_grouped_list.dart):
// [AppGroupedSection] for a group, [AppListTile.settings] for a row and
// [AppDisclosure] for its chevron. Only what the settings add is here: the
// icon square and the rows made of it.

const double _iconSize = 30;
const double _iconGap = 14;
const double _rowPadding = 16;

/// Where the hairlines of a settings group start: under the titles.
const double cupertinoSettingsDividerIndent = _rowPadding + _iconSize + _iconGap;

/// How much of the screen width a row's value may take.
const double cupertinoSettingsValueWidthFactor = 0.45;

/// iOS section header, sentence case like iOS 26 (no more ALL CAPS).
class CupertinoSettingsSectionHeader extends StatelessWidget {
  const CupertinoSettingsSectionHeader(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_rowPadding, 26, 16, 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppTextSizes.subheadline,
          fontWeight: FontWeight.w600,
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
        ),
      ),
    );
  }
}

/// iOS Settings icon: a coloured continuous square with a white glyph.
class CupertinoSettingsIcon extends StatelessWidget {
  const CupertinoSettingsIcon({
    super.key,
    required this.icon,
    this.color,
    this.enabled = true,
    this.filled = false,
  });

  final IconData icon;
  final Color? color;
  final bool enabled;

  /// Draws a variable icon font (Material Symbols) filled.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fill = CupertinoDynamicColor.resolve(
      color ?? CupertinoColors.systemGrey,
      context,
    );
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
        child: SizedBox.square(
          dimension: _iconSize,
          child: Icon(
            icon,
            color: CupertinoColors.white,
            size: 19,
            fill: filled ? 1 : null,
          ),
        ),
      ),
    );
  }
}

/// One settings row: the settings look of the app's list tile
/// ([AppListTile.settings]) led by the icon square.
class CupertinoSettingsRow extends StatelessWidget {
  const CupertinoSettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.iconColor,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final bool destructive;

  @override
  Widget build(BuildContext context) => AppListTile.settings(
    icon: CupertinoSettingsIcon(icon: icon, color: iconColor, enabled: enabled),
    title: title,
    subtitle: subtitle,
    trailing: trailing,
    onTap: onTap,
    enabled: enabled,
    destructive: destructive,
  );
}

/// A row whose value is picked from a Liquid Glass pop-up menu; the whole
/// row opens it.
class CupertinoSettingsMenuTile<T> extends StatelessWidget {
  const CupertinoSettingsMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.iconColor,
    this.subtitle,
    this.enabled = true,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final List<({String label, T value})> options;
  final T? selected;
  final ValueChanged<T> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && selected != null;
    return GlassPopUpButton<T>(
      choices: [
        for (final o in options) GlassMenuChoice(value: o.value, label: o.label),
      ],
      selected: selected,
      onChanged: onChanged,
      enabled: active,
      semanticLabel: title,
      builder: (context, button, open) => CupertinoSettingsRow(
        icon: icon,
        iconColor: iconColor,
        title: title,
        subtitle: subtitle,
        enabled: active,
        onTap: open,
        trailing: button,
      ),
    );
  }
}

/// "Clear cache" row: the size reads as the subtitle and the action is
/// plain red text, like "Clear History" in iOS Settings. The row clears.
class CupertinoSettingsClearCacheTile extends StatelessWidget {
  const CupertinoSettingsClearCacheTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.enabled,
    required this.onClear,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final bool enabled;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => CupertinoSettingsRow(
    icon: icon,
    iconColor: iconColor,
    title: title,
    subtitle: subtitle,
    enabled: enabled,
    onTap: enabled ? onClear : null,
    trailing: Text(
      buttonLabel,
      style: TextStyle(
        color: enabled
            ? CupertinoColors.destructiveRed.resolveFrom(context)
            : CupertinoColors.tertiaryLabel.resolveFrom(context),
      ),
    ),
  );
}

/// "Delete account" row: a red title, the row is the button.
class CupertinoSettingsDeleteAccountTile extends StatelessWidget {
  const CupertinoSettingsDeleteAccountTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onDelete,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => CupertinoSettingsRow(
    icon: icon,
    iconColor: iconColor,
    title: title,
    destructive: true,
    onTap: onDelete,
  );
}

/// Theme row: iOS row header (coloured icon + 17 pt title) with the iOS
/// segmented control under it, aligned with the title, text only (iOS
/// segments show an icon or text, not both).
class CupertinoSettingsThemeRow extends StatelessWidget {
  const CupertinoSettingsThemeRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final List<({String label, ThemeMode value})> options;
  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final index = options.indexWhere((o) => o.value == selected);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 11, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CupertinoSettingsIcon(icon: icon, color: iconColor),
              const SizedBox(width: _iconGap),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: AppTextSizes.body,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: _iconSize + _iconGap),
            child: AppStepsTabBar(
              fullWidth: true,
              tabs: [for (final o in options) AppStepsTab(label: o.label)],
              selectedIndex: index < 0 ? 0 : index,
              onTabChanged: (i) => onChanged(options[i].value),
            ),
          ),
        ],
      ),
    );
  }
}

/// The palette's vehicle colours, wrapping under the row titles instead of
/// scrolling, so none is cut at the cell edge.
class CupertinoSettingsPaletteLegend extends StatelessWidget {
  const CupertinoSettingsPaletteLegend({super.key, required this.palette});

  final MapColorPalette palette;

  @override
  Widget build(BuildContext context) {
    final colors = MapColorPaletteHelper.getPalette(palette);
    return Padding(
      padding: const EdgeInsets.fromLTRB(60, 0, 16, 12),
      child: Wrap(
        spacing: 14,
        runSpacing: 8,
        children: [
          for (final type in VehicleType.values)
            Icon(
              type.icon().icon,
              color: colors[type] ?? Colors.grey,
              size: 22,
            ),
        ],
      ),
    );
  }
}
