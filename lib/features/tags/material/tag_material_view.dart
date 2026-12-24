import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/features/tags/invite_friends_sheet.dart';
import 'package:trainlog_app/features/tags/tag_actions.dart';
import 'package:trainlog_app/features/tags/tag_form.dart';
import 'package:trainlog_app/features/tags/tag_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_app_bar.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/tag_chip.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/user_lists/material/form_save_page.dart';
import 'package:trainlog_app/widgets/user_lists/material/linked_trips_material.dart';
import 'package:trainlog_app/widgets/user_lists/material/tile_card.dart';

/// A tag on Android: its members in a card, then its trips.
class TagMaterialView extends StatelessWidget {
  const TagMaterialView({super.key});

  Future<void> _remove(BuildContext context, Tag tag) async {
    final page = context.read<TagPageController>();
    if (!await confirmRemoveTag(context, tag)) return;
    final done = await page.remove();
    if (!context.mounted) return;
    done ? Navigator.of(context).maybePop() : showUserListFailure(context, page);
  }

  Future<void> _removeMember(BuildContext context, TagMember member) async {
    final page = context.read<TagPageController>();
    if (!await confirmRemoveMember(context, member)) return;
    final done = await page.removeMember(member);
    if (!done && context.mounted) showUserListFailure(context, page);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final page = context.watch<TagPageController>();
    final tag = page.tag;
    void back() => Navigator.of(context).pop();

    if (tag == null) {
      return Scaffold(
        appBar: AdaptiveAppBar(title: '', onBack: back),
        body: PageMessage(loc.noData),
      );
    }

    final header = [
      Row(
        children: [
          TagDot(colour: tag.colour, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(tag.summary(loc), style: theme.textTheme.bodyLarge),
          ),
        ],
      ),
      const SizedBox(height: 20),
      if (tag.isOwner || tag.members.isNotEmpty) ...[
        TripFormSectionLabel(loc.tagMembersTitle),
        const SizedBox(height: 8),
        TileCard(
          children: [
            ListTile(
              title: Text(tag.owner),
              trailing: Text(loc.tagOwnerLabel),
            ),
            for (final member in tag.members)
              ListTile(
                key: ValueKey('member-${member.username}'),
                title: Text(member.username),
                subtitle: member.accepted ? null : Text(loc.tagInvitePending),
                trailing: tag.isOwner
                    ? IconButton(
                        icon: const Icon(Icons.person_remove_outlined),
                        tooltip: loc.tagRemoveMember,
                        onPressed: page.isBusy
                            ? null
                            : () => _removeMember(context, member),
                      )
                    : null,
              ),
            if (tag.isOwner)
              ListTile(
                leading: Icon(
                  Icons.person_add_alt,
                  color: theme.colorScheme.primary,
                ),
                title: Text(loc.tagInviteFriends),
                onTap: () => showInviteFriendsSheet(context, page),
              ),
          ],
        ),
        const SizedBox(height: 20),
      ],
      page.trips.isEmpty
          ? Text(loc.ticketNoTrips)
          : TripFormSectionLabel(loc.menuTripsTitle),
    ];

    return Scaffold(
      appBar: AdaptiveAppBar(
        title: tag.name,
        onBack: back,
        materialActions: [
          if (tag.isOwner)
            IconButton(
              icon: Icon(AdaptiveIcons.edit),
              tooltip: loc.tripsDetailsEditButton,
              onPressed: () => showTagForm(context, edited: tag),
            ),
          IconButton(
            icon: Icon(tag.isOwner ? AdaptiveIcons.delete : Icons.logout),
            tooltip: tag.isOwner ? loc.deleteButton : loc.tagLeave,
            onPressed: () => _remove(context, tag),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverList.list(children: header),
            ),
            SliverList.builder(
              itemCount: page.trips.length,
              itemBuilder: (_, i) => LinkedTripTile(
                key: ValueKey('trip-${page.trips[i].uid}'),
                trip: page.trips[i],
              ),
            ),
            if (page.otherTripCount > 0)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(loc.tagOtherTrips(page.otherTripCount)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
