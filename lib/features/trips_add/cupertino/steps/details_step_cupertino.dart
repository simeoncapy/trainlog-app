import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons, Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/tags/trip_tags_field.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';

/// Optional details, iOS: line, material, registration and seat as text
/// rows of one inset group, each with an amber icon, then the note in its
/// own group, growing with its text.
class DetailsStepCupertino extends StatelessWidget {
  const DetailsStepCupertino({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final wizard = context.read<AddTripWizardController>();

    return AddTripStepPage(
      title: loc.addTripDetailsTitle,
      subtitle: loc.addTripDetailsSubtitle,
      children: [TripDetailsFieldsCupertino(onEdited: wizard.stepEdited)],
    );
  }
}

/// The details groups of a trip form, iOS, shared by the add wizard and the
/// edit page: line, material, registration and seat, then the note. They
/// write straight into the [TripFormModel] above; [onEdited] runs after
/// each change (text fields do not notify the model's listeners).
class TripDetailsFieldsCupertino extends StatelessWidget {
  const TripDetailsFieldsCupertino({
    super.key,
    this.onEdited,
    this.showTags = true,
  });

  /// Not on a Geolog note: tags are chosen when the trip is created.
  final bool showTags;

  final VoidCallback? onEdited;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final model = context.read<TripFormModel>();

    void edited() => onEdited?.call();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppGroupedSection(
          // Under the text, past the icons.
          dividerIndent: AddTripTextRow.textIndent,
          children: [
            AddTripTextRow(
              icon: Icons.route,
              placeholder: loc.addTripLineName,
              initialValue: model.line,
              onChanged: (v) {
                model.line = v;
                edited();
              },
            ),
            AddTripTextRow(
              icon: CupertinoIcons.tag,
              placeholder: loc.material,
              initialValue: model.material,
              onChanged: (v) {
                model.material = v;
                edited();
              },
            ),
            AddTripTextRow(
              icon: CupertinoIcons.number,
              placeholder: loc.addTripRegistrationNumber,
              initialValue: model.registration,
              onChanged: (v) {
                model.registration = v;
                edited();
              },
            ),
            AddTripTextRow(
              icon: Icons.event_seat_outlined,
              placeholder: loc.seat,
              initialValue: model.seat,
              onChanged: (v) {
                model.seat = v;
                edited();
              },
            ),
          ],
        ),
        if (showTags) const TripTagsField(),
        AddTripSectionTitle(loc.addTripNotes),
        AppGroupedSection(
          children: [
            AddTripTextRow(
              placeholder: loc.addTripNotes,
              initialValue: model.notes,
              minLines: 4,
              onChanged: (v) {
                model.notes = v;
                edited();
              },
            ),
          ],
        ),
      ],
    );
  }
}

/// A text row of an inset group: an optional icon, amber once the row
/// holds text and grey while it is empty (as on Android), and a borderless
/// field showing its label as placeholder.
class AddTripTextRow extends StatelessWidget {
  const AddTripTextRow({
    super.key,
    this.icon,
    this.leading,
    required this.placeholder,
    required this.initialValue,
    required this.onChanged,
    this.minLines,
    this.keyboardType,
  });

  final IconData? icon;

  /// Drawn in place of [icon] (e.g. a route marker), in the same 20 pt slot.
  final Widget? leading;
  final String placeholder;
  final String? initialValue;
  final ValueChanged<String> onChanged;
  final int? minLines;
  final TextInputType? keyboardType;

  /// Where the text of a row with an icon starts: the icon's 16 + 20, and
  /// the field's own 12.
  static const double textIndent = 48;

  @override
  Widget build(BuildContext context) => _InitialTextField(
    icon: icon,
    leading: leading,
    initialValue: initialValue,
    placeholder: placeholder,
    minLines: minLines,
    keyboardType: keyboardType,
    onChanged: onChanged,
  );
}

/// A borderless [CupertinoTextField] owning its controller, filled once
/// from [initialValue].
class _InitialTextField extends StatefulWidget {
  const _InitialTextField({
    this.icon,
    this.leading,
    required this.initialValue,
    required this.placeholder,
    required this.onChanged,
    this.minLines,
    this.keyboardType,
  });

  final IconData? icon;
  final Widget? leading;
  final String? initialValue;
  final String placeholder;
  final ValueChanged<String> onChanged;
  final int? minLines;
  final TextInputType? keyboardType;

  @override
  State<_InitialTextField> createState() => _InitialTextFieldState();
}

class _InitialTextFieldState extends State<_InitialTextField> {
  late final _text = TextEditingController(text: widget.initialValue);
  late bool _wasEmpty = (widget.initialValue ?? '').trim().isEmpty;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final multiline = widget.minLines != null;
    final field = CupertinoTextField.borderless(
      controller: _text,
      placeholder: widget.placeholder,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      minLines: widget.minLines,
      maxLines: multiline ? null : 1,
      keyboardType:
          widget.keyboardType ??
          (multiline ? TextInputType.multiline : TextInputType.text),
      textCapitalization: TextCapitalization.sentences,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: CupertinoColors.label.resolveFrom(context),
        letterSpacing: 0,
      ),
      onChanged: (v) {
        widget.onChanged(v);
        // The icon follows whether the row is filled.
        if (widget.icon != null && v.trim().isEmpty != _wasEmpty) {
          setState(() => _wasEmpty = v.trim().isEmpty);
        }
      },
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        crossAxisAlignment: multiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (widget.leading != null)
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: SizedBox(width: 20, child: Center(child: widget.leading)),
            )
          else if (widget.icon != null)
            Padding(
              padding: EdgeInsets.only(left: 16, top: multiline ? 14 : 0),
              child: Icon(
                widget.icon,
                size: 20,
                color: _wasEmpty
                    ? CupertinoColors.tertiaryLabel.resolveFrom(context)
                    : CupertinoTheme.of(context).primaryColor,
              ),
            ),
          Expanded(child: field),
        ],
      ),
    );
  }
}
