import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:trainlog_app/core/data/database_manager.dart';
import 'package:trainlog_app/utils/cached_data_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('opened by several at once, the migrations run once; a failed opening '
      'is tried again', () async {
    final dir = Directory.systemTemp.createTempSync('trainlog_db');
    addTearDown(() => dir.deleteSync(recursive: true));

    // A folder is no database.
    AppCacheFilePath.database = dir.path;
    await expectLater(DatabaseManager.database, throwsA(anything));

    AppCacheFilePath.database = p.join(dir.path, 'trainlog.db');
    final opened = await Future.wait([
      for (var i = 0; i < 3; i++) DatabaseManager.database,
    ]);
    final db = opened.first;
    addTearDown(db.close);
    expect(opened, everyElement(same(db)));
    expect(await db.query('_migrations'), isNotEmpty);
    expect(await db.query('user_lists'), isEmpty);
  });
}
