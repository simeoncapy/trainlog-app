import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/widgets/loading_overlay.dart';
import 'package:trainlog_app/widgets/trips_loader.dart';

/// A [TripsRepository] the tests never actually query.
class _FakeRepo implements TripsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A [TripsProvider] whose loading state and repository are controlled by the
/// test, mirroring how the real provider publishes them during startup.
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

/// A [PolylineProvider] that records calls to [ensureLoaded] without doing any
/// real work.
class _RecordingPolylines extends PolylineProvider {
  int ensureLoadedCalls = 0;

  @override
  Future<void> ensureLoaded() async {
    ensureLoadedCalls++;
  }
}

void main() {
  late _FakeTrips trips;
  late _RecordingPolylines polylines;

  setUp(() {
    trips = _FakeTrips();
    polylines = _RecordingPolylines();
  });
  tearDown(() {
    trips.dispose();
    polylines.dispose();
  });

  Future<void> pump(
    WidgetTester t, {
    required Widget Function(BuildContext) builder,
  }) {
    return t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TripsProvider>.value(value: trips),
          ChangeNotifierProvider<PolylineProvider>.value(value: polylines),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: TripsLoader(builder: builder)),
        ),
      ),
    );
  }

  testWidgets('shows the overlay and keeps the app mounted while loading', (
    t,
  ) async {
    await pump(t, builder: (_) => const Text('app'));

    // MyApp is always mounted, only the overlay is added on top.
    expect(find.text('app'), findsOneWidget);
    expect(find.byType(LoadingOverlay), findsOneWidget);
  });

  testWidgets('hides the overlay and asks for polylines once trips are ready', (
    t,
  ) async {
    await pump(t, builder: (_) => const Text('app'));
    expect(polylines.ensureLoadedCalls, 0);

    trips
      ..repo = _FakeRepo()
      ..loading = false;
    await t.pump(); // rebuild
    await t.pump(); // run the post-frame ensureLoaded

    expect(find.byType(LoadingOverlay), findsNothing);
    expect(polylines.ensureLoadedCalls, greaterThanOrEqualTo(1));
  });

  testWidgets('does not start the polyline load while trips are loading', (
    t,
  ) async {
    await pump(t, builder: (_) => const Text('app'));
    await t.pump();

    // Repository present but still loading: no ensureLoaded yet.
    trips.repo = _FakeRepo();
    await t.pump();
    await t.pump();

    expect(polylines.ensureLoadedCalls, 0);
    expect(find.byType(LoadingOverlay), findsOneWidget);
  });

  testWidgets('builds the app only once', (t) async {
    var builds = 0;
    await pump(t, builder: (_) {
      builds++;
      return const Text('app');
    });

    trips
      ..repo = _FakeRepo()
      ..loading = false;
    await t.pump();
    await t.pump();
    await t.pump();

    expect(builds, 1);
    expect(find.text('app'), findsOneWidget);
  });
}