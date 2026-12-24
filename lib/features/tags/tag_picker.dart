import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/features/tags/tag_picker_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_choice_sheet.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/widgets/tag_chip.dart';

/// Chooses the tags of a trip, and gives the choice once the sheet is closed.
Future<List<int>> showTagPicker(
  BuildContext context, {
  required List<int> selected,
}) async {
  final loc = AppLocalizations.of(context)!;
  final picker = TagPickerController(
    context.read<TagsProvider>(),
    selected: selected,
  );
  await showAdaptiveChoiceSheet(
    context,
    title: loc.menuTagsTitle,
    searchHint: loc.tagSearchHint,
    listenable: picker,
    onQuery: (q) => picker.query = q,
    sections: (context) => [
      if (picker.canCreate)
        ChoiceSection(
          items: [
            ChoiceItem(
              id: 'create-tag',
              title: loc.tagCreateNamed(picker.query),
              leading: Icon(
                Icons.add_circle_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              onTap: () async {
                final done = await picker.create();
                if (!done && context.mounted) {
                  showUserListFailure(context, picker);
                }
              },
            ),
          ],
        ),
      if (picker.tags.isNotEmpty)
        ChoiceSection(
          items: [
            for (final tag in picker.tags)
              ChoiceItem(
                id: 'pick-tag-${tag.uid}',
                title: tag.name,
                subtitle: tag.summary(loc),
                leading: TagDot(colour: tag.colour),
                selected: picker.isSelected(tag),
                onTap: () => picker.toggle(tag),
              ),
          ],
        ),
    ],
  );
  final chosen = picker.selected;
  // The sheet may still be drawn while it slides away.
  WidgetsBinding.instance.addPostFrameCallback((_) => picker.dispose());
  return chosen;
}
