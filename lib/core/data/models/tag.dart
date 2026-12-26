import 'package:trainlog_app/utils/json_utils.dart';

/// What a tag gathers: one journey, or trips around a theme.
enum TagType {
  voyage,
  collection;

  static TagType parse(Object? raw) =>
      raw == collection.name ? collection : voyage;
}

/// Someone a tag is shared with.
class TagMember {
  const TagMember({required this.username, required this.accepted});

  factory TagMember.fromJson(Map<String, dynamic> json) => TagMember(
    username: json['username'] as String,
    accepted: json['status'] == 'accepted',
  );

  final String username;

  /// False while the invitation is pending.
  final bool accepted;
}

class Tag {
  const Tag({
    required this.uid,
    required this.uuid,
    required this.name,
    required this.colour,
    required this.type,
    required this.owner,
    required this.isOwner,
    required this.isShared,
    required this.tripIds,
    required this.tripCount,
    required this.length,
    required this.duration,
    required this.latestTripEnd,
    required this.members,
  });

  factory Tag.fromJson(Map<String, dynamic> json) => Tag(
    uid: jsonInt(json['uid'])!,
    uuid: json['uuid'] as String?,
    name: json['name'] as String,
    colour: json['colour'] as String? ?? fallbackTagColour,
    type: TagType.parse(json['type']),
    owner: json['owner'] as String,
    isOwner: json['is_owner'] == true,
    isShared: json['is_shared'] == true,
    tripIds: {for (final id in json['trip_ids'] as List) jsonInt(id)!},
    tripCount: jsonInt(json['trip_count']) ?? 0,
    length: jsonDouble(json['length']) ?? 0,
    duration: Duration(seconds: (jsonDouble(json['duration']) ?? 0).round()),
    latestTripEnd: jsonDate(json['latest_trip_end']),
    members: [
      for (final m in json['members'] as List)
        TagMember.fromJson(m as Map<String, dynamic>),
    ],
  );

  final int uid;
  /// Null for some tags made before the website gave them one.
  final String? uuid;
  final String name;

  /// As the server has it: `#rrggbb`; [fallbackTagColour] for a tag that has
  /// none.
  final String colour;
  final TagType type;
  final String owner;

  /// Only the owner edits, deletes and shares a tag.
  final bool isOwner;
  final bool isShared;

  /// Every trip of the tag, those of its other members included.
  final Set<int> tripIds;
  final int tripCount;

  /// In metres.
  final double length;
  final Duration duration;
  final DateTime? latestTripEnd;
  final List<TagMember> members;
}

/// A tag someone else wants to share with the user.
class TagInvitation {
  const TagInvitation({
    required this.tagId,
    required this.name,
    required this.colour,
    required this.owner,
  });

  factory TagInvitation.fromJson(Map<String, dynamic> json) => TagInvitation(
    tagId: jsonInt(json['tag_id'])!,
    name: json['name'] as String,
    colour: json['colour'] as String? ?? fallbackTagColour,
    owner: json['owner'] as String,
  );

  final int tagId;
  final String name;
  final String colour;
  final String owner;
}

/// All that `tag_list?fromApp=true` says.
class TagList {
  const TagList({
    this.tags = const [],
    this.invitations = const [],
    this.friends = const [],
    this.suggestedColour,
  });

  factory TagList.fromJson(Map<String, dynamic> json) => TagList(
    tags: [
      for (final t in json['tags'] as List)
        Tag.fromJson(t as Map<String, dynamic>),
    ],
    invitations: [
      for (final i in json['invitations'] as List)
        TagInvitation.fromJson(i as Map<String, dynamic>),
    ],
    friends: [for (final f in json['friends'] as List) f as String],
    suggestedColour: json['suggested_colour'] as String?,
  );

  final List<Tag> tags;
  final List<TagInvitation> invitations;

  /// The usernames the user may invite to a tag.
  final List<String> friends;

  /// A colour unlike those of the user's tags, for a new one.
  final String? suggestedColour;

  Tag? byId(int uid) => tags.where((t) => t.uid == uid).firstOrNull;

  List<Tag> ofTrip(int tripId) => [
    for (final tag in tags)
      if (tag.tripIds.contains(tripId)) tag,
  ];
}

/// The colour shown for a tag the server keeps without one (older tags may
/// have none: the column allows it).
const fallbackTagColour = '#9e9e9e';

/// The ready-made colours, as the server takes them.
const tagColours = [
  '#e53935',
  '#fb8c00',
  '#fdd835',
  '#7cb342',
  '#2e7d32',
  '#00897b',
  '#00acc1',
  '#1e88e5',
  '#3949ab',
  '#8e24aa',
  '#d81b60',
  '#6d4c41',
];
