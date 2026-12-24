import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/features/tags/tag_actions.dart';
import 'package:trainlog_app/features/tags/tag_form.dart';
import 'package:trainlog_app/features/tags/tag_page.dart';
import 'package:trainlog_app/features/tags/tags_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_bare_page.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/tag_chip.dart';
import 'package:trainlog_app/widgets/trainlog_web_page.dart';

/// The tags on iOS: the invitations to answer, then an inset grouped list,
/// each tag with its colour. Swipe left or long press to edit or delete.
class TagsCupertinoView extends StatelessWidget {
  const TagsCupertinoView({super.key});

  Future<void> _remove(BuildContext context, Tag tag) async {
    final page = context.read<TagsPageController>();
    if (!await confirmRemoveTag(context, tag)) return;
    final done = await page.remove(tag);
    if (!done && context.mounted) showUserListFailure(context, page);
  }

  Future<void> _respond(
    BuildContext context,
    TagInvitation invitation,
    bool accept,
  ) async {
    final page = context.read<TagsPageController>();
    final done = await page.respond(invitation, accept: accept);
    if (!done && context.mounted) showUserListFailure(context, page);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final page = context.watch<TagsPageController>();

    if (page.needsWebPage) {
      return GlassBarePage(
        title: loc.menuTagsTitle,
        subtitle: loc.userListOldServer,
        slivers: const [
          SliverFillRemaining(
            child: TrainlogWebPage(trainlogPage: 'tag_list'),
          ),
        ],
      );
    }

    return GlassBarePage(
      title: loc.menuTagsTitle,
      subtitle: page.error != null && !page.isEmpty
          ? loc.userListShowingSaved
          : null,
      trailing: GlassIconButton(
        icon: AdaptiveIcons.add,
        tooltip: loc.addTagPageTitle,
        onPressed: () => showTagForm(context),
      ),
      onRefresh: page.refresh,
      slivers: [
        if (page.isLoading)
          const GlassPageMessage(null)
        else if (page.isEmpty)
          GlassPageMessage(
            page.error == null ? loc.tagsEmpty : loc.userListLoadFailed,
          )
        else ...[
          if (page.invitations.isNotEmpty)
            GlassPageSection(
              title: loc.tagInvitationsTitle,
              child: AppGroupedSection(
                dividerIndent: 44,
                children: [
                  for (final invitation in page.invitations)
                    AppListTile(
                      key: ValueKey('invitation-${invitation.tagId}'),
                      leading: TagDot(colour: invitation.colour),
                      title: Text(invitation.name),
                      subtitle: Text(loc.tagInvitedBy(invitation.owner)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            onPressed: page.isBusy
                                ? null
                                : () => _respond(context, invitation, false),
                            child: Text(
                              loc.tagInviteDecline,
                              style: TextStyle(
                                color: CupertinoColors.secondaryLabel
                                    .resolveFrom(context),
                              ),
                            ),
                          ),
                          CupertinoButton(
                            padding: const EdgeInsets.only(left: 4),
                            onPressed: page.isBusy
                                ? null
                                : () => _respond(context, invitation, true),
                            child: Text(loc.tagInviteAccept),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          if (page.tags.isNotEmpty)
            GlassPageSection(
              child: SwipeActionsScope(
                child: AppGroupedSection(
                  dividerIndent: 44,
                  children: [
                    for (final tag in page.tags) _tile(context, loc, tag),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _tile(BuildContext context, AppLocalizations loc, Tag tag) {
    final removeLabel = tag.isOwner ? loc.deleteButton : loc.tagLeave;
    void edit() => showTagForm(context, edited: tag);
    void remove() => _remove(context, tag);
    return AppListTile(
      key: ValueKey('tag-${tag.uid}'),
      leading: TagDot(colour: tag.colour),
      title: Text(tag.name),
      subtitle: Text(tag.summary(loc)),
      trailing: AppListTile.chevron,
      onTap: () => TagPage.open(context, tag.uid),
      swipeActions: [
        SwipeAction(
          icon: AdaptiveIcons.delete,
          label: removeLabel,
          isDestructive: true,
          onPressed: remove,
        ),
        if (tag.isOwner)
          SwipeAction(
            icon: AdaptiveIcons.edit,
            label: loc.tripsDetailsEditButton,
            onPressed: edit,
          ),
      ],
      contextMenuActions: [
        if (tag.isOwner)
          AppContextMenuAction(
            icon: AdaptiveIcons.edit,
            label: loc.tripsDetailsEditButton,
            onPressed: edit,
          ),
        AppContextMenuAction(
          icon: AdaptiveIcons.delete,
          label: removeLabel,
          isDestructive: true,
          onPressed: remove,
        ),
      ],
    );
  }
}
