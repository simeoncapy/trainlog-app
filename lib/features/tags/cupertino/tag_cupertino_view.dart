import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/features/tags/invite_friends_sheet.dart';
import 'package:trainlog_app/features/tags/tag_actions.dart';
import 'package:trainlog_app/features/tags/tag_form.dart';
import 'package:trainlog_app/features/tags/tag_page_controller.dart';
import 'package:trainlog_app/features/trips/detail_sheet/show_trip_details_sheet.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_bare_page.dart';
import 'package:trainlog_app/ui/cupertino/lazy_grouped_sliver.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/user_lists/linked_trip_text.dart';
import 'package:trainlog_app/widgets/tag_chip.dart';

/// A tag on iOS: its members, then its trips, as inset grouped lists under
/// the tag's colour and name.
class TagCupertinoView extends StatelessWidget {
  const TagCupertinoView({super.key});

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
    final page = context.watch<TagPageController>();
    final tag = page.tag;
    if (tag == null) {
      // Just deleted, the page is closing; or gone from the server.
      return GlassBarePage(
        title: '',
        slivers: [GlassPageMessage(loc.noData)],
      );
    }
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return GlassBarePage(
      title: tag.name,
      titleLeading: TagDot(colour: tag.colour, size: 22),
      subtitle: tag.summary(loc),
      trailing: tag.isOwner
          ? GlassButtonGroup(
              children: [
                GlassGroupItem(
                  icon: AdaptiveIcons.edit,
                  semanticLabel: loc.tripsDetailsEditButton,
                  onPressed: () => showTagForm(context, edited: tag),
                ),
                GlassGroupItem(
                  icon: AdaptiveIcons.delete,
                  color: CupertinoColors.systemRed.resolveFrom(context),
                  semanticLabel: loc.deleteButton,
                  onPressed: () => _remove(context, tag),
                ),
              ],
            )
          : GlassIconButton(
              icon: CupertinoIcons.square_arrow_right,
              color: CupertinoColors.systemRed.resolveFrom(context),
              tooltip: loc.tagLeave,
              onPressed: () => _remove(context, tag),
            ),
      slivers: [
        if (tag.isOwner || tag.members.isNotEmpty)
          GlassPageSection(
            title: loc.tagMembersTitle,
            child: AppGroupedSection(
              children: [
                AppListTile.form(
                  title: tag.owner,
                  trailing: Text(
                    loc.tagOwnerLabel,
                    style: TextStyle(color: secondary),
                  ),
                ),
                for (final member in tag.members)
                  AppListTile.form(
                    key: ValueKey('member-${member.username}'),
                    title: member.username,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!member.accepted)
                          Text(
                            loc.tagInvitePending,
                            style: TextStyle(color: secondary),
                          ),
                        if (tag.isOwner)
                          CupertinoButton(
                            padding: const EdgeInsets.only(left: 8),
                            minimumSize: const Size(32, 32),
                            onPressed: page.isBusy
                                ? null
                                : () => _removeMember(context, member),
                            child: Icon(
                              CupertinoIcons.minus_circle,
                              color: CupertinoColors.systemRed.resolveFrom(
                                context,
                              ),
                              semanticLabel: loc.tagRemoveMember,
                            ),
                          ),
                      ],
                    ),
                  ),
                if (tag.isOwner)
                  AppListTile.form(
                    title: loc.tagInviteFriends,
                    leading: Icon(
                      CupertinoIcons.person_add,
                      color: CupertinoTheme.of(context).primaryColor,
                    ),
                    onTap: () => showInviteFriendsSheet(context, page),
                  ),
              ],
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: page.trips.isEmpty
                ? Text(loc.ticketNoTrips, style: TextStyle(color: secondary))
                : GlassPageSectionTitle(loc.menuTripsTitle),
          ),
        ),
        LazyGroupedSliver(
          itemCount: page.trips.length,
          dividerIndent: 52,
          itemBuilder: (context, i) {
            final trip = page.trips[i];
            final day = trip.dayText(context);
            return AppListTile(
              key: ValueKey('trip-${trip.uid}'),
              leading: Icon(trip.type.icon().icon, size: 24, color: secondary),
              title: Text(
                trip.routeText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: day == null ? null : Text(day),
              trailing: AppListTile.chevron,
              onTap: () => showAdaptiveTripBottomSheet(context, trip: trip),
            );
          },
        ),
        if (page.otherTripCount > 0)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Text(
                loc.tagOtherTrips(page.otherTripCount),
                style: TextStyle(color: secondary),
              ),
            ),
          ),
      ],
    );
  }
}
