import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show GlassDivider;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/app/app_globals.dart';
import 'package:trainlog_app/core/data/models/time_moment.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/models/trips_filter.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/trips/cupertino/trips_list_cupertino.dart';
import 'package:trainlog_app/features/trips/cupertino/trips_page_cupertino_view.dart';
import 'package:trainlog_app/features/trips/trips_list_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_glass_toast.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';

Trips _trip(int i, DateTime start) => Trips(
  uid: '$i',
  username: 'simtester',
  originStation: 'Origin $i',
  destinationStation: 'Destination $i',
  startDatetime: start,
  endDatetime: start.add(const Duration(hours: 2)),
  estimatedTripDuration: 7200,
  tripLength: 427000,
  operatorName: '',
  countries: '{"FR": 427000}',
  lineName: 'TGV',
  created: DateTime(2026, 10, 1),
  lastModified: DateTime(2026, 10, 1),
  type: VehicleType.train,
  path: '',
  visibility: TripVisibility.private,
);

/// Past trips, newest first: 3 in November 2026, 2 in October 2026.
final _trips = [
  _trip(1, DateTime(2026, 11, 20, 8)),
  _trip(2, DateTime(2026, 11, 10, 8)),
  _trip(3, DateTime(2026, 11, 2, 8)),
  _trip(4, DateTime(2026, 10, 25, 8)),
  _trip(5, DateTime(2026, 10, 3, 8)),
];

class _FakeRepo implements TripsRepository {
  final pages = <(int?, int?)>[];

  /// The count, then the pages, throw while set.
  bool failCount = false;
  bool failPages = false;

  @override
  Future<int> countFilteredTrips({
    required bool showFutureTrips,
    TripsFilterResult? filter,
  }) async {
    if (failCount) throw StateError('database is closed');
    return _trips.length;
  }

  @override
  Future<List<Trips>> getTripsFiltered({
    required bool showFutureTrips,
    int? limit,
    int? offset,
    String? orderBy,
    TripsFilterResult? filter,
  }) async {
    if (failPages) throw StateError('database is closed');
    pages.add((offset, limit));
    return _trips.skip(offset ?? 0).take(limit ?? _trips.length).toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A signed-in server that notes the trips it is asked to delete.
class _DeletingTrainlog extends TrainlogProvider {
  _DeletingTrainlog({super.client});

  final deleted = <int>[];
  bool accepts = true;

  @override
  Future<bool> deleteTrip(int tripId) async {
    deleted.add(tripId);
    return accepts;
  }
}

void main() {
  group('TripsListController', () {
    test('hidden trips are left out, and an all-hidden list is empty', () async {
      final hidden = <String>{};
      final list = TripsListController(
        repo: _FakeRepo(),
        filter: null,
        timeMoment: TimeMoment.past,
        isHidden: hidden.contains,
      );
      await list.load();
      expect(list.months.map((m) => m.trips.length), [3, 2]);

      // A whole month hidden: its group goes with it.
      hidden.addAll(['4', '5']);
      expect(list.months.map((m) => m.month), [11]);
      expect(list.isEmpty, isFalse);

      hidden.addAll(['1', '2', '3']);
      expect(list.months, isEmpty);
      expect(list.isEmpty, isTrue);

      hidden.remove('2');
      expect(list.months.single.trips.single.uid, '2');
      list.dispose();
    });

    test('loads page by page and groups by month', () async {
      final repo = _FakeRepo();
      final list = TripsListController(
        repo: repo,
        filter: null,
        timeMoment: TimeMoment.past,
        pageSize: 2,
      );
      await list.load();
      expect(list.total, 5);
      expect(list.hasMore, isTrue);
      expect(list.months.map((m) => m.trips.length), [2]);

      await list.loadMore();
      await list.loadMore();
      expect(list.hasMore, isFalse);
      final months = list.months;
      expect(months.map((m) => m.month), [11, 10]);
      expect(months.map((m) => m.trips.length), [3, 2]);
      expect(repo.pages, [(0, 2), (2, 2), (4, 2)]);
      list.dispose();
    });

    test('a refresh keeps as many trips as were shown', () async {
      final repo = _FakeRepo();
      final list = TripsListController(
        repo: repo,
        filter: null,
        timeMoment: TimeMoment.past,
        pageSize: 2,
      );
      await list.load();
      await list.loadMore();
      await list.load(showLoader: false);
      expect(repo.pages.last, (0, 4));
      expect(list.months.expand((m) => m.trips).length, 4);
      list.dispose();
    });

    test('a failed first load ends as an error, and can be retried', () async {
      final repo = _FakeRepo()..failCount = true;
      final list = TripsListController(
        repo: repo,
        filter: null,
        timeMoment: TimeMoment.past,
        pageSize: 2,
      );
      await list.load();
      expect(list.isLoading, isFalse);
      expect(list.loadFailed, isTrue);
      expect(list.isEmpty, isFalse);

      // The count answers, the page does not.
      repo
        ..failCount = false
        ..failPages = true;
      await list.load();
      expect(list.isLoading, isFalse);
      expect(list.loadFailed, isTrue);
      expect(list.total, 0);

      repo.failPages = false;
      final retry = list.load();
      expect(list.isLoading, isTrue);
      expect(list.loadFailed, isFalse);
      await retry;
      expect(list.loadFailed, isFalse);
      expect(list.total, 5);
      expect(list.months.single.trips, hasLength(2));
      list.dispose();
    });

    test('a failed next page stops the paging until retried', () async {
      final repo = _FakeRepo();
      final list = TripsListController(
        repo: repo,
        filter: null,
        timeMoment: TimeMoment.past,
        pageSize: 2,
      );
      await list.load();

      repo.failPages = true;
      await list.loadMore();
      expect(list.isLoadingMore, isFalse);
      expect(list.loadMoreFailed, isTrue);
      expect(list.loadFailed, isFalse);
      expect(list.months.expand((m) => m.trips), hasLength(2));

      // The view asks again as it scrolls: nothing is read.
      repo.failPages = false;
      await list.loadMore();
      expect(repo.pages, [(0, 2)]);

      await list.retryLoadMore();
      expect(list.loadMoreFailed, isFalse);
      expect(repo.pages, [(0, 2), (2, 2)]);
      list.dispose();
    });

    test('a failed refresh keeps the trips on screen', () async {
      final repo = _FakeRepo();
      final list = TripsListController(
        repo: repo,
        filter: null,
        timeMoment: TimeMoment.past,
        pageSize: 2,
      );
      await list.load();

      repo.failCount = true;
      await list.load(showLoader: false);
      expect(list.isLoading, isFalse);
      expect(list.loadFailed, isFalse);
      expect(list.total, 5);
      expect(list.months.expand((m) => m.trips), hasLength(2));
      list.dispose();
    });
  });

  group('TripsListCupertino', () {
    tearDown(() {
      AppGlassToast.hide();
      AppPlatform.debugDesignOverride = null;
    });

    late _DeletingTrainlog trainlog;

    Future<void> pump(WidgetTester t, {_FakeRepo? repo}) async {
      AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
      late SettingsProvider settings;
      await t.runAsync(() async {
        SharedPreferences.setMockInitialValues({});
        settings = SettingsProvider();
        await settings.ready;
        final client = TrainlogHttpClient()
          ..dio.httpClientAdapter = FakeAdapter(
            fakeServer(signedIn: () => true),
          );
        trainlog = _DeletingTrainlog(client: client);
      });
      await t.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider<TrainlogProvider>.value(value: trainlog),
            ChangeNotifierProvider(create: (_) => TripsProvider()),
            ChangeNotifierProvider(create: (_) => PolylineProvider()),
          ],
          child: MaterialApp(
            navigatorKey: rootNavigatorKey,
            scaffoldMessengerKey: rootScaffoldMessengerKey,
            theme: AppTheme.light,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TripsListCupertino(
                repo: repo ?? _FakeRepo(),
                filter: null,
                timeMoment: TimeMoment.past,
                revision: 0,
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('one titled group per month, a row per trip', (t) async {
      await pump(t);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('October 2026'), findsOneWidget);
      expect(find.text('Origin 1 → Destination 1'), findsOneWidget);
      expect(find.text('Origin 5 → Destination 5'), findsOneWidget);
      expect(find.byType(AppGroupedSection), findsNWidgets(2));
      expect(find.byType(AppListTile), findsNWidgets(5));
    });

    testWidgets('a failed load says so, "Try again" loads', (t) async {
      final repo = _FakeRepo()..failCount = true;
      await pump(t, repo: repo);
      expect(find.text("Couldn't load the trips."), findsOneWidget);
      expect(find.text('No trips yet'), findsNothing);
      expect(find.byType(AppListTile), findsNothing);

      repo.failCount = false;
      await t.tap(find.text('Try again'));
      await t.pumpAndSettle();
      expect(find.text("Couldn't load the trips."), findsNothing);
      expect(find.byType(AppListTile), findsNWidgets(5));
    });

    testWidgets('swiping a row left shows Delete and Edit', (t) async {
      await pump(t);
      expect(find.text('Delete'), findsNothing);

      await t.drag(
        find.text('Origin 1 → Destination 1'),
        const Offset(-200, 0),
      );
      await t.pumpAndSettle();
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      // The hairline under the open row hides; the others stay.
      List<double> alphas() => t
          .widgetList<GlassDivider>(find.byType(GlassDivider))
          .map((d) => d.color!.a)
          .toList();
      expect(alphas().first, 0);
      expect(alphas().skip(1).every((a) => a > 0), isTrue);

      // Tapping the open row closes it.
      await t.tap(find.text('Origin 1 → Destination 1'));
      await t.pumpAndSettle();
      expect(find.text('Delete'), findsNothing);
      expect(alphas().every((a) => a > 0), isTrue);
    });
  });

  group('TripCountSubtitleCupertino', () {
    Future<void> pump(WidgetTester t, TimeMoment? scope) => t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TripCountSubtitleCupertino(
            count: 1234,
            scope: scope,
            filtered: scope == null,
          ),
        ),
      ),
    );

    testWidgets('past or upcoming trips, as the page shows', (t) async {
      await pump(t, TimeMoment.past);
      expect(find.text('1,234 past trips'), findsOneWidget);
      await pump(t, TimeMoment.future);
      expect(find.text('1,234 upcoming trips'), findsOneWidget);
    });

    testWidgets('just "trips" when the filter has its own period', (t) async {
      await pump(t, null);
      expect(find.text('1,234 trips · filtered'), findsOneWidget);
    });
  });

  group('TripsListCupertino full swipe', () {
    tearDown(() {
      AppGlassToast.hide();
      AppPlatform.debugDesignOverride = null;
    });

    late _DeletingTrainlog trainlog;
    const row1 = 'Origin 1 → Destination 1';

    Future<void> pump(WidgetTester t) async {
      AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
      late SettingsProvider settings;
      await t.runAsync(() async {
        SharedPreferences.setMockInitialValues({});
        settings = SettingsProvider();
        await settings.ready;
        final client = TrainlogHttpClient()
          ..dio.httpClientAdapter = FakeAdapter(
            fakeServer(signedIn: () => true),
          );
        trainlog = _DeletingTrainlog(client: client);
      });
      await t.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider<TrainlogProvider>.value(value: trainlog),
            ChangeNotifierProvider(create: (_) => TripsProvider()),
            ChangeNotifierProvider(create: (_) => PolylineProvider()),
          ],
          child: MaterialApp(
            navigatorKey: rootNavigatorKey,
            scaffoldMessengerKey: rootScaffoldMessengerKey,
            theme: AppTheme.light,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TripsListCupertino(
                repo: _FakeRepo(),
                filter: null,
                timeMoment: TimeMoment.past,
                revision: 0,
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    /// Swipes the first trip's row away; the "Undo" toast is then up.
    Future<void> fullSwipe(WidgetTester t, [String row = row1]) async {
      final width = t.getSize(find.byType(AppListTile).first).width;
      await t.drag(find.text(row), Offset(-width * 0.9, 0));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
    }

    testWidgets('the row goes at once, without asking, and Undo is offered', (
      t,
    ) async {
      await pump(t);
      await fullSwipe(t);

      expect(find.text(row1), findsNothing);
      expect(find.byType(AppListTile), findsNWidgets(4));
      expect(find.text('Trip deleted'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      // No confirmation, and the server is not asked yet.
      expect(find.text('Delete this trip?'), findsNothing);
      expect(trainlog.deleted, isEmpty);

      await t.pump(const Duration(seconds: 6));
    });

    testWidgets('Undo brings the row back and nothing is deleted', (t) async {
      await pump(t);
      await fullSwipe(t);

      await t.tap(find.text('Undo'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text(row1), findsOneWidget);
      expect(find.text('Trip deleted'), findsNothing);
      // Back in its place, first of its month.
      expect(
        t.getTopLeft(find.text(row1)).dy,
        lessThan(t.getTopLeft(find.text('Origin 2 → Destination 2')).dy),
      );

      await t.pump(const Duration(seconds: 10));
      expect(trainlog.deleted, isEmpty);
    });

    testWidgets('once the toast is gone the trip is deleted on the server', (
      t,
    ) async {
      await pump(t);
      await fullSwipe(t);

      await t.pump(const Duration(seconds: 3));
      expect(trainlog.deleted, isEmpty);
      await t.pump(const Duration(seconds: 2));
      await t.pump(const Duration(seconds: 1));
      expect(trainlog.deleted, [1]);
      expect(find.text('Undo'), findsNothing);
      expect(find.text(row1), findsNothing);
      expect(find.text('Failed to delete trip'), findsNothing);
    });

    testWidgets('a refusal brings the row back, with the reason', (t) async {
      await pump(t);
      trainlog.accepts = false;
      await fullSwipe(t);

      await t.pump(const Duration(seconds: 5));
      await t.pump(const Duration(milliseconds: 600));
      expect(trainlog.deleted, [1]);
      expect(find.text(row1), findsOneWidget);
      expect(find.text('Failed to delete trip'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('leaving the app deletes at once', (t) async {
      await pump(t);
      await fullSwipe(t);
      expect(trainlog.deleted, isEmpty);

      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      addTearDown(
        () => t.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await t.pump();
      expect(trainlog.deleted, [1]);
      await t.pump(const Duration(seconds: 6));
      expect(trainlog.deleted, [1]);
    });

    testWidgets('closing the page deletes at once', (t) async {
      await pump(t);
      await fullSwipe(t);
      expect(trainlog.deleted, isEmpty);

      await t.pumpWidget(const SizedBox());
      expect(trainlog.deleted, [1]);
      await t.pump(const Duration(seconds: 6));
      expect(trainlog.deleted, [1]);
    });

    testWidgets('a second full swipe sends the first deletion', (t) async {
      await pump(t);
      await fullSwipe(t);
      await fullSwipe(t, 'Origin 2 → Destination 2');
      expect(trainlog.deleted, [1]);
      expect(find.text('Undo'), findsOneWidget);

      // Undo is for the last one.
      await t.tap(find.text('Undo'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text('Origin 2 → Destination 2'), findsOneWidget);
      expect(find.text(row1), findsNothing);
      await t.pump(const Duration(seconds: 10));
      expect(trainlog.deleted, [1]);
    });

    testWidgets('Delete on a short swipe still asks first', (t) async {
      await pump(t);
      await t.drag(find.text(row1), const Offset(-200, 0));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(find.text('Delete this trip?'), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
      expect(find.text(row1), findsOneWidget);
      expect(trainlog.deleted, isEmpty);
    });
  });

  group('AppListTile swipe', () {
    Future<List<String>> pumpRow(WidgetTester t) async {
      final calls = <String>[];
      await t.pumpWidget(
        CupertinoApp(
          home: SwipeActionsScope(
            child: Center(
              child: SizedBox(
                width: 400,
                child: AppListTile(
                  title: const Text('Row'),
                  swipeActions: [
                    SwipeAction(
                      icon: CupertinoIcons.delete,
                      label: 'Delete',
                      isDestructive: true,
                      onPressed: () => calls.add('tap'),
                      onFullSwipe: () => calls.add('full'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      return calls;
    }

    testWidgets('a tap on the button runs onPressed', (t) async {
      final calls = await pumpRow(t);
      await t.drag(find.text('Row'), const Offset(-120, 0));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(calls, ['tap']);
    });

    testWidgets('a full swipe runs onFullSwipe', (t) async {
      final calls = await pumpRow(t);
      await t.drag(find.text('Row'), const Offset(-380, 0));
      await t.pumpAndSettle();
      expect(calls, ['full']);
    });
  });
}
