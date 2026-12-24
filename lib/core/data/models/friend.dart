import 'package:trainlog_app/utils/json_utils.dart';

/// A friend, or someone a friend request is pending with.
class Friend {
  const Friend({
    required this.uid,
    required this.username,
    this.since,
    this.trips = 0,
    this.km = 0,
    this.isTravelling = false,
  });

  factory Friend.fromJson(Map<String, dynamic> json) => Friend(
    uid: jsonInt(json['uid'])!,
    username: json['username'] as String,
    since: jsonDate(json['since']),
    trips: jsonInt(json['trips']) ?? 0,
    km: jsonInt(json['km']) ?? 0,
    isTravelling: json['traveling'] == true,
  );

  final int uid;
  final String username;

  /// The day the friendship was accepted, or the pending request was sent.
  final DateTime? since;

  /// What the user may see of a friend's past trips; 0 for a request.
  final int trips;
  final int km;

  /// On a trip right now, as far as the user may see.
  final bool isTravelling;
}

/// The user's friends and the requests waiting for an answer.
class FriendList {
  const FriendList({
    this.friends = const [],
    this.incoming = const [],
    this.outgoing = const [],
  });

  factory FriendList.fromJson(Map<String, dynamic> json) {
    List<Friend> read(String key) => [
      for (final f in json[key] as List)
        Friend.fromJson(f as Map<String, dynamic>),
    ];
    return FriendList(
      friends: read('friends'),
      incoming: read('incoming'),
      outgoing: read('outgoing'),
    );
  }

  final List<Friend> friends;

  /// Requests the user has to answer.
  final List<Friend> incoming;

  /// Requests the user sent.
  final List<Friend> outgoing;
}

/// Someone the search found: not a friend, and no request pending.
typedef FoundUser = ({int uid, String username});
