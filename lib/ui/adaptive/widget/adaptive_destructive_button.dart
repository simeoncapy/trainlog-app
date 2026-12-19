import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/adaptive/widget/adaptive_widget_base.dart';


/// A compact trailing button for irreversible / destructive actions.
/// Renders the package's plain button with a red bin on Apple platforms and an [IconButton]
/// tinted with [ColorScheme.error] elsewhere.
class AdaptiveDestructiveButton extends AdaptiveWidget {
  final VoidCallback onPressed;

  const AdaptiveDestructiveButton({super.key, required this.onPressed});

  @override
  Widget buildMaterial(BuildContext context) => IconButton(
        icon: Icon(
          Icons.delete_forever_rounded,
          color: Theme.of(context).colorScheme.error,
        ),
        onPressed: onPressed,
      );

  @override
  Widget buildCupertino(BuildContext context) => lg.GlassButton.custom(
        onTap: onPressed,
        width: kMinInteractiveDimensionCupertino,
        height: kMinInteractiveDimensionCupertino,
        surfaceStyle: lg.GlassSurfaceStyle.solid,
        style: lg.GlassButtonStyle.transparent,
        child: Icon(
          CupertinoIcons.delete,
          color: CupertinoColors.destructiveRed.resolveFrom(context),
        ),
      );
}
