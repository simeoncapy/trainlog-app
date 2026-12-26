import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/providers/user_list_provider.dart';
import 'package:trainlog_app/core/services/api/tags_api.dart';

/// The user's tags, those shared with them, and their pending invitations.
class TagsProvider extends UserListProvider<TagList, TagsApi> {
  TagsProvider({super.store});

  @override
  String get storeName => 'tags';

  @override
  TagList get emptyList => const TagList();

  @override
  TagList parse(Map<String, dynamic> json) => TagList.fromJson(json);

  @override
  Future<Map<String, dynamic>> fetch(TagsApi api, String username) =>
      api.fetch(username);

  /// Creates a tag and returns its id.
  Future<int> create({
    required String name,
    required String colour,
    required TagType type,
  }) => change(
    (api, user) => api.create(user, name: name, colour: colour, type: type),
  );

  Future<void> update(
    int tagId, {
    required String name,
    required String colour,
    required TagType type,
  }) => change(
    (api, user) =>
        api.update(user, tagId, name: name, colour: colour, type: type),
  );

  Future<void> delete(int tagId) =>
      change((api, user) => api.delete(user, tagId));

  /// Returns what came of it (see [TagsApi.invite]).
  Future<String?> invite(int tagId, List<String> friends) =>
      change((api, user) => api.invite(user, tagId, friends));

  Future<void> respond(int tagId, {required bool accept}) =>
      change((api, user) => api.respond(user, tagId, accept: accept));

  Future<void> leave(int tagId) =>
      change((api, user) => api.leave(user, tagId));

  Future<void> removeMember(int tagId, String member) =>
      change((api, user) => api.removeMember(user, tagId, member));

  /// Gives a trip exactly the tags [tagIds].
  Future<void> setTripTags(int tripId, Set<int> tagIds) =>
      change((api, user) async {
        final current = {for (final tag in list.ofTrip(tripId)) tag.uid};
        for (final id in tagIds.difference(current)) {
          await api.setOnTrip(user, id, tripId, attached: true);
        }
        for (final id in current.difference(tagIds)) {
          await api.setOnTrip(user, id, tripId, attached: false);
        }
      });
}
