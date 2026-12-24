import 'package:diacritic/diacritic.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_choice_sheet.dart';
import 'package:trainlog_app/widgets/tag_chip.dart';

/// Chooses the tags the map is limited to. The map follows each choice.
Future<void> showMapTagPicker(BuildContext context) async {
  final loc = AppLocalizations.of(context)!;
  final poly = context.read<PolylineProvider>();
  final query = ValueNotifier('');
  String plain(String text) => removeDiacritics(text.trim().toLowerCase());

  await showAdaptiveChoiceSheet(
    context,
    title: loc.menuTagsTitle,
    searchHint: loc.filterSearchTags,
    listenable: Listenable.merge([poly, query]),
    onQuery: (text) => query.value = text,
    sections: (_) {
      final items = [
        for (final (:tag, :count) in poly.tagChoices)
          if (plain(tag.name).contains(plain(query.value)))
            ChoiceItem(
              id: 'map-tag-${tag.uid}',
              title: tag.name,
              subtitle: loc.filterTripCount(count),
              leading: TagDot(colour: tag.colour),
              selected: poly.selectedTags.contains(tag.uid),
              onTap: () =>
                  poly.toggleTag(tag.uid, !poly.selectedTags.contains(tag.uid)),
            ),
      ];
      return [if (items.isNotEmpty) ChoiceSection(items: items)];
    },
  );
  // The sheet may still be drawn while it slides away.
  WidgetsBinding.instance.addPostFrameCallback((_) => query.dispose());
}
