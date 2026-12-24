import 'package:trainlog_app/core/data/models/friend.dart';
import 'package:trainlog_app/core/services/api/user_list_api.dart';
import 'package:trainlog_app/utils/json_utils.dart';

/// The user's friends and friend requests.
class FriendsApi extends UserListApi {
  FriendsApi(super.client);

  Future<Map<String, dynamic>> fetch(String username) =>
      readPage('/u/$username/friends');

  /// Up to 10 users who appear in the friend search; the server wants at least
  /// two letters.
  Future<List<FoundUser>> search(String username, String query) async {
    final res = await client.safeGet<dynamic>(
      '/u/$username/friends/search',
      query: {'q': query},
    );
    return [
      for (final row in res.data as List)
        (uid: jsonInt((row as List)[0])!, username: row[1] as String),
    ];
  }

  /// Sends a request; returns what came of it (`friendRequestSent`…).
  Future<String?> request(String username, int uid) async =>
      (await act('/u/$username/requestFriend/$uid'))['message'] as String?;

  Future<void> accept(String username, int uid) =>
      act('/u/$username/acceptFriendship/$uid');

  /// Ends a friendship, declines a request or takes one back.
  Future<void> cancel(String username, int uid) =>
      act('/u/$username/cancelFriendship/$uid');
}
