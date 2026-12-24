import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:trainlog_app/core/data/database_manager.dart';

/// The user's lists that are always fetched whole (tags, tickets, friends), kept as the
/// server sent them so they stay readable offline.
///
/// They are not columns of the trips: a trip is not marked as modified when a
/// tag is put on it or a ticket is deleted, so the trip sync would miss it.
class UserListsStore {
  UserListsStore({Future<Database> Function()? database})
    : _database = database ?? (() => DatabaseManager.database);

  static const _table = 'user_lists';

  final Future<Database> Function() _database;

  /// The list [name] of [username], or null when none was saved.
  Future<Map<String, dynamic>?> load(String name, String username) async {
    final rows = await (await _database()).query(
      _table,
      where: 'name = ? AND username = ?',
      whereArgs: [name, username],
    );
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['json'] as String) as Map<String, dynamic>;
  }

  Future<void> save(
    String name,
    String username,
    Map<String, dynamic> json,
  ) async {
    await (await _database()).insert(_table, {
      'name': name,
      'username': username,
      'json': jsonEncode(json),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> clear(String name) async {
    await (await _database()).delete(
      _table,
      where: 'name = ?',
      whereArgs: [name],
    );
  }
}
