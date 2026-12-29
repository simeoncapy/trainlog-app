import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/data/models/dashboard.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/services/api/dashboard_api.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/dashboard/cupertino/dashboard_cupertino_view.dart';
import 'package:trainlog_app/features/dashboard/dashboard_controller.dart';
import 'package:trainlog_app/features/dashboard/dashboard_format.dart';
import 'package:trainlog_app/features/dashboard/material/dashboard_material_view.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/section_pill_bar.dart';

// Shapes as the server writes them (src/api/dashboard.py), nulls included.

final _totalsJson = {
  'total_trips': 412,
  'total_km': 98765,
  'total_duration_sec': 3600 * 1234 + 59,
  'country_count': 23,
};

Map<String, dynamic> _tripJson(int id, {String type = 'train', bool nulls = false}) => {
      'trip_id': id,
      'origin': 'Paris Gare de Lyon',
      'destination': 'Lyon Part-Dieu',
      'start': '2026-12-${10 + id % 15}T08:${(id % 6) * 10}:00',
      'utc_start': nulls ? null : '2026-12-${10 + id % 15}T07:00:00Z',
      'end': nulls ? null : '2026-12-${10 + id % 15}T10:00:00',
      'utc_end': null,
      'operator': nulls ? null : 'SNCF',
      'trip_length': nulls ? null : 465000,
      'type': type,
    };

final _tripsJson = {
  'upcoming': [for (var i = 1; i <= 8; i++) _tripJson(i)],
  'recent': [_tripJson(20, type: 'air'), _tripJson(21, nulls: true)],
  'shown': 5,
};

final _currentJson = {
  'origin_station': 'Paris Est',
  'destination_station': 'Strasbourg',
  'operator': 'SNCF',
  'line_name': 'TGV 2401',
  'type': 'train',
  'start_datetime': '2026-12-29T09:00:00Z',
  'end_datetime': '2026-12-29T11:00:00Z',
  'utc_start_datetime': '2026-12-29T08:00:00Z',
  'utc_end_datetime': '2026-12-29T10:00:00Z',
  'departure_delay': 120,
  'arrival_delay': 600,
  'waypoints': jsonEncode([
    {'lat': 48.8, 'lng': 2.3},
    {
      'lat': 49.1,
      'lng': 6.2,
      'stop': {'name': 'Metz', 'arr': '2026-12-29 09:00:00', 'arr_rt': '2026-12-29 09:08:00'},
    },
    {
      'stop': {'name': 'Nancy', 'dep': '2026-12-29 09:20:00'},
    },
    {'stop': {'cc': 'FR'}},
  ]),
  'live_refresh': true,
};

final _friendsJson = {
  'recent': [
    {'trip_id': 9, 'username': 'lea', 'origin': 'Bern', 'destination': 'Zürich', 'start': '2026-12-28T10:00:00', 'operator': null, 'km': 120, 'type': 'train'},
  ],
  'upcoming': [],
  'current': [
    {'trip_id': 10, 'username': 'tom', 'origin': 'Oslo', 'destination': 'Bergen', 'start': '2026-12-29T08:00:00', 'operator': 'Vy', 'km': 496, 'type': 'train'},
  ],
  'has_friends': true,
};

Map<String, dynamic> _yearJson(int year) => {
      'year': year,
      'total_trips': 120,
      'total_km': 34000,
      'total_duration': 3600 * 300,
      'trips_change': 12,
      'km_change': null,
      'busiest_month': {'month': 7, 'trips': 21},
      'duration_hours': 300,
      'top_operators_alltime': [
        {'name': 'SNCF', 'trips': 200, 'logo': null},
        {'name': 'DB', 'trips': 80, 'logo': '/static/db.png'},
      ],
      'top_operators_ytd': [
        {'name': 'SBB', 'trips': 30, 'logo': null},
      ],
      'top_routes_alltime': [
        {'name': 'Paris → Lyon', 'count': 40},
      ],
      'top_routes_ytd': [],
      'top_countries_alltime': [
        {'code': 'FR', 'km': 50000},
        {'code': 'DE', 'km': 9000},
        {'code': 'CH', 'km': 3000},
        {'code': 'IT', 'km': 1000},
      ],
      'top_countries_ytd': [
        {'code': 'CH', 'km': 3000},
      ],
      'longest_trip_alltime': {'origin': 'Paris', 'destination': 'Moscow', 'km': 2500},
      'longest_trip_ytd': null,
      'fastest_trip_alltime': {'origin': 'Paris', 'destination': 'Lyon', 'speed': 240},
      'fastest_trip_ytd': {'origin': 'Bern', 'destination': 'Zürich', 'speed': 110},
      'streak_alltime': {'days': 9, 'start': '2024-07-01', 'end': '2024-07-09'},
      'streak_ytd': null,
      'percentile': {'km': 87.5, 'trips': 80.1, 'total_users': 4210},
      'money_alltime': {
        'total': 1500.5,
        'by_type': {'train': 1000.5, 'air': 500.0, 'bus': 0},
        'currency': 'EUR',
      },
      'money_ytd': {'total': 0, 'by_type': {}, 'currency': 'EUR'},
      'co2_alltime': {'total': 1, 'by_type': {}},
      'co2_ytd': {'total': 1, 'by_type': {}},
      'mode_alltime': [
        {'type': 'bus', 'trips': 10, 'km': 300.0, 'sec': 3600},
        {'type': 'train', 'trips': 300, 'km': 80000.5, 'sec': 3600 * 900},
      ],
      'mode_ytd': [
        {'type': 'train', 'trips': 100, 'km': 30000.0, 'sec': 3600 * 250},
      ],
    };

final _leaderboardJson = {
  'all': {'km_rank': 128, 'trips_rank': 300, 'total': 4210, 'trips': 412, 'km': 98765},
  'train': {'km_rank': 50, 'trips_rank': 90, 'total': 3000, 'trips': 300, 'km': 80000},
  'air': {'km_rank': 900, 'trips_rank': 1000, 'total': 2000, 'trips': 12, 'km': 15000},
};

final _allTimeLeaderboardJson = {
  'all': {'km_rank': 99, 'trips_rank': 200, 'total': 5000, 'trips': 412, 'km': 98765},
  'bus': {'km_rank': 10, 'trips_rank': 20, 'total': 900, 'trips': 10, 'km': 300},
};

class _FakeApi extends DashboardApi {
  _FakeApi() : super(TrainlogHttpClient());

  final List<String> calls = [];
  bool failTotals = false;
  bool failYear = false;
  bool withCurrent = true;
  bool liveAvailable = true;

  /// The currency asked for in each year request.
  final List<String?> yearCurrencies = [];

  /// A server without the currency parameter: it answers in the account's.
  bool ignoresCurrency = false;

  @override
  Future<DashboardTotals> fetchTotals(String username) async {
    calls.add('totals');
    if (failTotals) throw const DashboardApiException('dashboard_totals');
    return DashboardTotals.fromJson(_totalsJson);
  }

  @override
  Future<DashboardTrips> fetchTrips(String username) async {
    calls.add('trips');
    return DashboardTrips.fromJson(_tripsJson);
  }

  @override
  Future<DashboardCurrentTrip?> fetchCurrentTrip(String username) async {
    calls.add('current');
    return withCurrent ? DashboardCurrentTrip.fromJson(_currentJson) : null;
  }

  @override
  Future<DashboardFriends> fetchFriends(String username) async {
    calls.add('friends');
    return DashboardFriends.fromJson(_friendsJson);
  }

  @override
  Future<List<int>> fetchYears(String username) async {
    calls.add('years');
    return [2025, 2024];
  }

  @override
  Future<DashboardYear> fetchYear(String username, int year, {String? currency}) async {
    calls.add('year:$year');
    yearCurrencies.add(currency);
    if (failYear) throw const DashboardApiException('dashboard_year');
    final used = ignoresCurrency ? 'EUR' : currency ?? 'EUR';
    final json = _yearJson(year);
    for (final key in ['money_alltime', 'money_ytd']) {
      json[key] = {...json[key] as Map<String, dynamic>, 'currency': used};
    }
    return DashboardYear.fromJson(json);
  }

  @override
  Future<DashboardLeaderboard> fetchLeaderboard(String username, {int? year}) async {
    calls.add('leaderboard:$year');
    return DashboardLeaderboard.fromJson(
      year == null ? _allTimeLeaderboardJson : _leaderboardJson,
    );
  }

  @override
  Future<DashboardLiveUpdate> checkLive(String username) async {
    calls.add('live?');
    return DashboardLiveUpdate(available: liveAvailable);
  }

  @override
  Future<DashboardLiveUpdate> refreshLive(String username) async {
    calls.add('live!');
    return DashboardLiveUpdate.fromJson({
      'available': true,
      'saved': true,
      'departure_delay': 0,
      'arrival_delay': 300,
      'waypoints': jsonEncode([
        {'stop': {'name': 'Metz', 'arr_rt': '2026-12-29 09:05:00'}},
      ]),
    });
  }
}

DateTime _now() => DateTime.utc(2026, 12, 29, 9, 0);

DashboardController _controller(
  _FakeApi api, {
  Future<Trips?> Function(int)? find,
  String? currency,
}) =>
    DashboardController(
      api: api,
      username: 'simtester',
      currency: currency,
      clock: _now,
      tick: false,
      findLocalTrip: find,
    );

void main() {
  group('Dashboard models', () {
    test('totals and trips parse, nulls included', () {
      final totals = DashboardTotals.fromJson(_totalsJson);
      expect(totals.trips, 412);
      expect(totals.hours, 1234);
      expect(DashboardTotals.fromJson({'total_trips': null}).km, 0);

      final trips = DashboardTrips.fromJson(_tripsJson);
      expect(trips.upcoming, hasLength(8));
      expect(trips.shown, 5);
      final plane = trips.recent.first;
      expect(plane.type, VehicleType.plane);
      expect(plane.km, 465);
      expect(plane.start, DateTime(2026, 12, 15, 8, 20));
      expect(plane.utcStart!.isUtc, isTrue);
      // Rounded, as the website shows it.
      expect(
        DashboardTrip.fromJson({'trip_length': 873861.0}).km,
        874,
      );
      final bare = trips.recent.last;
      expect(bare.km, isNull);
      expect(bare.operator, isNull);
      expect(bare.utcStart, isNull);
    });

    test('the trip in progress: delays, stops and progress', () {
      final trip = DashboardCurrentTrip.fromJson(_currentJson);
      expect(trip.lineName, 'TGV 2401');
      expect(trip.actualStart, DateTime.utc(2026, 12, 29, 8, 2));
      expect(trip.actualEnd, DateTime.utc(2026, 12, 29, 10, 10));
      expect(trip.stops.map((s) => s.name), ['Metz', 'Nancy']);
      expect(trip.stops.first.live, isTrue);
      expect(trip.stops.first.time, DateTime.utc(2026, 12, 29, 9, 8));
      expect(trip.stops.last.live, isFalse);
      expect(trip.liveRefresh, isTrue);
      expect(trip.progressAt(DateTime.utc(2026, 12, 29, 7)), 0);
      expect(trip.progressAt(DateTime.utc(2026, 12, 29, 12)), 1);
      expect(trip.progressAt(DateTime.utc(2026, 12, 29, 9, 6)), closeTo(0.5, 0.001));
      expect(DashboardCurrentTrip.parseStops('not json'), isEmpty);
      expect(DashboardCurrentTrip.parseStops(null), isEmpty);
    });

    test('friends, leaderboard and year', () {
      final friends = DashboardFriends.fromJson(_friendsJson);
      expect(friends.current.single.username, 'tom');
      expect(friends.recent.single.operator, isNull);
      expect(DashboardFriends.fromJson({'has_friends': false}).hasFriends, isFalse);

      final board = DashboardLeaderboard.fromJson(_leaderboardJson);
      expect(board.all!.kmRank, 128);
      expect(board.byType.keys, [VehicleType.train, VehicleType.plane]);
      expect(DashboardLeaderboard.fromJson({}).isEmpty, isTrue);

      final year = DashboardYear.fromJson(_yearJson(2026));
      expect(year.tripsChange, 12);
      expect(year.kmChange, isNull);
      expect(year.busiestMonth!.month, 7);
      expect(year.percentile!.topKmPercent, 13);
      expect(year.allTime.topCountries, hasLength(3));
      expect(year.allTime.topOperators.last.logo, '/static/db.png');
      expect(year.allTime.modes.first.type, VehicleType.train);
      expect(year.allTime.money!.byType.keys, [VehicleType.train, VehicleType.plane]);
      expect(year.ytd.longest, isNull);
      expect(year.ytd.fastest!.speedKmh, 110);
      expect(year.ytd.money!.isEmpty, isTrue);
      expect(year.ytd.topRoutes, isEmpty);

      final empty = DashboardYear.fromJson({'year': 2020});
      expect(empty.busiestMonth, isNull);
      expect(empty.percentile, isNull);
      expect(empty.allTime.hasRecords, isFalse);
      expect(empty.ytd.money, isNull);
    });
  });

  group('DashboardController', () {
    test('loads every block, the current year by default', () async {
      final api = _FakeApi();
      final c = _controller(api);
      expect(c.totals.isFirstLoad, isTrue);
      await pumpEventQueue();
      expect(c.totals.data!.trips, 412);
      expect(c.trips.isReady, isTrue);
      expect(c.currentTrip.data!.destination, 'Strasbourg');
      expect(c.friends.data!.current, hasLength(1));
      expect(c.selectedYear, 2026);
      expect(c.yearChoices, [2026, 2025, 2024, null]);
      expect(c.year.data!.year, 2026);
      expect(c.scopeStats!.topOperators.single.name, 'SBB');
      expect(c.rankTypes, [null, VehicleType.train, VehicleType.plane]);
      expect(c.rank!.kmRank, 128);
      expect(c.liveAvailable, isTrue);
      expect(api.calls, containsAll(['year:2026', 'leaderboard:2026', 'live?']));
      c.dispose();
    });

    test('all time reads the all-time half and the yearless ranking', () async {
      final api = _FakeApi();
      final c = _controller(api);
      await pumpEventQueue();
      c.selectRankType(VehicleType.plane);
      c.selectYear(null);
      expect(c.isAllTime, isTrue);
      // The current year's summary carries the all-time highlights.
      expect(c.scopeStats!.topOperators.first.name, 'SNCF');
      await pumpEventQueue();
      expect(api.calls.where((e) => e.startsWith('year:')), ['year:2026']);
      expect(c.leaderboard.data!.all!.kmRank, 99);
      // No plane rank for all time: back to all types.
      expect(c.rankType, isNull);
      expect(c.rankTypes, [null, VehicleType.bus]);

      c.selectYear(2024);
      await pumpEventQueue();
      expect(c.year.data!.year, 2024);
      c.selectYear(2026);
      // Each period is loaded once.
      expect(api.calls.where((e) => e == 'year:2026'), hasLength(1));
      c.dispose();
    });

    test('a failed block keeps its error until retried; refresh keeps data', () async {
      final api = _FakeApi()..failTotals = true;
      final c = _controller(api);
      await pumpEventQueue();
      expect(c.totals.hasFailed, isTrue);
      expect(c.trips.isReady, isTrue);
      api.failTotals = false;
      await c.retry(DashboardBlockId.totals);
      expect(c.totals.data!.trips, 412);

      api.failYear = true;
      final refreshing = c.refresh();
      expect(c.year.isLoading, isTrue);
      expect(c.year.data, isNotNull);
      await refreshing;
      expect(c.year.hasFailed, isTrue);
      expect(c.year.data, isNotNull);
      c.dispose();
    });

    test('the money is asked in the chosen currency', () async {
      final api = _FakeApi();
      final c = _controller(api, currency: 'CHF');
      await pumpEventQueue();
      expect(api.yearCurrencies, ['CHF']);
      expect(c.scopeStats!.money!.currency, 'CHF');
      c.dispose();
    });

    test('a new currency loads the summary again, and nothing else', () async {
      final api = _FakeApi();
      final c = _controller(api, currency: 'EUR');
      await pumpEventQueue();
      c.selectYear(2025);
      await pumpEventQueue();
      api.calls.clear();

      c.setCurrency('EUR');
      expect(api.calls, isEmpty);

      c.setCurrency('JPY');
      // The figures stay while the new ones load.
      expect(c.year.isLoading, isTrue);
      expect(c.year.data, isNotNull);
      await pumpEventQueue();
      expect(api.calls, ['year:2025']);
      expect(api.yearCurrencies.last, 'JPY');
      expect(c.scopeStats!.money!.currency, 'JPY');

      // The other years were in the old currency: loaded again when shown.
      c.selectYear(2026);
      await pumpEventQueue();
      expect(api.calls, ['year:2025', 'year:2026']);
      expect(api.yearCurrencies.last, 'JPY');
      c.dispose();
    });

    test('the last currency wins; an older server answers in its own', () async {
      final api = _FakeApi();
      final c = _controller(api, currency: 'EUR');
      await pumpEventQueue();
      c.setCurrency('CHF');
      c.setCurrency('USD');
      await pumpEventQueue();
      expect(c.year.isReady, isTrue);
      expect(c.scopeStats!.money!.currency, 'USD');

      api.ignoresCurrency = true;
      c.setCurrency('GBP');
      await pumpEventQueue();
      expect(api.yearCurrencies.last, 'GBP');
      // Shown in the currency the server says it used.
      expect(c.scopeStats!.money!.currency, 'EUR');
      c.dispose();
    });

    test('folding, stops, sections and the live refresh', () async {
      final api = _FakeApi();
      final c = _controller(api);
      await pumpEventQueue();
      c.toggleRecent();
      expect(c.recentExpanded, isTrue);
      c.toggleStops();
      expect(c.stopsExpanded, isTrue);
      c.activeSection = DashboardSection.money;
      expect(c.activeSection, DashboardSection.money);

      await c.refreshLive();
      expect(c.currentTrip.data!.arrivalDelaySec, 300);
      expect(c.currentTrip.data!.stops.single.time, DateTime.utc(2026, 12, 29, 9, 5));
      expect(c.liveRefreshing, isFalse);
      c.dispose();
    });

    test('no trip in progress, no live check; local trips are looked up', () async {
      final api = _FakeApi()..withCurrent = false;
      final found = <int>[];
      final c = _controller(api, find: (id) async {
        found.add(id);
        return null;
      });
      await pumpEventQueue();
      expect(c.currentTrip.isReady, isTrue);
      expect(c.currentTrip.data, isNull);
      expect(api.calls, isNot(contains('live?')));
      expect(await c.localTrip(3), isNull);
      expect(found, [3]);
      c.dispose();
    });
  });

  testWidgets('money keeps the decimals of its currency', (t) async {
    late DashboardFormat format;
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) {
          format = DashboardFormat.of(context);
          return const SizedBox();
        }),
      ),
    );
    String plain(String s) => s.replaceAll(RegExp(r'[\u00a0\u202f ]'), ' ');
    expect(plain(format.money(829.84, 'JPY')), '830 ¥');
    expect(plain(format.money(829.84, 'EUR')), '829,84 €');
    expect(plain(format.money(1500.5, 'EUR')), '1 501 €');
    expect(plain(format.money(158012, 'JPY')), '158 012 ¥');
  });

  group('Dashboard views', () {
    late SettingsProvider settings;

    tearDown(() => AppPlatform.debugDesignOverride = null);

    Future<DashboardController> pump(WidgetTester t, DesignLanguage design) async {
      AppPlatform.debugDesignOverride = design;
      await t.runAsync(() async {
        SharedPreferences.setMockInitialValues({});
        settings = SettingsProvider();
        await settings.ready;
      });
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final controller = _controller(_FakeApi());
      addTearDown(controller.dispose);
      await t.pumpWidget(
        ChangeNotifierProvider<SettingsProvider>.value(
          value: settings,
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ChangeNotifierProvider.value(
              value: controller,
              child: Scaffold(
                body: PlatformView(
                  material: (_) => const DashboardMaterialView(),
                  cupertino: (_) => const DashboardCupertinoView(),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      return controller;
    }

    Future<void> tapVisible(WidgetTester t, Finder finder) async {
      await t.ensureVisible(finder);
      await t.pumpAndSettle();
      await t.tap(finder);
      await t.pumpAndSettle();
    }

    Color trainColour() => MapColorPaletteHelper.getPalette(
          settings.mapColorPalette,
        )[VehicleType.train]!;

    Finder badges(Color colour) => find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).shape == BoxShape.circle &&
              (w.decoration! as BoxDecoration).color == colour,
        );

    Finder pill(String label) => find.descendant(
          of: find.byType(SectionPillBar<DashboardSection>),
          matching: find.text(label),
        );

    for (final design in DesignLanguage.values) {
      testWidgets('${design.name}: shows the blocks and folds the lists', (t) async {
        final c = await pump(t, design);
        expect(find.text('Paris Est → Strasbourg'), findsOneWidget);
        expect(find.text('See the 2 stops'), findsOneWidget);
        expect(find.text('Live delays'), findsOneWidget);
        expect(find.text('See 3 more'), findsOneWidget);
        expect(find.text('1 on the way'), findsOneWidget);
        expect(find.text('This Year'), findsOneWidget);

        await tapVisible(t, find.text('See 3 more'));
        expect(c.upcomingExpanded, isTrue);
        expect(find.text('See less'), findsOneWidget);

        await tapVisible(t, find.text('See the 2 stops'));
        expect(find.text('Nancy'), findsOneWidget);
      });

      testWidgets('${design.name}: a pill scrolls to its section', (t) async {
        final c = await pump(t, design);
        await t.dragUntilVisible(
          pill('Money'),
          find.byType(SectionPillBar<DashboardSection>),
          const Offset(-120, 0),
        );
        await t.pumpAndSettle();
        await t.tap(pill('Money'));
        await t.pumpAndSettle();
        expect(c.activeSection, DashboardSection.money);
        // This year has no price: the money section says so, on screen.
        final empty = find.text('No price recorded for this period.');
        expect(empty, findsOneWidget);
        final y = t.getTopLeft(empty).dy;
        expect(y, inInclusiveRange(0, 844));
      });

      testWidgets('${design.name}: the modes take the colours of the palette chosen in the settings',
          (t) async {
        await pump(t, design);
        final before = trainColour();
        expect(badges(before), findsWidgets);
        await t.runAsync(
          () async => settings.setMapColorPalette(MapColorPalette.colorBlind),
        );
        await t.pumpAndSettle();
        final after = trainColour();
        expect(after, isNot(before));
        expect(badges(after), findsWidgets);
        expect(badges(before), findsNothing);
      });

      testWidgets('${design.name}: the money bar has its height', (t) async {
        final c = await pump(t, design);
        c.selectYear(null);
        await t.pumpAndSettle();
        final bar = find.byWidgetPredicate(
          (w) =>
              w is ColoredBox &&
              w.child == null &&
              w.color == trainColour(),
        );
        await t.ensureVisible(bar.first);
        await t.pumpAndSettle();
        expect(t.getSize(bar.first).height, 12);
      });
    }

    testWidgets('material: the year pills switch the summary to all time', (t) async {
      final c = await pump(t, DesignLanguage.material);
      await tapVisible(t, find.text('All time'));
      expect(c.isAllTime, isTrue);
      expect(find.text('Total'), findsOneWidget);
    });
  });
}
