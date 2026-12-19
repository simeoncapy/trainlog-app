import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/widgets/trip_form/vehicle_type_grid.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

/// First step, iOS: the vehicle types as a three-column grid of tiles, each
/// with its icon on a rounded square in its map colour; the chosen one is
/// amber-soft with an amber outline.
class VehicleTypeStepCupertino extends StatelessWidget {
  const VehicleTypeStepCupertino({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final selected = context.select<TripFormModel, VehicleType?>(
      (m) => m.vehicleType,
    );
    final controller = context.read<AddTripWizardController>();
    final palette = MapColorPaletteHelper.getPalette(
      context.select<SettingsProvider, MapColorPalette>(
        (s) => s.mapColorPalette,
      ),
    );

    return AddTripStepPage(
      title: loc.addTripVehicleTypeTitle,
      children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.15,
          children: [
            for (final type in VehicleTypeGrid.vehicleTypes)
              VehicleTypeTileCupertino(
                key: ValueKey('vehicle-tile-${type.name}'),
                type: type,
                colour: palette[type] ?? AppColors.amber,
                selected: type == selected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  controller.pickVehicleType(type);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// A vehicle type tile of the iOS grids (add wizard, edit page): its icon on
/// a rounded square in its map colour and its name; amber-soft with an
/// amber outline when [selected]. A tile not [enabled] is faded and ignores
/// taps; [caption] (e.g. "Current") is written under the name.
class VehicleTypeTileCupertino extends StatelessWidget {
  const VehicleTypeTileCupertino({
    super.key,
    required this.type,
    required this.colour,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    this.caption,
  });

  final VehicleType type;
  final Color colour;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final isDark = theme.brightness == Brightness.dark;
    final background = selected
        ? (isDark
              ? Color.alphaBlend(
                  AppColors.amber.withValues(alpha: 0.18),
                  surface,
                )
              : AppColors.amberSoft)
        : surface;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: caption == null
          ? type.label(context)
          : '${type.label(context)}, $caption',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: ShapeDecoration(
              color: background,
              shape: RoundedSuperellipseBorder(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                side: selected
                    ? const BorderSide(color: AppColors.amber, width: 2)
                    : BorderSide.none,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colour,
                    shape: const RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  child: SizedBox.square(
                    dimension: 40,
                    child: IconTheme(
                      data: const IconThemeData(
                        color: CupertinoColors.white,
                        size: 22,
                      ),
                      child: Center(child: type.icon()),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  type.label(context),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
                if (caption != null)
                  Text(
                    caption!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      letterSpacing: 0,
                      color: CupertinoColors.secondaryLabel.resolveFrom(
                        context,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
