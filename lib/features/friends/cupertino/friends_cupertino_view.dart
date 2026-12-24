import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/friend.dart';
import 'package:trainlog_app/features/friends/friend_actions.dart';
import 'package:trainlog_app/features/friends/friend_details.dart';
import 'package:trainlog_app/features/friends/friend_profile_page.dart';
import 'package:trainlog_app/features/friends/friends_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_bare_page.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/widgets/monogram.dart';
import 'package:trainlog_app/widgets/trainlog_web_page.dart';

/// The friends on iOS: the requests to answer, the friends, then the requests
/// sent, as inset grouped lists. Swipe left or long press to remove a friend.
class FriendsCupertinoView extends StatelessWidget {
  const FriendsCupertinoView({super.key});

  /// The rows' text starts after the monogram.
  static const double _dividerIndent = 72;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final page = context.watch<FriendsPageController>();

    if (page.needsWebPage) {
      return GlassBarePage(
        title: loc.menuFriendsTitle,
        subtitle: loc.userListOldServer,
        slivers: const [
          SliverFillRemaining(child: TrainlogWebPage(trainlogPage: 'friends')),
        ],
      );
    }

    return GlassBarePage(
      title: loc.menuFriendsTitle,
      subtitle: page.error != null && !page.isEmpty
          ? loc.userListShowingSaved
          : null,
      trailing: GlassIconButton(
        icon: CupertinoIcons.person_add,
        tooltip: loc.tagAddFriends,
        onPressed: () => addFriend(context, page),
      ),
      onRefresh: page.refresh,
      slivers: [
        if (page.isLoading)
          const GlassPageMessage(null)
        else if (page.isEmpty)
          GlassPageMessage(
            page.error == null ? loc.friendsEmpty : loc.userListLoadFailed,
          )
        else ...[
          if (page.incoming.isNotEmpty)
            GlassPageSection(
              title: loc.friendsIncomingTitle,
              child: AppGroupedSection(
                dividerIndent: _dividerIndent,
                children: [
                  for (final request in page.incoming)
                    _incoming(context, loc, page, request),
                ],
              ),
            ),
          if (page.friends.isNotEmpty)
            GlassPageSection(
              // The page is already titled "Friends".
              title: page.incoming.isEmpty ? null : loc.menuFriendsTitle,
              child: SwipeActionsScope(
                child: AppGroupedSection(
                  dividerIndent: _dividerIndent,
                  children: [
                    for (final friend in page.friends)
                      _friend(context, loc, page, friend),
                  ],
                ),
              ),
            ),
          if (page.outgoing.isNotEmpty)
            GlassPageSection(
              title: loc.friendsOutgoingTitle,
              child: AppGroupedSection(
                dividerIndent: _dividerIndent,
                children: [
                  for (final request in page.outgoing)
                    _outgoing(context, page, request),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget? _requestDate(BuildContext context, Friend request) {
    final text = friendRequestText(context, request);
    return text == null ? null : Text(text);
  }

  Widget _incoming(
    BuildContext context,
    AppLocalizations loc,
    FriendsPageController page,
    Friend request,
  ) => Column(
    key: ValueKey('incoming-${request.uid}'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppListTile(
        leading: Monogram(username: request.username, highlight: false),
        title: Text(request.username),
        subtitle: _requestDate(context, request),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: GlassPrimaryButton(
                label: loc.tagInviteDecline,
                icon: CupertinoIcons.xmark,
                filled: false,
                onPressed: page.isBusy
                    ? null
                    : () => runFriendChange(
                        context,
                        page,
                        () => page.dropRequest(request),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GlassPrimaryButton(
                label: loc.tagInviteAccept,
                icon: CupertinoIcons.checkmark,
                onPressed: page.isBusy
                    ? null
                    : () => runFriendChange(
                        context,
                        page,
                        () => page.accept(request),
                      ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _friend(
    BuildContext context,
    AppLocalizations loc,
    FriendsPageController page,
    Friend friend,
  ) {
    void remove() => removeFriend(context, page, friend);
    return AppListTile(
      key: ValueKey('friend-${friend.uid}'),
      leading: Monogram(username: friend.username, highlight: false),
      title: Text(friend.username),
      subtitle: FriendDetails(friend),
      trailing: AppListTile.chevron,
      onTap: () => FriendProfilePage.open(context, friend.username),
      swipeActions: [
        SwipeAction(
          icon: CupertinoIcons.person_badge_minus,
          label: loc.tagRemoveMember,
          isDestructive: true,
          onPressed: remove,
        ),
      ],
      contextMenuActions: [
        AppContextMenuAction(
          icon: CupertinoIcons.person_badge_minus,
          label: loc.tagRemoveMember,
          isDestructive: true,
          onPressed: remove,
        ),
      ],
    );
  }

  Widget _outgoing(
    BuildContext context,
    FriendsPageController page,
    Friend request,
  ) => AppListTile(
    key: ValueKey('outgoing-${request.uid}'),
    leading: Monogram(username: request.username, highlight: false),
    title: Text(request.username),
    subtitle: _requestDate(context, request),
    trailing: CupertinoButton(
      padding: const EdgeInsets.only(left: 8),
      minimumSize: const Size(44, 32),
      onPressed: page.isBusy
          ? null
          : () =>
                runFriendChange(context, page, () => page.dropRequest(request)),
      child: Text(
        CupertinoLocalizations.of(context).cancelButtonLabel,
        // The button's own style would be San Francisco.
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: page.isBusy
              ? CupertinoColors.tertiaryLabel.resolveFrom(context)
              : CupertinoTheme.of(context).primaryColor,
          letterSpacing: 0,
        ),
      ),
    ),
  );
}
