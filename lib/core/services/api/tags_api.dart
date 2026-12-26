import 'package:dio/dio.dart' show Headers;
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/services/api/user_list_api.dart';
import 'package:trainlog_app/utils/json_utils.dart';

/// The user's tags, and those shared with them.
class TagsApi extends UserListApi {
  TagsApi(super.client);

  Future<Map<String, dynamic>> fetch(String username) =>
      readPage('/u/$username/tag_list');

  /// Creates a tag and returns its id.
  Future<int> create(
    String username, {
    required String name,
    required String colour,
    required TagType type,
  }) async {
    final answer = await act(
      '/u/$username/submit_tag',
      _form(name, colour, type),
    );
    return jsonInt(answer['uid'])!;
  }

  Future<void> update(
    String username,
    int tagId, {
    required String name,
    required String colour,
    required TagType type,
  }) => act('/u/$username/update_tag/$tagId', _form(name, colour, type));

  /// The tag's trips are kept, without it.
  Future<void> delete(String username, int tagId) =>
      act('/u/$username/delete_tag/$tagId');

  /// Returns what came of it: `tagInviteSent`, or `tagInviteExists` when
  /// they were all invited already.
  Future<String?> invite(String username, int tagId, List<String> friends) async =>
      (await act('/u/$username/tag/$tagId/invite', {
            'friend_username': friends,
          }))['message']
          as String?;

  Future<void> respond(String username, int tagId, {required bool accept}) =>
      act('/u/$username/tag/$tagId/respond', {
        'action': accept ? 'accept' : 'decline',
      });

  /// Takes the user's trips off a tag shared with them.
  Future<void> leave(String username, int tagId) =>
      act('/u/$username/tag/$tagId/leave');

  Future<void> removeMember(String username, int tagId, String member) =>
      act('/u/$username/tag/$tagId/remove_member', {'member_username': member});

  /// Puts one of the user's trips in a tag, or takes it out.
  Future<void> setOnTrip(
    String username,
    int tagId,
    int tripId, {
    required bool attached,
  }) async {
    final path = '/u/$username/${attached ? 'attach_tag' : 'detach_tag'}';
    // fromApp: a tag deleted or left meanwhile answers 403, not the 401 of an
    // expired session.
    final res = await client.safePost<dynamic>(
      path,
      query: UserListApi.fromAppQuery,
      data: {
        'tag_id': tagId,
        'trip_ids': [tripId],
      },
      contentType: Headers.jsonContentType,
    );
    if (res.statusCode != 200) {
      throw UserListActionException(statusCode: res.statusCode);
    }
  }

  static Map<String, dynamic> _form(String name, String colour, TagType type) =>
      {'name': name, 'colour': colour, 'type': type.name};
}
