import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

String _levelTag(LogLevel level) {
  switch (level) {
    case LogLevel.debug:
      return 'DEBUG';
    case LogLevel.info:
      return 'INFO';
    case LogLevel.warning:
      return 'WARNING';
    case LogLevel.error:
      return 'ERROR';
  }
}

/// Emits a log line via [debugPrint], prefixed with a level tag and
/// annotated with the caller's file and line number.
void debugLog(
  String message, {
  LogLevel level = LogLevel.info,
}) {
  final location = _callerLocation();
  debugPrint('${_levelTag(level)} $message  ($location)');
}

/// Finds the first stack frame that originates from a `trainlog_app` source
/// file outside of this helper, returning `file:line`.
String _callerLocation() {
  for (final frame in StackTrace.current.toString().split('\n')) {
    final match = RegExp(r'\(file://[^)]*?([^/:]+\.dart):(\d+):\d+\)')
        .firstMatch(frame);
    if (match != null) {
      final file = match.group(1)!;
      if (file != 'debug_log.dart') {
        return '$file:${match.group(2)}';
      }
    }
  }
  return 'unknown';
}