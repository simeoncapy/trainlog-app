import 'package:flutter/foundation.dart';

import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/services/api/api_import.dart';
import 'package:trainlog_app/core/services/signup_captcha.dart';
import 'package:trainlog_app/utils/debug_log.dart';

/// Why creating the account failed. The views turn it into words.
enum SignupError {
  /// The server could not be reached.
  unreachable,

  /// The account was created but logging in failed.
  loginFailed,

  /// The server refused, with its own message ([SignupController.serverMessage]).
  server,

  /// Anything else.
  generic,
}

/// State of the sign-up page: the anti-bot challenge solved in the
/// background, the request, and why it failed.
class SignupController extends ChangeNotifier {
  SignupController({required this.auth, required this.settings})
    // Solve the anti-bot challenge while the user fills in the form.
    : _captcha = SignupCaptcha(auth.fetchSignupChallenge)..prepare();

  final TrainlogProvider auth;
  final SettingsProvider settings;
  final SignupCaptcha _captcha;

  bool _signingUp = false;
  bool _verifying = false;
  SignupError? _error;
  String? _serverMessage;
  bool _disposed = false;

  bool get signingUp => _signingUp;

  /// Waiting on the anti-bot challenge.
  bool get verifying => _verifying;

  SignupError? get error => _error;

  /// The server's own words, for [SignupError.server].
  String? get serverMessage => _serverMessage;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Creates the account and logs in; true when both worked.
  Future<bool> signup({
    required String email,
    required String username,
    required String password,
  }) async {
    if (_signingUp) return false;
    _signingUp = true;
    _error = null;
    _serverMessage = null;
    _notify();

    var ok = false;
    debugLog('SignupController: submitting for $username', level: LogLevel.info);
    try {
      var res = await _attempt(email, username, password);
      // A refused captcha is usually an expired or already used challenge:
      // retry once with a fresh one (_attempt already asked for it) before
      // bothering the user.
      if (!res.success && res.isCaptchaError && !_disposed) {
        res = await _attempt(email, username, password);
      }
      if (res.success) {
        ok = true;
        settings.setShouldLoadTripsFromApi(true);
      } else {
        switch (res.code) {
          case 'unreachable':
            _error = SignupError.unreachable;
          case 'login_failed':
            _error = SignupError.loginFailed;
          default:
            _serverMessage = res.message;
            _error = res.message == null
                ? SignupError.generic
                : SignupError.server;
        }
      }
    } catch (e) {
      _error = isServerUnreachable(e)
          ? SignupError.unreachable
          : SignupError.generic;
    }
    _signingUp = false;
    _verifying = false;
    _notify();
    return ok;
  }

  Future<SignupResult> _attempt(
    String email,
    String username,
    String password,
  ) async {
    _verifying = true;
    _notify();
    final String altcha;
    try {
      altcha = await _captcha.payload();
    } finally {
      _verifying = false;
      _notify();
    }
    try {
      return await auth.signup(
        username: username,
        password: password,
        email: email,
        altcha: altcha,
        settings: settings,
      );
    } finally {
      // The server accepts each solved challenge only once.
      _captcha.reset();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
