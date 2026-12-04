import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

/// The 36 pt rounded tile of a Geolog's vehicle, in its palette colour; grey
/// with a question-mark pin for an unknown station ([unknown]).
class SprVehicleTile extends StatelessWidget {
  const SprVehicleTile({super.key, required this.type, this.unknown = false});

  static const double size = 36;

  final VehicleType type;
  final bool unknown;

  @override
  Widget build(BuildContext context) {
    final palette = MapColorPaletteHelper.getPalette(
      context.read<SettingsProvider>().mapColorPalette,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: unknown
            ? CupertinoColors.systemGrey.resolveFrom(context)
            : palette[type] ?? AppColors.amber,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(9)),
        ),
      ),
      child: SizedBox.square(
        dimension: size,
        child: IconTheme(
          data: const IconThemeData(color: CupertinoColors.white, size: 20),
          child: Center(
            child: unknown
                ? const Icon(Icons.not_listed_location)
                : type.icon(),
          ),
        ),
      ),
    );
  }
}
