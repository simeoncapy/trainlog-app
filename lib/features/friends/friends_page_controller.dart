import 'package:trainlog_app/core/data/models/friend.dart';
import 'package:trainlog_app/core/providers/friends_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';
import 'package:trainlog_app/core/providers/user_list_provider.dart';
import 'package:trainlog_app/utils/debounced_search.dart';

/// The friends page: the requests to answer, the friends, the requests sent,
/// and the search for someone to add.
class FriendsPageController extends UserListController {
  FriendsPageController(this._friends, {void Function()? onFriendsChanged})
    : _onFriendsChanged = onFriendsChanged,
      super(_friends);

  /// The server searches from this many letters.
  static const int minimumQueryLength = 2;

  final FriendsProvider _friends;

  /// Someone became a friend, or is one no longer: whoever keeps the friends'
  /// names (the tags) has to read them again.
  final void Function()? _onFriendsChanged;
  final _search = DebouncedSearch<FoundUser>();
  bool _searchFailed = false;

  List<Friend> get friends => _friends.list.friends;
  List<Friend> get incoming => _friends.list.incoming;
  List<Friend> get outgoing => _friends.list.outgoing;

  /// Nothing to show yet, not even an empty list.
  bool get isLoading => !_friends.hasData && _friends.error == null;
  bool get isEmpty => friends.isEmpty && incoming.isEmpty && outgoing.isEmpty;
  UserListError? get error => _friends.error;

  /// The server cannot give the list to the app: show its web page.
  bool get needsWebPage => error == UserListError.serverTooOld;

  /// The last search could not be made (it found nothing for that reason).
  bool get searchFailed => _searchFailed;

  Future<void> refresh() => _friends.refresh();

  /// The people whose name contains [query], once typing has paused.
  Future<List<FoundUser>> search(String query) {
    final text = query.trim();
    if (text.length < minimumQueryLength) {
      _search.cancel();
      _searchFailed = false;
      return Future.value(const []);
    }
    return _search.run(() async {
      final found = await _friends.search(text);
      _searchFailed = found == null;
      return found ?? const [];
    });
  }

  /// Sends a friend request. Returns what came of it (`friendRequestSent`…),
  /// null when it failed.
  Future<String?> request(FoundUser user) async {
    String? outcome;
    final done = await run(
      () async => outcome = await _friends.request(user.uid),
    );
    return done ? outcome : null;
  }

  Future<bool> accept(Friend friend) =>
      _changeFriends(() => _friends.accept(friend.uid));

  Future<bool> remove(Friend friend) =>
      _changeFriends(() => _friends.cancel(friend.uid));

  /// Declines a request received, or takes back one sent.
  Future<bool> dropRequest(Friend friend) =>
      run(() => _friends.cancel(friend.uid));

  Future<bool> _changeFriends(Future<void> Function() change) async {
    final done = await run(change);
    if (done) _onFriendsChanged?.call();
    return done;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }
}
