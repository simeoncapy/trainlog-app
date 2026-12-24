import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/features/tags/tag_page.dart';
import 'package:trainlog_app/features/tags/tag_picker.dart';
import 'package:trainlog_app/features/tags/trip_tags_controller.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_common.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/widgets/add_chip.dart';
import 'package:trainlog_app/widgets/tag_chip.dart';

/// Tags section: a chip per tag, opening its page, and one to change them
/// without the trip editor.
class TripDetailsTags extends StatelessWidget {
  const TripDetailsTags({super.key, required this.tripId});

  final int tripId;

  Future<void> _pick(BuildContext context) async {
    final controller = context.read<TripTagsController>();
    final current = [for (final tag in controller.tags) tag.uid];
    final chosen = await showTagPicker(context, selected: current);
    if (!context.mounted ||
        chosen.toSet().difference(current.toSet()).isEmpty &&
            chosen.length == current.length) {
      return;
    }
    final done = await controller.setTags(chosen);
    if (!done && context.mounted) showUserListFailure(context, controller);
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        TripTagsController(context.read<TagsProvider>(), tripId),
    child: Consumer<TripTagsController>(
      builder: (context, controller, _) {
        if (!controller.isAvailable) return const SizedBox.shrink();
        final loc = AppLocalizations.of(context)!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            TripDetailsSectionHeader(loc.menuTagsTitle),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final tag in controller.tags)
                  TagChip(
                    key: ValueKey('trip-tag-${tag.uid}'),
                    name: tag.name,
                    colour: tag.colour,
                    onTap: () => TagPage.open(context, tag.uid),
                  ),
                if (controller.isBusy)
                  const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                  )
                else
                  AddChip(
                    key: const ValueKey('add-trip-tag'),
                    label: loc.tripAddTag,
                    onTap: () => _pick(context),
                  ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
