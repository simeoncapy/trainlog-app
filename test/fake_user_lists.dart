import 'package:trainlog_app/core/data/user_lists_store.dart';

/// The local store of the tags and tickets, in memory.
class FakeUserListsStore extends UserListsStore {
  final Map<String, (String, Map<String, dynamic>)> saved = {};

  @override
  Future<Map<String, dynamic>?> load(String name, String username) async {
    final row = saved[name];
    return row != null && row.$1 == username ? row.$2 : null;
  }

  @override
  Future<void> save(
    String name,
    String username,
    Map<String, dynamic> json,
  ) async => saved[name] = (username, json);

  @override
  Future<void> clear(String name) async => saved.remove(name);
}

/// A tag as `tag_list?fromApp=true` gives it.
Map<String, dynamic> tagJson({
  int uid = 1,
  String name = 'Japan 2025',
  String type = 'voyage',
  bool isOwner = true,
  String owner = 'alice',
  List<int> tripIds = const [10, 11],
  List<Map<String, dynamic>> members = const [],
}) => {
  'uid': uid,
  'uuid': 'uuid-$uid',
  'name': name,
  'colour': '#ff8800',
  'type': type,
  'owner': owner,
  'is_owner': isOwner,
  'is_shared': members.isNotEmpty,
  'trip_ids': tripIds,
  'trip_count': tripIds.length,
  'duration': 7200,
  'length': 250000,
  'latest_trip_end': '2025-04-02T18:30:00',
  'members': members,
};

Map<String, dynamic> tagListJson(
  List<Map<String, dynamic>> tags, {
  List<Map<String, dynamic>> invitations = const [],
  List<String> friends = const [],
}) => {
  'tags': tags,
  'invitations': invitations,
  'friends': friends,
  'suggested_colour': '#3366cc',
};

/// A ticket as `ticket_list?fromApp=true` gives it.
Map<String, dynamic> ticketJson({
  int uid = 1,
  String name = 'Interrail',
  String state = 'valid',
  Map<String, dynamic> more = const {},
}) => {
  'uid': uid,
  'name': name,
  'price': 300.0,
  'currency': 'EUR',
  'user_price': 300.0,
  'purchasing_date': '2025-03-01',
  'valid_from': null,
  'valid_until': null,
  'valid_on': null,
  'uses': null,
  'use_minutes': null,
  'used': 0,
  'auto_renew': false,
  'active': true,
  'state': state,
  'elapsed': null,
  'operator': null,
  'secondary_operators': null,
  'product': null,
  'logo': null,
  'active_countries': null,
  'notes': null,
  'km': 0,
  'per_trip': null,
  'trip_count': 0,
  ...more,
};

Map<String, dynamic> ticketListJson(
  List<Map<String, dynamic>> tickets, {
  List<Map<String, dynamic>>? groups,
  Map<String, dynamic> trips = const {},
}) => {
  'tickets': tickets,
  'groups':
      groups ??
      [
        for (final t in tickets)
          {
            'name': t['name'],
            'live': const {'valid', 'active', 'upcoming'}.contains(t['state']),
            'spent': t['user_price'],
            'trips': t['trip_count'],
            'km': t['km'],
            'per_trip': t['per_trip'],
            'per_km': null,
            'countries': t['active_countries'],
            'secondary_operators': const <String>[],
            'operators': [?t['operator']],
            'ticket_ids': [t['uid']],
            'mixed': const <String>[],
            'mixed_names': false,
          },
      ],
  'trips': trips,
  'user_currency': 'EUR',
  'min_renew_days': 28,
};

/// Someone in `friends?fromApp=true`.
Map<String, dynamic> friendJson(
  int uid,
  String username, {
  Map<String, dynamic> more = const {},
}) => {'uid': uid, 'username': username, 'since': '2026-03-14', ...more};

Map<String, dynamic> friendListJson({
  List<Map<String, dynamic>> friends = const [],
  List<Map<String, dynamic>> incoming = const [],
  List<Map<String, dynamic>> outgoing = const [],
}) => {'friends': friends, 'incoming': incoming, 'outgoing': outgoing};
