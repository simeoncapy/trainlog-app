import 'package:flutter/material.dart';
import 'package:trainlog_app/features/tags/tag_form_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_colour_slider.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';

/// Twelve ready-made colours and one of the user's own, set with a hue and a
/// lightness slider.
class TagColourPicker extends StatefulWidget {
  const TagColourPicker({super.key, required this.form});

  final TagFormController form;

  @override
  State<TagColourPicker> createState() => _TagColourPickerState();
}

class _TagColourPickerState extends State<TagColourPicker> {
  late bool _custom = widget.form.hasCustomColour;
  late HSLColor _hsl = HSLColor.fromColor(tagColour(widget.form.colour));

  void _setCustom(HSLColor colour) {
    setState(() {
      _custom = true;
      _hsl = colour;
    });
    widget.form.colour = tagColourCode(colour.toColor());
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final form = widget.form;
    final selected = form.colour.toLowerCase();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final code in TagFormController.colours)
                _Swatch(
                  key: ValueKey('tag-colour-$code'),
                  colour: tagColour(code),
                  selected: !_custom && code == selected,
                  semanticLabel: code,
                  onTap: () {
                    setState(() {
                      _custom = false;
                      _hsl = HSLColor.fromColor(tagColour(code));
                    });
                    form.colour = code;
                  },
                ),
              _Swatch(
                key: const ValueKey('tag-colour-custom'),
                colour: _hsl.toColor(),
                selected: _custom,
                icon: Icons.tune,
                semanticLabel: loc.tagColourCustom,
                onTap: () => _setCustom(
                  // A grey has no hue to move.
                  _hsl.saturation < 0.2 ? _hsl.withSaturation(0.6) : _hsl,
                ),
              ),
            ],
          ),
          if (_custom) ...[
            const SizedBox(height: 18),
            AdaptiveColourSlider(
              key: const ValueKey('tag-colour-hue'),
              label: loc.tagColourHue,
              value: _hsl.hue / 360,
              trackColours: [
                for (var hue = 0.0; hue <= 360; hue += 60)
                  _hsl.withHue(hue).withLightness(0.5).toColor(),
              ],
              // 360 is 0 again: the thumb would jump back to the start.
              onChanged: (v) => _setCustom(_hsl.withHue(v * 359.9)),
            ),
            const SizedBox(height: 8),
            AdaptiveColourSlider(
              key: const ValueKey('tag-colour-lightness'),
              label: loc.tagColourLightness,
              value: _hsl.lightness,
              trackColours: [
                for (var step = 0; step <= 4; step++)
                  _hsl.withLightness(step / 4).toColor(),
              ],
              onChanged: (v) => _setCustom(_hsl.withLightness(v)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    super.key,
    required this.colour,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
    this.icon,
  });

  final Color colour;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final mark = selected ? Icons.check : icon;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colour,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(
                    color: Theme.of(context).colorScheme.onSurface,
                    width: 2.5,
                  )
                : null,
          ),
          child: mark == null
              ? null
              : Icon(mark, size: 20, color: onTagColour(colour)),
        ),
      ),
    );
  }
}
