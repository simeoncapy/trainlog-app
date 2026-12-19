import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trainlog_app/features/user/cupertino/session_expiry_cupertino.dart';
import 'package:trainlog_app/features/user/material/session_expiry_material.dart';
import 'package:trainlog_app/features/user/re_login_controller.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/utils/debug_log.dart';

/// Handles an expired session around the signed-in app, without ever
/// deleting local data:
/// - shows a banner while the session is expired;
/// - opens the log-in-again sheet from the banner, or when the user starts
///   something that needs the server ([TrainlogProvider.loginPrompts]);
/// - re-checks a session that could not be verified at startup when the
///   app comes back to the foreground.
class SessionExpiryHost extends StatefulWidget {
  final Widget child;

  const SessionExpiryHost({super.key, required this.child});

  @override
  State<SessionExpiryHost> createState() => _SessionExpiryHostState();
}

class _SessionExpiryHostState extends State<SessionExpiryHost>
    with WidgetsBindingObserver {
  /// An action often fires several requests: when the sheet is dismissed,
  /// the ones still in flight must not reopen it straight away.
  static const Duration _reopenCooldown = Duration(seconds: 2);

  // Keeps the app's state when the banner appears or disappears above it.
  final GlobalKey _childKey = GlobalKey();
  StreamSubscription<void>? _prompts;
  bool _sheetOpen = false;
  DateTime? _sheetClosedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _prompts = context
        .read<TrainlogProvider>()
        .loginPrompts
        .listen((_) => _openSheet(fromBanner: false));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _prompts?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugLog('Lifecycle: $state', level: LogLevel.info);
    if (state != AppLifecycleState.resumed) return;
    final trips = context.read<TripsProvider>();
    context.read<TrainlogProvider>().revalidateSession().then((confirmed) {
      debugLog('Session revalidate on resume → confirmed=$confirmed', level: LogLevel.info);
      if (confirmed) trips.syncInBackground();
    });
  }

  Future<void> _openSheet({required bool fromBanner}) async {
    if (_sheetOpen || !mounted) return;
    final closedAt = _sheetClosedAt;
    if (!fromBanner &&
        closedAt != null &&
        DateTime.now().difference(closedAt) < _reopenCooldown) {
      return;
    }

    _sheetOpen = true;
    final trips = context.read<TripsProvider>();
    final auth = context.read<TrainlogProvider>();
    final loggedIn = await showAdaptiveContentSheet<bool>(
      context: context,
      useRootNavigator: true,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => ReLoginController(auth),
        child: PlatformView(
          material: (_) => const LogInAgainSheetMaterial(),
          cupertino: (_) => const LogInAgainSheetCupertino(),
        ),
      ),
    );
    _sheetOpen = false;
    _sheetClosedAt = DateTime.now();

    if (loggedIn == true) unawaited(trips.syncInBackground());
  }

  @override
  Widget build(BuildContext context) {
    final expired = context.select<TrainlogProvider, bool>((a) => a.sessionExpired);

    return Column(
      children: [
        if (expired)
          PlatformView(
            material: (_) => SessionExpiredBannerMaterial(
              onLogIn: () => _openSheet(fromBanner: true),
            ),
            cupertino: (_) => SessionExpiredBannerCupertino(
              onLogIn: () => _openSheet(fromBanner: true),
            ),
          ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            // The banner already takes the status bar area.
            removeTop: expired,
            child: KeyedSubtree(key: _childKey, child: widget.child),
          ),
        ),
      ],
    );
  }
}

/// Shown instead of a server page (WebView) while the session is expired.
class SessionExpiredPlaceholder extends StatelessWidget {
  const SessionExpiredPlaceholder({super.key});

  @override
  Widget build(BuildContext context) => PlatformView(
    material: (_) => const SessionExpiredPlaceholderMaterial(),
    cupertino: (_) => const SessionExpiredPlaceholderCupertino(),
  );
}
