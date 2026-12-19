import 'package:flutter/foundation.dart';

import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/utils/debug_log.dart';

/// State of the "Session expired" sheet: logging the same user back in,
/// and why it failed.
class ReLoginController extends ChangeNotifier {
  ReLoginController(this.auth);

  final TrainlogProvider auth;

  bool _busy = false;
  ReLoginFailure? _failure;
  bool _disposed = false;

  bool get busy => _busy;

  /// Why the last try failed; null before a try and after a success.
  ReLoginFailure? get failure => _failure;

  /// The server address the user logs back in to.
  String get instanceUrl => auth.instanceUrl;

  /// Logs back in with [password]; true once logged in.
  Future<bool> submit(String password) async {
    if (_busy) return false;
    _busy = true;
    _failure = null;
    notifyListeners();
    final failure = await auth.reLogin(password);
    debugLog('ReLogin: result=${failure ?? 'success'}', level: LogLevel.info);
    _busy = false;
    _failure = failure;
    if (!_disposed) notifyListeners();
    return failure == null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
