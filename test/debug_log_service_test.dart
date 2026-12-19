// Unit tests for DebugLogService: file writes, enable/disable, size cap,
// read and clear.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:trainlog_app/core/services/debug_log_service.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('debug_log_test');
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('disabled by default: log() writes nothing', () async {
    final service = DebugLogService(logDirectory: tempDir);
    await service.log('hello');
    final file = File(p.join(tempDir.path, DebugLogService.fileName));
    expect(file.existsSync(), isFalse);
  });

  test('enable() then log() appends to the file', () async {
    final service = DebugLogService(logDirectory: tempDir);
    await service.enable();
    await service.log('hello');
    await service.log('world');

    final text = await service.readLog();
    expect(text, isNotNull);
    expect(text, contains('hello'));
    expect(text, contains('world'));
    expect(await service.logFilePath(), p.join(tempDir.path, DebugLogService.fileName));
  });

  test('disable() stops new writes but keeps existing content', () async {
    final service = DebugLogService(logDirectory: tempDir);
    await service.enable();
    await service.log('kept');
    await service.disable();
    await service.log('dropped');

    final text = await service.readLog();
    expect(text, contains('kept'));
    expect(text, isNot(contains('dropped')));
  });

  test('file stays under the size cap', () async {
    final service = DebugLogService(logDirectory: tempDir, maxBytes: 2048);
    await service.enable();
    final line = 'x' * 100;
    for (var i = 0; i < 100; i++) {
      await service.log(line);
    }

    final file = await service.logFile();
    expect(file, isNotNull);
    expect(await file!.length(), lessThanOrEqualTo(2048));
  });

  test('clear() empties the log', () async {
    final service = DebugLogService(logDirectory: tempDir);
    await service.enable();
    await service.log('hello');
    expect(await service.readLog(), isNotNull);

    await service.clear();
    expect(await service.readLog(), isNull);
  });
}