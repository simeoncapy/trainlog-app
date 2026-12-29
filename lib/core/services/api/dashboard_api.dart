import 'package:dio/dio.dart';
import 'package:trainlog_app/core/data/models/dashboard.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';

/// The server did not answer with the data asked for (an error status, the
/// login page of an expired session, a body that is not JSON).
class DashboardApiException implements Exception {
  const DashboardApiException(this.path, [this.cause]);

  final String path;
  final Object? cause;

  @override
  String toString() => 'DashboardApiException($path, $cause)';
}

/// The dashboard domain: the `/u/<username>/dashboard_*` routes of the
/// server (`src/api/dashboard.py`), and the live delays of the trip in
/// progress (`/u/<username>/current/live`, `src/api/motis.py`).
///
/// Every call throws a [DashboardApiException] when it fails, so that each
/// block of the page can show its own error.
class DashboardApi {
  DashboardApi(this._client);

  final TrainlogHttpClient _client;

  Future<DashboardTotals> fetchTotals(String username) async =>
      DashboardTotals.fromJson(await _getMap('/u/$username/dashboard_totals'));

  Future<DashboardTrips> fetchTrips(String username) async =>
      DashboardTrips.fromJson(await _getMap('/u/$username/dashboard_trips'));

  /// The trip in progress, or null when there is none.
  Future<DashboardCurrentTrip?> fetchCurrentTrip(String username) async {
    final data = await _get('/u/$username/dashboard_current_trip');
    if (data == null || data is String && data.trim() == 'null') return null;
    if (data is! Map) {
      throw DashboardApiException('dashboard_current_trip', data.runtimeType);
    }
    return DashboardCurrentTrip.fromJson(data.cast<String, dynamic>());
  }

  Future<DashboardFriends> fetchFriends(String username) async =>
      DashboardFriends.fromJson(await _getMap('/u/$username/dashboard_friends'));

  /// The years with trips, the latest first.
  Future<List<int>> fetchYears(String username) async {
    final json = await _getMap('/u/$username/dashboard_years');
    final years = json['years'];
    if (years is! List) return const [];
    return [
      for (final y in years)
        if (y is num) y.toInt() else if (int.tryParse('$y') case final int v) v,
    ];
  }

  /// The summary of [year]; it also carries the all-time highlights.
  ///
  /// The money is converted to [currency] (an ISO code) when it is given and
  /// the server knows it; otherwise to the account's currency. The answer
  /// says which one it used.
  Future<DashboardYear> fetchYear(
    String username,
    int year, {
    String? currency,
  }) async =>
      DashboardYear.fromJson(
        await _getMap('/u/$username/dashboard_year', {
          'year': year,
          if (currency != null && currency.isNotEmpty) 'currency': currency,
        }),
      );

  /// The ranks for [year], or for all time when null.
  Future<DashboardLeaderboard> fetchLeaderboard(
    String username, {
    int? year,
  }) async =>
      DashboardLeaderboard.fromJson(
        await _getMap(
          '/u/$username/dashboard_leaderboard',
          year == null ? null : {'year': year},
        ),
      );

  /// Whether the trip in progress has live data, and its delays.
  Future<DashboardLiveUpdate> checkLive(String username) async =>
      DashboardLiveUpdate.fromJson(await _getMap('/u/$username/current/live'));

  /// Loads the live delays of the trip in progress and saves them to it.
  Future<DashboardLiveUpdate> refreshLive(String username) async {
    final path = '/u/$username/current/live';
    try {
      final res = await _client.safePost<dynamic>(
        path,
        headers: const {'X-Requested-With': 'XMLHttpRequest'},
        validateStatus: (s) => s != null && s >= 200 && s < 300,
      );
      final data = res.data;
      if (data is! Map) throw DashboardApiException(path, data.runtimeType);
      return DashboardLiveUpdate.fromJson(data.cast<String, dynamic>());
    } on DioException catch (e) {
      throw DashboardApiException(path, e);
    }
  }

  Future<Object?> _get(String path, [Map<String, dynamic>? query]) async {
    try {
      final res = await _client.safeGet<dynamic>(
        path,
        query: query,
        validate: (s) => s != null && s >= 200 && s < 300,
      );
      return res.data;
    } on DioException catch (e) {
      throw DashboardApiException(path, e);
    }
  }

  Future<Map<String, dynamic>> _getMap(
    String path, [
    Map<String, dynamic>? query,
  ]) async {
    final data = await _get(path, query);
    if (data is! Map) throw DashboardApiException(path, data.runtimeType);
    return data.cast<String, dynamic>();
  }
}
