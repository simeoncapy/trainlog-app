import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/features/tags/tag_form_controller.dart';
import 'package:trainlog_app/features/tags/widgets/tag_colour_picker.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/details_step_cupertino.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_bare_page.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';

/// The form of a tag on iOS, in a form sheet: name, type, colour.
class TagFormCupertino extends StatelessWidget {
  const TagFormCupertino({super.key});

  Future<void> _save(BuildContext context) async {
    final form = context.read<TagFormController>();
    final done = await form.save();
    if (!context.mounted) return;
    done
        ? Navigator.of(context).pop(form.savedId)
        : showUserListFailure(context, form);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final form = context.watch<TagFormController>();
    return GlassFormSheet(
      title: form.edited == null ? loc.addTagPageTitle : loc.tagEditTitle,
      saveLabel: loc.editPathSaveButton,
      isSaving: form.isBusy,
      onSave: form.canSave ? () => _save(context) : null,
      children: [
        const SizedBox(height: 12),
        AppGroupedSection(
          children: [
            AddTripTextRow(
              key: const ValueKey('tag-name'),
              placeholder: loc.nameField,
              initialValue: form.name,
              onChanged: (v) => form.name = v,
            ),
          ],
        ),
        AddTripSectionTitle(loc.tagTypeLabel),
        AdaptiveSegmentedButton.build<TagType>(
          context: context,
          segments: [
            for (final type in TagType.values)
              AdaptiveSegmentedButtonSegment(
                value: type,
                label: Text(type.label(loc)),
              ),
          ],
          selectedValue: form.type,
          onChanged: (type) => form.type = type,
        ),
        AddTripFootnote(form.type.help(loc)),
        AddTripSectionTitle(loc.tagColourLabel),
        AppGroupedSection(children: [TagColourPicker(form: form)]),
      ],
    );
  }
}
