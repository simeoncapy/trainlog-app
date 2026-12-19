import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Captures the app's logs to a plain-text file on the device so they can be
/// debugged without attaching to a developer machine.
///
/// It works by overriding the global [debugPrint] function in [install], so
/// every existing `debugPrint(...)` call in the app is also written to the log
/// file. [FlutterError.onError] and [PlatformDispatcher.onError] are wired to
/// the same file so unhandled errors are captured too.
///
/// Writing is disabled by default and nothing is created until [enable] is
/// called (from the Settings toggle). Writes are serialised through an
/// internal future queue so they never block the UI, and the file is capped so
/// it cannot fill the device.
class DebugLogService {
  DebugLogService({Directory? logDirectory, int maxBytes = _defaultMaxBytes})
      : _logDirectory = logDirectory,
        _maxBytes = maxBytes;

  static DebugLogService? _instance;

  /// The app-wide instance. Use [enable]/[disable] from Settings.
  static DebugLogService get instance => _instance ??= DebugLogService();

  static const String fileName = 'log.txt';
  static const int _defaultMaxBytes = 4 * 1024 * 1024;

  final Directory? _logDirectory;
  final int _maxBytes;

  bool _enabled = false;
  bool get enabled => _enabled;

  DebugPrintCallback? _originalDebugPrint;
  Directory? _resolvedDir;
  Future<void> _writes = Future.value();

  /// Installs the global log tee. Call once at startup, after the binding is
  /// initialised. Safe to call multiple times (only the first installs).
  void install() {
    if (_originalDebugPrint != null) return;
    _originalDebugPrint = debugPrint;

    debugPrint = (String? message, {int? wrapWidth}) {
      _originalDebugPrint!(message, wrapWidth: wrapWidth);
      _write(message);
    };

    FlutterError.onError = (FlutterErrorDetails details) {
      _write('ERROR: ${details.exception}');
      final stack = details.stack;
      if (stack != null) _write('$stack');
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      _write('FATAL: $error\n$stack');
      return true;
    };
  }

  /// Turns file logging on. Also flushes anything already queued.
  Future<void> enable() async {
    _enabled = true;
    await _writes;
  }

  /// Turns file logging off. Already-written content is kept.
  Future<void> disable() async {
    _enabled = false;
    await _writes;
  }

  /// Explicitly append [message] to the log (bypasses the [debugPrint] tee).
  /// Used by tests; the rest of the app goes through [debugPrint].
  Future<void> log(String message) async {
    _write(message);
    await _writes;
  }

  /// The log file itself, or null if it does not exist yet.
  Future<File?> logFile() async {
    await _writes;
    final file = await _logFile();
    if (file == null || !file.existsSync()) return null;
    return file;
  }

  /// The absolute path of the log file, or null if there is no log yet.
  Future<String?> logFilePath() async {
    final file = await logFile();
    return file?.path;
  }

  /// The current plain-text contents of the log, or null if there is none.
  Future<String?> readLog() async {
    await _writes;
    final file = await _logFile();
    if (file == null || !file.existsSync()) return null;
    return file.readAsStringSync();
  }

  /// Deletes the log file. Runs on the write queue so it cannot race a write.
  Future<void> clear() async {
    await (_writes = _writes.then((_) async {
      try {
        final file = await _logFile();
        if (file != null && file.existsSync()) await file.delete();
      } catch (_) {}
    }));
  }

  void _write(String? message) {
    if (!_enabled || message == null || message.isEmpty) return;
    final text = message;
    _writes = _writes.then((_) async {
      try {
        final file = await _logFile();
        if (file == null) return;
        await _append(file, text);
      } catch (_) {}
    });
  }

  Future<File?> _logFile() async {
    final dir = await _resolveDir();
    if (dir == null) return null;
    final file = File(p.join(dir.path, fileName));
    await file.parent.create(recursive: true);
    return file;
  }

  Future<Directory?> _resolveDir() async {
    if (_resolvedDir != null) return _resolvedDir;
    if (_logDirectory != null) {
      _resolvedDir = _logDirectory;
      return _resolvedDir;
    }
    try {
      final docs = await getApplicationDocumentsDirectory();
      _resolvedDir = Directory(p.join(docs.path, 'logs'));
      return _resolvedDir;
    } catch (_) {
      return null;
    }
  }

  Future<void> _append(File file, String text) async {
    if (file.existsSync() && file.lengthSync() > _maxBytes) {
      await _trim(file);
    }
    await file.writeAsString(
      '${DateTime.now().toIso8601String()} $text\n',
      mode: FileMode.append,
    );
  }

  /// Keeps the file under [_maxBytes] by dropping its oldest half.
  Future<void> _trim(File file) async {
    final text = file.readAsStringSync();
    if (text.length <= _maxBytes) return;
    final start = text.length - (_maxBytes ~/ 2);
    await file.writeAsString(start > 0 ? text.substring(start) : text);
  }
}