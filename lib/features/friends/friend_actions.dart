import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/data/models/friend.dart';
import 'package:trainlog_app/features/friends/friends_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_search_pick.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/widgets/monogram.dart';

// What both designs of the friends page do.

/// Searches for someone, and sends them a friend request once confirmed: the
/// results are only names, which do not say what a tap does.
Future<void> addFriend(BuildContext context, FriendsPageController page) async {
  final loc = AppLocalizations.of(context)!;
  final picked = await showAdaptiveSearchPick<FoundUser>(
    context,
    placeholder: loc.friendSearchPlaceholder,
    search: (query) async {
      final found = await page.search(query);
      if (page.searchFailed) {
        AdaptiveInformationMessage.showInfoAboveModal(loc.friendSearchFailed);
      }
      return found;
    },
    title: (user) => user.username,
    leading: (user) =>
        Monogram(username: user.username, highlight: false, size: 36),
    emptyHint: loc.friendSearchHelp,
    // Return must not pick whoever comes first.
    pickOnSubmit: false,
  );
  if (picked == null || !context.mounted) return;
  final confirmed = await AdaptiveDialog.confirm(
    context: context,
    title: picked.username,
    message: loc.friendRequestConfirm(picked.username),
    confirmLabel: loc.friendRequestSend,
  );
  if (!confirmed || !context.mounted) return;
  final outcome = await page.request(picked);
  if (!context.mounted) return;
  if (page.failure != null) return showUserListFailure(context, page);
  AdaptiveInformationMessage.showInfo(switch (outcome) {
    'friendAlreadyFriends' => loc.friendAlreadyFriends,
    'friendRequestPending' => loc.friendRequestPending,
    _ => loc.friendRequestSentTo(picked.username),
  });
}

/// Runs a change of the page and shows why it failed, if it did.
Future<void> runFriendChange(
  BuildContext context,
  FriendsPageController page,
  Future<bool> Function() change,
) async {
  final done = await change();
  if (!done && context.mounted) showUserListFailure(context, page);
}

/// Asks before ending a friendship.
Future<void> removeFriend(
  BuildContext context,
  FriendsPageController page,
  Friend friend,
) async {
  final loc = AppLocalizations.of(context)!;
  final confirmed = await AdaptiveDialog.confirm(
    context: context,
    title: loc.friendRemoveTitle(friend.username),
    message: loc.friendRemoveMessage,
    confirmLabel: loc.tagRemoveMember,
    destructive: true,
  );
  if (!confirmed || !context.mounted) return;
  await runFriendChange(context, page, () => page.remove(friend));
}
