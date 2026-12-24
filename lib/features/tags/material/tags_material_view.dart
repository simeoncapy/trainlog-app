import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/features/tags/tag_actions.dart';
import 'package:trainlog_app/features/tags/tag_form.dart';
import 'package:trainlog_app/features/tags/tag_page.dart';
import 'package:trainlog_app/features/tags/tags_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/dismissible_error_banner_block.dart';
import 'package:trainlog_app/widgets/error_banner.dart';
import 'package:trainlog_app/widgets/tag_chip.dart';
import 'package:trainlog_app/widgets/trainlog_web_page.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/user_lists/material/form_save_page.dart';
import 'package:trainlog_app/widgets/user_lists/material/tile_card.dart';

/// The tags on Android: the invitations to answer, then a card per tag with
/// its colour and an overflow menu. The shell draws the app bar and the FAB.
class TagsMaterialView extends StatefulWidget {
  const TagsMaterialView({super.key, required this.onPrimaryActionsReady});

  final SetPrimaryActions onPrimaryActionsReady;

  @override
  State<TagsMaterialView> createState() => _TagsMaterialViewState();
}

class _TagsMaterialViewState extends State<TagsMaterialView> {
  bool? _hasAction;

  /// The FAB, but not over the web page, which has its own button.
  void _updateAction(bool shown) {
    if (_hasAction == shown) return;
    _hasAction = shown;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onPrimaryActionsReady([
        if (shown)
          AppPrimaryAction(
            icon: AdaptiveIcons.add,
            tooltip: AppLocalizations.of(context)!.addTagPageTitle,
            onPressed: () => showTagForm(context),
          ),
      ]);
    });
  }

  Future<void> _remove(Tag tag) async {
    final page = context.read<TagsPageController>();
    if (!await confirmRemoveTag(context, tag)) return;
    final done = await page.remove(tag);
    if (!done && mounted) showUserListFailure(context, page);
  }

  Future<void> _respond(TagInvitation invitation, bool accept) async {
    final page = context.read<TagsPageController>();
    final done = await page.respond(invitation, accept: accept);
    if (!done && mounted) showUserListFailure(context, page);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final page = context.watch<TagsPageController>();
    _updateAction(!page.needsWebPage);

    if (page.needsWebPage) {
      return Column(
        children: [
          DismissibleErrorBannerBlock(
            message: loc.userListOldServer,
            severity: ErrorSeverity.info,
          ),
          const Expanded(child: TrainlogWebPage(trainlogPage: 'tag_list')),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: page.refresh,
      child: page.isLoading
          ? const PageMessage(null)
          : page.isEmpty
          ? PageMessage(
              page.error == null ? loc.tagsEmpty : loc.userListLoadFailed,
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              // Room for the FAB under the last card.
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                if (page.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ErrorBanner(
                      message: loc.userListShowingSaved,
                      severity: ErrorSeverity.info,
                    ),
                  ),
                if (page.invitations.isNotEmpty) ...[
                  TripFormSectionLabel(loc.tagInvitationsTitle),
                  const SizedBox(height: 8),
                  for (final invitation in page.invitations)
                    _InvitationCard(
                      key: ValueKey('invitation-${invitation.tagId}'),
                      invitation: invitation,
                      onRespond: page.isBusy
                          ? null
                          : (accept) => _respond(invitation, accept),
                    ),
                  const SizedBox(height: 16),
                ],
                for (final tag in page.tags)
                  Padding(
                    key: ValueKey('tag-${tag.uid}'),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TileCard(
                      children: [
                        ListTile(
                          leading: TagDot(colour: tag.colour, size: 20),
                          title: Text(tag.name),
                          subtitle: Text(tag.summary(loc)),
                          onTap: () => TagPage.open(context, tag.uid),
                          trailing: PopupMenuButton<VoidCallback>(
                            onSelected: (action) => action(),
                            itemBuilder: (_) => [
                              if (tag.isOwner)
                                PopupMenuItem(
                                  value: () =>
                                      showTagForm(context, edited: tag),
                                  child: Text(loc.tripsDetailsEditButton),
                                ),
                              PopupMenuItem(
                                value: () => _remove(tag),
                                child: Text(
                                  tag.isOwner ? loc.deleteButton : loc.tagLeave,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
    super.key,
    required this.invitation,
    required this.onRespond,
  });

  final TagInvitation invitation;
  final void Function(bool accept)? onRespond;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final respond = onRespond;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TileCard(
        children: [
          Column(
            children: [
              ListTile(
                leading: TagDot(colour: invitation.colour, size: 20),
                title: Text(invitation.name),
                subtitle: Text(loc.tagInvitedBy(invitation.owner)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: respond == null ? null : () => respond(false),
                      child: Text(loc.tagInviteDecline),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: respond == null ? null : () => respond(true),
                      child: Text(loc.tagInviteAccept),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
