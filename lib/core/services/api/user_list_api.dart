import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';

/// The server predates `fromApp` on the page asked for: it answered with the
/// web page instead of its data.
class ServerTooOldException implements Exception {
  const ServerTooOldException(this.path);

  final String path;

  @override
  String toString() => 'ServerTooOldException: $path answered with a web page';
}

/// The server refused a change to a tag, a ticket or a friendship.
class UserListActionException implements Exception {
  const UserListActionException({this.statusCode, this.code});

  final int? statusCode;

  /// Why, when the server says so (`tagInviteNotFriend`…).
  final String? code;

  @override
  String toString() => 'UserListActionException($statusCode): $code';
}

/// Pages of the website that give the app their data as JSON, and the actions
/// they offer.
abstract class UserListApi {
  UserListApi(this.client);

  final TrainlogHttpClient client;

  /// Asks a page or an action of the website for its answer to the app:
  /// JSON, and a 403 rather than a 401 (an expired session) for what is not
  /// the user's.
  static const fromAppQuery = {'fromApp': 'true'};

  Future<Map<String, dynamic>> readPage(String path) async {
    final res = await client.safeGet<dynamic>(path, query: fromAppQuery);
    final data = res.data;
    if (data is Map<String, dynamic>) return data;
    throw ServerTooOldException(path);
  }

  Future<Map<String, dynamic>> act(
    String path, [
    Map<String, dynamic> form = const {},
  ]) async {
    final res = await client.safePost<dynamic>(
      path,
      query: fromAppQuery,
      data: form,
    );
    final data = res.data;
    if (res.statusCode == 200 && data is Map<String, dynamic>) return data;
    // A redirect: the action of an older server, which does not say how it went.
    if ((res.statusCode ?? 0) < 400) throw ServerTooOldException(path);
    throw UserListActionException(
      statusCode: res.statusCode,
      code: data is Map ? data['message'] as String? : null,
    );
  }
}

/// Fields of a form, without those left empty.
Map<String, dynamic> formFields(Map<String, Object?> fields) => {
  for (final e in fields.entries)
    if (e.value != null) e.key: e.value,
};

/// A date as the server's forms take it.
String? formDate(DateTime? date) =>
    date?.toIso8601String().substring(0, 10);
