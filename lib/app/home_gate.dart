import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/data/models/changelog.dart';
import 'package:trainlog_app/features/onboarding/onboarding_screen.dart';
import 'package:trainlog_app/features/user/login_page.dart';
import 'package:trainlog_app/features/user/session_expiry_host.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/services/api/session_expiry.dart';
import 'package:trainlog_app/core/services/changelog_service.dart';
import 'package:trainlog_app/core/services/flag_cache.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/changelog_dialog.dart';
import 'package:trainlog_app/widgets/data_loading_screen.dart';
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
  @override
  void initState() {
    super.initState();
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

        // The saved session is checked after the first frame (see main), so
        // show the loading screen rather than flashing the login page.
        if (auth.isRestoringSession) {
          return const DataLoadingScreen();
        }

        if (!auth.isAuthenticated) {
          return const LoginPage();
        }

        // Warm the flag cache in the background once signed in, so opening the
        // Ranking → Railway Coverage page doesn't wait on flag downloads. The
        // call is idempotent (only the first one does any work).
        context.read<FlagCache>().warmUp(() async {
          final res = await runInBackground(auth.fetchRankingForRailPercentage);
          return <String>{
            for (final e in res.countries) e.countryCode,
            for (final e in res.subdivisions) e.code,
          }.toList();
        });

        return SessionExpiryHost(
          child: TripsLoader(
            builder: widget.signedInBuilder,
          ),
        );
      },
    );
  }
}
