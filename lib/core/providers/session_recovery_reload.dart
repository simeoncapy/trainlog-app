import 'package:flutter/foundation.dart';

import 'package:trainlog_app/core/providers/trainlog_provider.dart';

/// Reloads a page's data once the session recovers after it expired.
///
/// An expired session makes any server fetch fail with a
/// [SessionExpiredException]; the user logs back in through the re-auth sheet,
/// which flips [TrainlogProvider.sessionExpired] back to false and notifies.
/// Nothing else tells a page that it should try again, so a page left with an
/// error stays stuck until a manual refresh. A provider mixing this in calls
/// [initSessionRecovery] in its constructor with its reload callback and is
/// then reloaded exactly once when the session transitions from expired to
/// healthy.
mixin SessionRecoveryReload on ChangeNotifier {
  TrainlogProvider? _recoveryAuth;
  bool _recoveryWasExpired = false;
  VoidCallback? _onRecovered;

  /// Subscribes to [auth] and calls [onRecovered] when the session recovers
  /// from an expired state. Safe to call once from the constructor.
  void initSessionRecovery(TrainlogProvider auth, VoidCallback onRecovered) {
    _recoveryAuth = auth;
    _onRecovered = onRecovered;
    _recoveryWasExpired = auth.sessionExpired;
    auth.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    final auth = _recoveryAuth;
    final onRecovered = _onRecovered;
    if (auth == null || onRecovered == null) return;
    final expired = auth.sessionExpired;
    final recovered = _recoveryWasExpired && !expired;
    // Track the state even when nothing recovered, so the edge is detected
    // whenever the session later goes back to healthy.
    _recoveryWasExpired = expired;
    if (recovered) onRecovered();
  }

  @override
  void dispose() {
    _recoveryAuth?.removeListener(_onAuthChanged);
    _recoveryAuth = null;
    super.dispose();
  }
}