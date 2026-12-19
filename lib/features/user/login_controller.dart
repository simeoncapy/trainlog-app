import 'package:flutter/foundation.dart';

import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/utils/debug_log.dart';

/// State of the login page: logging in, and why the last try failed.
class LoginController extends ChangeNotifier {
  LoginController({required this.auth, required this.settings}) {
    // Start on the instance used last.
    final last = settings.lastUsedInstanceUrl;
    if (last != null && last != auth.instanceUrl) {
      auth.setInstanceUrl(last);
    }
  }

  final TrainlogProvider auth;
  final SettingsProvider settings;

  bool _loggingIn = false;
  bool _failed = false;
  String? _errorDetail;
  bool _disposed = false;

  bool get loggingIn => _loggingIn;

  /// The last try failed (the view says so, with [errorDetail]).
  bool get failed => _failed;

  /// The server's reason for the last failure, if it gave one.
  String? get errorDetail => _errorDetail;

  /// Logs in; false when it failed (see [failed] and [errorDetail]).
  Future<bool> login(String username, String password) async {
    if (_loggingIn) return false;
    _loggingIn = true;
    _failed = false;
    _errorDetail = null;
    notifyListeners();

    var success = false;
    debugLog('LoginController: submitting for $username', level: LogLevel.info);
    try {
      success = await auth.login(
        username: username,
        password: password,
        settings: settings,
      );
      if (success) settings.setShouldLoadTripsFromApi(true);
    } catch (_) {
      success = false;
    }
    if (!success) {
      _failed = true;
      _errorDetail = auth.error;
      debugLog('LoginController: failed — ${auth.error}', level: LogLevel.error);
    }
    _loggingIn = false;
    if (!_disposed) notifyListeners();
    return success;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
