import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/user_list_actions.dart';

/// One tag: its trips and the people it is shared with.
class TagPageController extends UserListController {
  TagPageController(
    this._tags,
    this.tagId, {
    required Future<List<Trips>> Function(Set<int> ids) loadTrips,
  }) : _loadTrips = loadTrips,
       super(_tags) {
    _refreshTrips();
  }

  final TagsProvider _tags;
  final int tagId;
  final Future<List<Trips>> Function(Set<int> ids) _loadTrips;
  Set<int>? _tripIds;
  List<Trips> _trips = const [];

  /// Null once the tag is gone.
  Tag? get tag => _tags.list.byId(tagId);

  /// The user's own trips of the tag, those this device has.
  List<Trips> get trips => _trips;

  /// The trips other members put in the tag.
  int get otherTripCount {
    final count = (tag?.tripCount ?? 0) - _trips.length;
    return count < 0 ? 0 : count;
  }

  bool get hasFriends => _tags.list.friends.isNotEmpty;

  /// The friends who are not in the tag yet.
  List<String> get invitableFriends {
    final members = {for (final m in tag?.members ?? const []) m.username};
    return [
      for (final friend in _tags.list.friends)
        if (!members.contains(friend)) friend,
    ];
  }

  /// Fetches the tags and the friends again.
  Future<void> refresh() => _tags.refresh();

  /// The last invitation went to no one new: they were all invited already
  /// (the list of members was older than the server's).
  bool get invitedAlready => _invitedAlready;
  bool _invitedAlready = false;

  Future<bool> invite(List<String> friends) {
    _invitedAlready = false;
    return run(() async {
      _invitedAlready =
          await _tags.invite(tagId, friends) == 'tagInviteExists';
    });
  }

  Future<bool> removeMember(TagMember member) =>
      run(() => _tags.removeMember(tagId, member.username));

  /// Deletes the user's own tag, or leaves one shared with them.
  Future<bool> remove() => run(
    () => tag?.isOwner ?? true ? _tags.delete(tagId) : _tags.leave(tagId),
  );

  @override
  void sourceChanged() {
    super.sourceChanged();
    _refreshTrips();
  }

  /// Read again at each change: a trip may have been edited meanwhile.
  Future<void> _refreshTrips() async {
    final ids = tag?.tripIds ?? const <int>{};
    _tripIds = ids;
    final trips = await _loadTrips(ids);
    if (isDisposed || !identical(ids, _tripIds)) return;
    _trips = trips;
    notify();
  }
}
