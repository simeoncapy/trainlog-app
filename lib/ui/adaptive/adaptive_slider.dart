import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/design.dart';

/// A slider from 0 to 1: Material's, or the Liquid Glass one on iOS.
class AdaptiveSlider extends StatelessWidget {
  const AdaptiveSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.colour,
    required this.semanticLabel,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final Color colour;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: PlatformView(
      material: (_) =>
          Slider(value: value, onChanged: onChanged, activeColor: colour),
      cupertino: (_) => lg.GlassSlider(
        value: value,
        onChanged: onChanged,
        activeColor: colour,
        useOwnLayer: true,
      ),
    ),
  );
}
