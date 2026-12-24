import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/user_lists_store.dart';
import 'package:trainlog_app/core/services/api/session_expiry.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/core/services/api/user_list_api.dart';

/// Why the last refresh of a list failed.
enum UserListError {
  offline,
  sessionExpired,

  /// The server does not give this list to the app: show its web page.
  serverTooOld,
  failed,
}

UserListError userListErrorOf(Object e) {
  if (e is ServerTooOldException) return UserListError.serverTooOld;
  if (e is DioException && e.error is SessionExpiredException) {
    return UserListError.sessionExpired;
  }
  if (isServerUnreachable(e)) return UserListError.offline;
  return UserListError.failed;
}

/// A list of the user that is always fetched whole (tags, tickets, friends): shown from
/// the local copy at once, then refreshed from the server.
abstract class UserListProvider<L, A extends UserListApi>
    extends ChangeNotifier {
  UserListProvider({UserListsStore? store}) : _store = store ?? UserListsStore();

  final UserListsStore _store;

  A? _api;
  String? _username;
  int _tripsRevision = 0;
  L? _list;
  UserListError? _error;
  Future<void>? _refresh;
  bool _refreshAgain = false;
  bool _disposed = false;

  /// Name of the list in the local store.
  @protected
  String get storeName;

  @protected
  L get emptyList;

  @protected
  L parse(Map<String, dynamic> json);

  @protected
  Future<Map<String, dynamic>> fetch(A api, String username);

  /// Empty until the first copy, local or not, is there (see [hasData]).
  L get list => _list ?? emptyList;
  bool get hasData => _list != null;
  bool get isRefreshing => _refresh != null;

  /// Null once a refresh succeeded.
  UserListError? get error => _error;

  /// [tripsRevision] is `TripsProvider.revision`: once trips changed, those of
  /// the list's items did too. Left out for a list that has none.
  void updateDeps({
    required A api,
    required String? username,
    int tripsRevision = 0,
  }) {
    _api = api;
    final tripsChanged = tripsRevision != _tripsRevision;
    // The first revision is the local trips being read, not a change.
    final firstTrips = _tripsRevision == 0;
    _tripsRevision = tripsRevision;
    if (username != _username) {
      _setUser(username);
    } else if (username != null && tripsChanged && !firstTrips) {
      unawaited(runInBackground(refresh));
    }
  }

  void _setUser(String? username) {
    final loggedOut = username == null && _username != null;
    _username = username;
    _list = null;
    _error = null;
    if (loggedOut) unawaited(_store.clear(storeName));
    if (username != null) {
      unawaited(
        runInBackground(() async {
          await _loadLocalCopy(username);
          await refresh();
        }),
      );
    }
  }

  Future<void> _loadLocalCopy(String username) async {
    try {
      final json = await _store.load(storeName, username);
      if (json == null || _username != username || hasData) return;
      _list = parse(json);
      _notify();
    } catch (e) {
      debugPrint('⚠️ $storeName: unreadable local copy: $e');
    }
  }

  /// Fetches the list again. A call made during a refresh starts another one
  /// after it, as what it waits for may have come too late for the first.
  Future<void> refresh() {
    if (_refresh != null) {
      _refreshAgain = true;
      return _refresh!;
    }
    return _refresh = _runRefresh();
  }

  Future<void> _runRefresh() async {
    // Lets the caller go on: this may run while providers are being updated.
    await Future<void>.value();
    do {
      _refreshAgain = false;
      _notify();
      await _fetchOnce();
    } while (_refreshAgain && !_disposed);
    _refresh = null;
    _notify();
  }

  Future<void> _fetchOnce() async {
    final api = _api;
    final username = _username;
    if (api == null || username == null) return;
    try {
      final json = await fetch(api, username);
      final parsed = parse(json);
      if (_username != username) return; // Logged out meanwhile.
      _list = parsed;
      _error = null;
      await _store.save(storeName, username, json);
    } catch (e) {
      if (_username != username) return;
      debugPrint('⚠️ $storeName refresh failed: $e');
      _error = userListErrorOf(e);
    }
  }

  /// Runs a change on the server, then reads the list again: the change may
  /// touch more than the item (statistics, renewals, groups). Throws when the
  /// change failed; a refresh that fails after it does not make it a failure.
  @protected
  Future<T> change<T>(Future<T> Function(A api, String username) action) async {
    final api = _api;
    final username = _username;
    if (api == null || username == null) {
      throw StateError('$storeName: no user signed in');
    }
    final result = await action(api, username);
    await refresh();
    return result;
  }

  /// Reads something else from the server; null when it cannot be had.
  @protected
  Future<T?> read<T>(Future<T> Function(A api, String username) request) async {
    final api = _api;
    final username = _username;
    if (api == null || username == null) return null;
    try {
      return await request(api, username);
    } catch (e) {
      debugPrint('⚠️ $storeName: request failed: $e');
      return null;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
