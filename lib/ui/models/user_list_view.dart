import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';
import 'package:trainlog_app/core/providers/user_list_provider.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';

/// How the views tell why a change to a tag, a ticket or a friendship failed.
extension UserListFailureView on UserListFailure {
  String message(AppLocalizations loc) => switch (code) {
    'tagInviteExists' => loc.tagInviteExists,
    'tagInviteNotFriend' => loc.tagInviteNotFriend,
    'tagInviteNotFound' => loc.tagInviteNotFound,
    'friendNotAuthorized' => loc.friendNotSearchable,
    'friendTargetNotExist' => loc.friendNotFound,
    'friendNoFriendshipFound' => loc.friendRequestGone,
    _ => switch (error) {
      UserListError.offline => loc.userListOffline,
      _ => loc.userListChangeFailed,
    },
  };
}

/// Shows why the last change of [controller] failed, if it did. An expired
/// session has its own dialog already.
void showUserListFailure(BuildContext context, UserListController controller) {
  final failure = controller.failure;
  if (failure == null || failure.error == UserListError.sessionExpired) return;
  AdaptiveInformationMessage.showInfoWithIcon(
    context,
    failure.message(AppLocalizations.of(context)!),
    kind: AdaptiveMessageKind.error,
  );
}
