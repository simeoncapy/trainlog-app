import 'package:flutter/cupertino.dart' show CupertinoColors;
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_text_sizes.dart';

/// A slider from 0 to 1 that picks a colour, under its [label]: Material's, or
/// the Liquid Glass one on iOS. Its track is a gradient of [trackColours], what
/// each position gives.
class AdaptiveColourSlider extends StatelessWidget {
  const AdaptiveColourSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.trackColours,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final List<Color> trackColours;

  @override
  Widget build(BuildContext context) => PlatformView(
    material: (context) => _labelled(
      Theme.of(context).textTheme.bodyMedium,
      SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 10,
          trackShape: _GradientTrackShape(
            trackColours,
            Theme.of(context).colorScheme.outline,
          ),
          thumbColor: Colors.white,
          thumbShape: const RoundSliderThumbShape(
            enabledThumbRadius: 11,
            elevation: 3,
          ),
          overlayColor: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.1),
          // The thumb goes from one end of the label's line to the other.
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
        ),
        child: Slider(value: value, onChanged: onChanged),
      ),
    ),
    cupertino: (context) => _labelled(
      TextStyle(
        fontSize: AppTextSizes.subheadline,
        color: CupertinoColors.label.resolveFrom(context),
      ),
      Stack(
        alignment: Alignment.center,
        children: [
          // The package's track is of one colour: the gradient is drawn under
          // it, and the track itself left out.
          Positioned.fill(
            child: Center(
              child: Container(
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: CupertinoColors.separator.resolveFrom(context),
                    width: 0.5,
                  ),
                  gradient: LinearGradient(colors: trackColours),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          lg.GlassSlider(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.transparent,
            inactiveColor: Colors.transparent,
            useOwnLayer: true,
          ),
        ],
      ),
    ),
  );

  Widget _labelled(TextStyle? style, Widget slider) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Read with the slider, not on its own.
      ExcludeSemantics(child: Text(label, style: style)),
      Semantics(label: label, child: slider),
    ],
  );
}

/// The whole track in the gradient, on both sides of the thumb.
class _GradientTrackShape extends SliderTrackShape with BaseSliderTrackShape {
  const _GradientTrackShape(this.colours, this.outline);

  final List<Color> colours;

  /// A thin line around the track: its white or black end is seen on the card.
  final Color outline;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final track = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    // Rounded ends, past the middle of the thumb at each end.
    final radius = track.height / 2;
    final bar = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        track.left - radius,
        track.top,
        track.right + radius,
        track.bottom,
      ),
      Radius.circular(radius),
    );
    context.canvas
      ..drawRRect(
        bar,
        Paint()..shader = LinearGradient(colors: colours).createShader(track),
      )
      ..drawRRect(
        bar,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = outline,
      );
  }
}
