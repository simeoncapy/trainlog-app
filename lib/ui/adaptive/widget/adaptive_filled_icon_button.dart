import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/tokens/app_colors.dart';

import 'adaptive_widget_base.dart';

class AdaptiveFilledIconButton extends AdaptiveWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final FilledButtonColorScheme colorScheme;

  const AdaptiveFilledIconButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.colorScheme = FilledButtonColorScheme.primary,
  });

  @override
  Widget buildMaterial(BuildContext context) {
    final (bg, fg) = FilledButtonColorScheme.resolveColors(context, colorScheme);

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 44),
        fixedSize: const Size(44, 44),
        padding: EdgeInsets.zero,
        backgroundColor: bg,
        foregroundColor: fg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
        ),
      ),
      child: child,
    );
  }

  /// The package's button on its solid surface, a 44 pt square in the
  /// scheme's colour.
  @override
  Widget buildCupertino(BuildContext context) {
    final (bg, fg) = FilledButtonColorScheme.resolveColors(context, colorScheme);
    final enabled = onPressed != null;
    final fill = enabled
        ? bg
        : CupertinoColors.quaternarySystemFill.resolveFrom(context);

    final button = lg.GlassButton.custom(
      onTap: onPressed ?? () {},
      width: 44,
      height: 44,
      shape: const lg.LiquidRoundedSuperellipse(borderRadius: 0),
      surfaceStyle: lg.GlassSurfaceStyle.solid,
      style: fill == null
          ? lg.GlassButtonStyle.transparent
          : lg.GlassButtonStyle.prominent,
      color: fill,
      child: IconTheme.merge(
        data: IconThemeData(color: fg),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: fg),
          child: child,
        ),
      ),
    );
    // Disabled: inert, and drawn as it is (the package would dim it).
    return enabled
        ? button
        : Semantics(
            enabled: false,
            child: IgnorePointer(child: ExcludeFocus(child: button)),
          );
  }
}
