import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/features/tags/tag_form_controller.dart';
import 'package:trainlog_app/features/tags/widgets/tag_colour_picker.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/user_lists/material/form_save_page.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';

/// The form of a tag on Android: a page with name, type and colour.
class TagFormMaterial extends StatelessWidget {
  const TagFormMaterial({super.key});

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
    final theme = Theme.of(context);
    final form = context.watch<TagFormController>();
    return FormSavePage(
      title: form.edited == null ? loc.addTagPageTitle : loc.tagEditTitle,
      isSaving: form.isBusy,
      onSave: form.canSave ? () => _save(context) : null,
      children: [
        TripFormCard(
          children: [
            TripFormFieldTile(
              key: const ValueKey('tag-name'),
              icon: AdaptiveIcons.tags,
              label: loc.nameField,
              initialValue: form.name,
              onChanged: (v) => form.name = v,
            ),
          ],
        ),
        const SizedBox(height: 20),
        TripFormSectionLabel(loc.tagTypeLabel),
        const SizedBox(height: 8),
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
        const SizedBox(height: 8),
        Text(
          form.type.help(loc),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TripFormSectionLabel(loc.tagColourLabel),
        const SizedBox(height: 8),
        TripFormCard(children: [TagColourPicker(form: form)]),
      ],
    );
  }
}
