import 'package:trainlog_app/core/data/models/friend.dart';
import 'package:trainlog_app/core/providers/user_list_provider.dart';
import 'package:trainlog_app/core/services/api/friends_api.dart';

/// The user's friends, and the requests received and sent.
class FriendsProvider extends UserListProvider<FriendList, FriendsApi> {
  FriendsProvider({super.store});

  @override
  String get storeName => 'friends';

  @override
  FriendList get emptyList => const FriendList();

  @override
  FriendList parse(Map<String, dynamic> json) => FriendList.fromJson(json);

  @override
  Future<Map<String, dynamic>> fetch(FriendsApi api, String username) =>
      api.fetch(username);

  /// Null when the search could not be made.
  Future<List<FoundUser>?> search(String query) =>
      read((api, user) => api.search(user, query));

  /// Returns what came of the request (`friendRequestSent`…).
  Future<String?> request(int uid) =>
      change((api, user) => api.request(user, uid));

  Future<void> accept(int uid) => change((api, user) => api.accept(user, uid));

  /// Ends a friendship, declines a request or takes one back.
  Future<void> cancel(int uid) => change((api, user) => api.cancel(user, uid));
}
