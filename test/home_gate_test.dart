import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/app/home_gate.dart';
import 'package:trainlog_app/core/data/models/ranking_model.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/flag_cache.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/widgets/loading_overlay.dart';

/// A [TripsRepository] the tests never actually query.
class _FakeRepo implements TripsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// An auth provider whose session state is controlled by the test.
class _FakeAuth extends TrainlogProvider {
  bool _authenticated = false;
  bool _restoring = false;

  @override
  bool get isAuthenticated => _authenticated;

  set authenticated(bool value) {
    _authenticated = value;
    notifyListeners();
  }

  @override
  bool get isRestoringSession => _restoring;

  set restoringSession(bool value) {
    _restoring = value;
    notifyListeners();
  }

  // Avoid any real network call during the startup flag warm-up.
  @override
  Future<RailPercentageResult> fetchRankingForRailPercentage() async =>
      const RailPercentageResult(countries: [], subdivisions: []);
}

/// A [TripsProvider] whose loading state and repository are controlled by the
/// test.
class _FakeTrips extends TripsProvider {
  bool _loading = true;
  TripsRepository? _repo;

  @override
  bool get isLoading => _loading;

  set loading(bool value) {
    _loading = value;
    notifyListeners();
  }

  @override
  TripsRepository? get repository => _repo;

  set repo(TripsRepository? value) {
    _repo = value;
    notifyListeners();
  }
}

/// A [PolylineProvider] whose loading state is controlled by the test.
class _FakePolylines extends PolylineProvider {
  bool _loading = true;

  @override
  bool get isLoading => _loading;

  set loading(bool value) {
    _loading = value;
    notifyListeners();
  }

  @override
  Future<void> ensureLoaded() async {}
}

void main() {
  late SettingsProvider settings;
  late _FakeAuth auth;
  late _FakeTrips trips;
  late _FakePolylines polylines;
  late FlagCache flagCache;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      // Mark the changelog as seen so the startup check shows no dialog.
      'last_seen_changelog_version': '999.999.999',
    });
    settings = SettingsProvider();
    auth = _FakeAuth();
    trips = _FakeTrips();
    polylines = _FakePolylines();
    flagCache = FlagCache((_) async => null);
  });

  tearDown(() {
    settings.dispose();
    auth.dispose();
    trips.dispose();
    polylines.dispose();
  });

  Future<void> pump(WidgetTester t) async {
    await t.runAsync(() => settings.ready);
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsProvider>.value(value: settings),
          ChangeNotifierProvider<TrainlogProvider>.value(value: auth),
          Provider<FlagCache>.value(value: flagCache),
          ChangeNotifierProvider<TripsProvider>.value(value: trips),
          ChangeNotifierProvider<PolylineProvider>.value(value: polylines),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeGate(
            signedInBuilder: (_) => const Text('signed-in-app'),
          ),
        ),
      ),
    );
  }

  void signInReady() {
    auth.authenticated = true;
    auth.restoringSession = false;
    trips
      ..repo = _FakeRepo()
      ..loading = false;
  }

  testWidgets('shows the startup overlay until trips and polylines are ready', (
    t,
  ) async {
    await pump(t);
    signInReady();

    // Polylines still loading: the single continuous cue stays up.
    polylines.loading = true;
    await t.pump();
    expect(find.byType(LoadingOverlay), findsOneWidget);
    expect(find.text('signed-in-app'), findsOneWidget);

    // Polylines ready: the overlay is gone.
    polylines.loading = false;
    await t.pump(); // rebuild triggers the reveal
    await t.pump(); // the reveal setState applies
    expect(find.byType(LoadingOverlay), findsNothing);
  });

  testWidgets('keeps the overlay up while the session is being restored', (
    t,
  ) async {
    await pump(t);
    signInReady();
    auth.restoringSession = true;
    trips
      ..repo = _FakeRepo()
      ..loading = false;
    polylines.loading = false;
    await t.pump();

    // Even with trips and polylines ready, the session check keeps the cue.
    expect(find.byType(LoadingOverlay), findsOneWidget);

    auth.restoringSession = false;
    await t.pump();
    await t.pump();
    expect(find.byType(LoadingOverlay), findsNothing);
  });

  testWidgets('latches: a later reload never re-shows the startup overlay', (
    t,
  ) async {
    await pump(t);
    signInReady();
    polylines.loading = false;
    await t.pump();
    await t.pump();
    expect(find.byType(LoadingOverlay), findsNothing);

    // A later polyline reload (pull-to-refresh, background sync, ...) must not
    // flash the full startup scrim back up.
    polylines.loading = true;
    await t.pump();
    expect(find.byType(LoadingOverlay), findsNothing);

    polylines.loading = false;
    await t.pump();
    expect(find.byType(LoadingOverlay), findsNothing);
  });
}