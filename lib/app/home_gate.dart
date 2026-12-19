import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/data/models/changelog.dart';
import 'package:trainlog_app/features/onboarding/onboarding_screen.dart';
import 'package:trainlog_app/features/user/login_page.dart';
import 'package:trainlog_app/features/user/session_expiry_host.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/api/session_expiry.dart';
import 'package:trainlog_app/core/services/changelog_service.dart';
import 'package:trainlog_app/core/services/flag_cache.dart';
import 'package:trainlog_app/utils/debug_log.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/changelog_dialog.dart';
import 'package:trainlog_app/widgets/loading_overlay.dart';
import 'package:trainlog_app/widgets/trips_loader.dart';

class HomeGate extends StatefulWidget {
  final WidgetBuilder signedInBuilder;

  const HomeGate({
    super.key,
    required this.signedInBuilder,
  });

  @override
  State<HomeGate> createState() => _HomeGateState();
}

class _HomeGateState extends State<HomeGate> {
  /// Latched once the app has been revealed after startup (trips *and* the
  /// first polyline load both done). Keeps the startup overlay a single,
  /// continuous cue from the session check through the map's initial path
  /// load, instead of flashing one loader then another once the map appears.
  /// Later reloads (pull-to-refresh etc.) never re-trigger it.
  bool _startupRevealed = false;

  @override
  void initState() {
    super.initState();
    debugLog('HomeGate: initState — scheduling changelog check', level: LogLevel.info);
    // Deferred to after the first frame so a Navigator and the localizations
    // are available when the changelog dialogue needs to be shown.
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkChangelog());
  }

  /// Runs once per launch: shows the changelog modal when
  /// [ChangelogService.takeUnseenEntries] finds entries the user has not
  /// seen, for the platform the app runs on.
  Future<void> _checkChangelog() async {
    final settings = context.read<SettingsProvider>();
    await settings.ready;
    if (!mounted) return;

    final doc = await ChangelogService.load(settings.locale.languageCode);
    final entriesToShow = await ChangelogService.takeUnseenEntries(
      doc: doc,
      settings: settings,
      os: AppPlatform.isApple ? ChangelogOs.ios : ChangelogOs.android,
    );
    debugLog('HomeGate: changelog has ${entriesToShow.length} unseen entrie(s)', level: LogLevel.info);
    if (entriesToShow.isEmpty || !mounted) return;

    await ChangelogDialog.show(
      context,
      entries: entriesToShow,
      isFallback: doc.isFallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<SettingsProvider, TrainlogProvider>(
      builder: (_, settings, auth, __) {
        if (!settings.onboardingCompleted) {
          return const OnboardingScreen();
        }

        final signedIn = auth.isAuthenticated;
        debugLog('HomeGate: build (signedIn=$signedIn, restoring=${auth.isRestoringSession})', level: LogLevel.info);

        // Warm the flag cache in the background once signed in, so opening the
        // Ranking → Railway Coverage page doesn't wait on flag downloads. The
        // call is idempotent (only the first one does any work).
        if (signedIn) {
          context.read<FlagCache>().warmUp(() async {
            final res =
                await runInBackground(auth.fetchRankingForRailPercentage);
            return <String>{
              for (final e in res.countries) e.countryCode,
              for (final e in res.subdivisions) e.code,
            }.toList();
          });
        }

        // The signed-in app is mounted once we're signed in (so it loads under
        // the overlay), and a single full-screen loading covers both the saved-
        // session check and the initial trips load. Because that one loading
        // stays up until the initial data is ready, it no longer flashes off
        // between the two steps. Later trips refreshes are covered by
        // TripsLoader's own overlay instead.
        final app = signedIn
            ? SessionExpiryHost(
                child: TripsLoader(builder: widget.signedInBuilder),
              )
            : const SizedBox.shrink();

        return Consumer2<TripsProvider, PolylineProvider>(
          builder: (context, trips, poly, _) {
            final initialReady = signedIn &&
                !auth.isRestoringSession &&
                trips.repository != null &&
                !poly.isLoading;
            if (initialReady && !_startupRevealed) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted || _startupRevealed) return;
                setState(() => _startupRevealed = true);
              });
            }

            // One continuous loading cue covering the session check, the trips
            // load AND the map's first polyline load. Once revealed, later
            // reloads show only the lighter overlays (TripsLoader / the map
            // pill) instead of this scrim.
            final startupLoading = !_startupRevealed &&
                (auth.isRestoringSession ||
                    (signedIn &&
                        (trips.repository == null || poly.isLoading)));

            if (!signedIn && !auth.isRestoringSession) {
              return const LoginPage();
            }

            return Stack(
              children: [
                Positioned.fill(child: app),
                if (startupLoading) const LoadingOverlay(),
              ],
            );
          },
        );
      },
    );
  }
}
