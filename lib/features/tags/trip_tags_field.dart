import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/features/tags/cupertino/trip_tags_field_cupertino.dart';
import 'package:trainlog_app/features/tags/material/trip_tags_field_material.dart';
import 'package:trainlog_app/features/tags/tag_picker.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/widgets/add_chip.dart';
import 'package:trainlog_app/widgets/tag_chip.dart';

/// The tags of the trip form above, as chips, with one to add more. Draws
/// nothing while the app does not have the user's tags (offline since the
/// start, or an older server) or those of the trip.
class TripTagsField extends StatelessWidget {
  const TripTagsField({super.key});

  @override
  Widget build(BuildContext context) {
    final tags = context.watch<TagsProvider?>();
    if (tags == null || !tags.hasData) return const SizedBox.shrink();
    final model = context.watch<TripFormModel>();
    final ids = model.tagIds;
    if (ids == null) return const SizedBox.shrink();
    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final id in ids)
          if (tags.list.byId(id) case final tag?)
            TagChip(
              key: ValueKey('trip-tag-$id'),
              name: tag.name,
              colour: tag.colour,
              onRemove: () => model.setTagIds([
                for (final other in ids)
                  if (other != id) other,
              ]),
            ),
        AddChip(
          key: const ValueKey('add-trip-tag'),
          label: AppLocalizations.of(context)!.tripAddTag,
          onTap: () async =>
              model.setTagIds(await showTagPicker(context, selected: ids)),
        ),
      ],
    );
    return PlatformView(
      material: (_) => TripTagsFieldMaterial(chips: chips),
      cupertino: (_) => TripTagsFieldCupertino(chips: chips),
    );
  }
}
