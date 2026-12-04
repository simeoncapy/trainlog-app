// The Material (Android) trips list: cards and table. Written before the
// views were wired to their controllers, to prove Android does not change.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
import 'package:trainlog_app/features/trips/detail_sheet/material/trip_details_sheet_material.dart';
import 'package:trainlog_app/features/trips/material/trip_card_view.dart';
import 'package:trainlog_app/features/trips/widgets/trip_table_view.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/divider_with_widget.dart';

import 'fake_trainlog_server.dart';

Trips _trip(int i, DateTime start, {String prefix = ''}) => Trips(
  uid: '$i',
  username: 'simtester',
  originStation: '${prefix}Origin $i',
  destinationStation: 'Destination $i',
  startDatetime: start,
  endDatetime: start.add(const Duration(hours: 2)),
  estimatedTripDuration: 7200,
  tripLength: 427000,
  operatorName: '',
  countries: '{"FR": 427000}',
  lineName: 'Line $i',
  created: DateTime(2026, 10, 1),
  lastModified: DateTime(2026, 10, 1),
  type: VehicleType.train,
  path: '',
  visibility: TripVisibility.private,
);

/// Past trips, newest first: 3 in November 2026, 2 in October 2026.
List<Trips> _fiveTrips({String prefix = ''}) => [
  _trip(1, DateTime(2026, 11, 20, 8), prefix: prefix),
  _trip(2, DateTime(2026, 11, 10, 8), prefix: prefix),
  _trip(3, DateTime(2026, 11, 2, 8), prefix: prefix),
  _trip(4, DateTime(2026, 10, 25, 8), prefix: prefix),
  _trip(5, DateTime(2026, 10, 3, 8), prefix: prefix),
];

/// [n] past trips, one a day, newest first.
List<Trips> _manyTrips(int n) => [
  for (var i = 1; i <= n; i++)
    _trip(i, DateTime(2026, 11, 28, 8).subtract(Duration(days: i))),
];

class _FakeRepo implements TripsRepository {
  _FakeRepo(this.trips);

  List<Trips> trips;

  /// (offset, limit, orderBy) of each page asked for.
  final pages = <(int?, int?, String?)>[];

  /// While set, pages from the second one on wait for it.
  Completer<void>? gate;

  @override
  Future<int> countFilteredTrips({
    required bool showFutureTrips,
    TripsFilterResult? filter,
  }) async => trips.length;

  @override
  Future<List<Trips>> getTripsFiltered({
    required bool showFutureTrips,
    int? limit,
    int? offset,
    String? orderBy,
    TripsFilterResult? filter,
  }) async {
    pages.add((offset, limit, orderBy));
    if ((offset ?? 0) > 0) await gate?.future;
    return trips.skip(offset ?? 0).take(limit ?? trips.length).toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => AppPlatform.debugDesignOverride = DesignLanguage.material);
  tearDown(() => AppPlatform.debugDesignOverride = null);

  late SettingsProvider settings;
  late TrainlogProvider trainlog;

  Future<void> pump(
    WidgetTester t,
    Widget Function() body, {
    // Tall enough for the five cards.
    Size size = const Size(800, 2000),
  }) async {
    await t.binding.setSurfaceSize(size);
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      settings = SettingsProvider();
      await settings.ready;
      final client = TrainlogHttpClient()
        ..dio.httpClientAdapter = FakeAdapter(fakeServer(signedIn: () => true));
      trainlog = TrainlogProvider(client: client);
    });
    await t.pumpWidget(_app(settings, trainlog, body()));
  }

  /// The list's children, by widget type: the list builds every row, on
  /// screen or not.
  List<String> rows(WidgetTester t) {
    final list = t.widget<ListView>(find.byType(ListView));
    final children =
        (list.childrenDelegate as SliverChildListDelegate).children;
    return [for (final c in children) c.runtimeType.toString()];
  }

  int count(WidgetTester t, String type) =>
      rows(t).where((r) => r == type).length;

  group('TripCardView (Material)', () {
    Widget view(_FakeRepo repo, {int revision = 0, TimeMoment? moment}) =>
        TripCardView(
          repo: repo,
          trainlog: trainlog,
          filter: null,
          timeMoment: moment ?? TimeMoment.past,
          revision: revision,
        );

    testWidgets('a spinner, then the year, the month divider and the cards', (
      t,
    ) async {
      final repo = _FakeRepo(_fiveTrips());
      await pump(t, () => view(repo));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(ListView), findsNothing);

      await t.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      // First divider: the year. Then "↓ October / November ↑".
      expect(find.byType(DividerWithWidget), findsNWidgets(2));
      expect(find.text('2026'), findsOneWidget);
      expect(find.text('October'), findsOneWidget);
      expect(find.text('  /  '), findsOneWidget);
      expect(find.text('November'), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsOneWidget);
      // The cards.
      for (var i = 1; i <= 5; i++) {
        expect(find.text('Origin $i'), findsOneWidget);
        expect(find.text('Destination $i'), findsOneWidget);
        expect(find.text('Line $i'), findsOneWidget);
      }
      expect(find.text('427 km'), findsNWidgets(5));
      expect(find.byIcon(Icons.schedule_outlined), findsNWidgets(5));
      expect(find.byIcon(Icons.chevron_right), findsNWidgets(5));
      // 2 dividers and 5 cards, nothing else.
      expect(rows(t), [
        'Padding',
        '_TripCard',
        '_TripCard',
        '_TripCard',
        'Padding',
        '_TripCard',
        '_TripCard',
      ]);
      final list = t.widget<ListView>(find.byType(ListView));
      expect(list.padding, const EdgeInsets.fromLTRB(16, 8, 16, 90));
      expect(repo.pages, [
        (0, 20, 'COALESCE(utc_start_datetime, start_datetime) DESC'),
      ]);
    });

    testWidgets('future trips are read soonest first', (t) async {
      final repo = _FakeRepo(_fiveTrips());
      await pump(t, () => view(repo, moment: TimeMoment.future));
      await t.pumpAndSettle();
      expect(repo.pages, [
        (0, 20, 'COALESCE(utc_start_datetime, start_datetime) ASC'),
      ]);
    });

    testWidgets('no trips: the empty message', (t) async {
      await pump(t, () => view(_FakeRepo([])));
      await t.pumpAndSettle();
      expect(find.text('No trips yet'), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('trips not loaded yet are skeletons, and every page loads '
        'without scrolling', (t) async {
      final repo = _FakeRepo(_manyTrips(45))..gate = Completer<void>();
      await pump(t, () => view(repo));
      // The first page is in, the second one waits.
      for (var i = 0; i < 6; i++) {
        await t.pump();
      }
      // 1 divider (the first 20 are in November), 20 cards, 25 skeletons, and the
      // spinner of the page being loaded.
      expect(count(t, '_TripCard'), 20);
      expect(count(t, '_TripCardSkeleton'), 25);
      expect(rows(t).length, 1 + 20 + 25 + 1);
      expect(rows(t).first, 'Padding');
      expect(rows(t).last, 'Padding');

      repo.gate!.complete();
      await t.pumpAndSettle();
      expect(count(t, '_TripCard'), 45);
      // November, then October.
      expect(rows(t).length, 2 + 45);
      expect(repo.pages.map((p) => (p.$1, p.$2)), [
        (0, 20),
        (20, 20),
        (40, 20),
      ]);
    });

    testWidgets('a new revision re-reads the trips without a spinner', (
      t,
    ) async {
      final repo = _FakeRepo(_fiveTrips());
      await pump(t, () => view(repo));
      await t.pumpAndSettle();
      expect(find.text('Origin 1'), findsOneWidget);

      repo.trips = _fiveTrips(prefix: 'New ').sublist(0, 4);
      await t.pumpWidget(_app(settings, trainlog, view(repo, revision: 1)));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Origin 1'), findsOneWidget);
      await t.pumpAndSettle();
      expect(find.text('Origin 1'), findsNothing);
      expect(find.text('New Origin 1'), findsOneWidget);
      expect(find.text('427 km'), findsNWidgets(4));
    });

    testWidgets('Past to Future reloads behind a spinner', (t) async {
      final repo = _FakeRepo(_fiveTrips());
      await pump(t, () => view(repo));
      await t.pumpAndSettle();

      await t.pumpWidget(
        _app(settings, trainlog, view(repo, moment: TimeMoment.future)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await t.pumpAndSettle();
      expect(find.text('427 km'), findsNWidgets(5));
      expect(
        repo.pages.last.$3,
        'COALESCE(utc_start_datetime, start_datetime) ASC',
      );
    });

    testWidgets('a tap on a card opens the trip details', (t) async {
      final repo = _FakeRepo(_fiveTrips());
      await pump(t, () => view(repo));
      await t.pumpAndSettle();
      await t.tap(find.text('Origin 2'));
      await t.pumpAndSettle();
      expect(find.byType(TripDetailsMaterialSheet), findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);
    });
  });

  group('TripTableView (Material)', () {
    Widget view(_FakeRepo repo, {int revision = 0, TimeMoment? moment}) =>
        TripTableView(
          repo: repo,
          trainlog: trainlog,
          filter: null,
          timeMoment: moment ?? TimeMoment.past,
          revision: revision,
          footerHeight: (_) => 180,
        );

    /// Taps the header of column [index] (its label overflows its cell at
    /// this width, so the tap is given to the column itself).
    Future<void> sortBy(
      WidgetTester t,
      int index, {
      required bool ascending,
    }) async {
      t.widget<DataTable>(find.byType(DataTable)).columns[index].onSort!(
        index,
        ascending,
      );
      await t.pumpAndSettle();
    }

    Future<void> pumpTable(WidgetTester t, Widget Function() body) async {
      await pump(t, body, size: const Size(1300, 900));
      await t.pumpAndSettle();
    }

    testWidgets('the columns, a row per trip, newest first', (t) async {
      final repo = _FakeRepo(_fiveTrips());
      await pumpTable(t, () => view(repo));

      for (final header in [
        'Origin/Destination',
        'Departure Time',
        'Arrival Time',
        'Operator',
        'Line',
        'Length',
        'Visi.',
      ]) {
        expect(find.text(header), findsOneWidget, reason: header);
      }
      for (var i = 1; i <= 5; i++) {
        expect(find.text('Origin $i\nDestination $i'), findsOneWidget);
        expect(find.text('Line $i'), findsOneWidget);
      }
      expect(find.text('427 km'), findsNWidgets(5));
      expect(find.byIcon(Icons.train), findsNWidgets(5));
      final table = t.widget<PaginatedDataTable>(
        find.byType(PaginatedDataTable),
      );
      expect(table.source.rowCount, 5);
      expect(table.sortColumnIndex, 2);
      expect(table.sortAscending, isFalse);
      // (900 - 56 - 180) ~/ 48
      expect(table.rowsPerPage, 13);
      expect(repo.pages, isNotEmpty);
      expect(repo.pages.toSet(), {(0, 50, 'start_datetime DESC')});
      // Even rows are tinted.
      final rows = t.widget<DataTable>(find.byType(DataTable)).rows;
      final scheme = Theme.of(t.element(find.byType(DataTable))).colorScheme;
      expect(rows[0].color!.resolve({}), scheme.surfaceContainerHighest);
      expect(rows[1].color!.resolve({}), isNull);
    });

    testWidgets('a tap on a column sorts by it', (t) async {
      final repo = _FakeRepo(_fiveTrips());
      await pumpTable(t, () => view(repo));
      repo.pages.clear();

      await sortBy(t, 5, ascending: true);
      var table = t.widget<PaginatedDataTable>(find.byType(PaginatedDataTable));
      expect(table.sortColumnIndex, 5);
      expect(table.sortAscending, isTrue);
      expect(repo.pages.toSet(), {(0, 50, 'line_name ASC')});
      expect(find.text('Origin 1\nDestination 1'), findsOneWidget);

      repo.pages.clear();
      await sortBy(t, 5, ascending: false);
      table = t.widget<PaginatedDataTable>(find.byType(PaginatedDataTable));
      expect(table.sortAscending, isFalse);
      expect(repo.pages.toSet(), {(0, 50, 'line_name DESC')});

      // Columns without a database column of their own sort by start time.
      repo.pages.clear();
      await sortBy(t, 3, ascending: true);
      expect(repo.pages.toSet(), {(0, 50, 'start_datetime ASC')});
    });

    testWidgets('a new revision re-reads the rows and keeps the sort', (
      t,
    ) async {
      final repo = _FakeRepo(_fiveTrips());
      await pumpTable(t, () => view(repo));
      await sortBy(t, 5, ascending: true);
      repo.pages.clear();

      repo.trips = _fiveTrips(prefix: 'New ').sublist(0, 4);
      await t.pumpWidget(_app(settings, trainlog, view(repo, revision: 1)));
      await t.pumpAndSettle();
      expect(find.text('New Origin 1\nDestination 1'), findsOneWidget);
      expect(find.text('Origin 1\nDestination 1'), findsNothing);
      final table = t.widget<PaginatedDataTable>(
        find.byType(PaginatedDataTable),
      );
      expect(table.source.rowCount, 4);
      expect(table.sortColumnIndex, 5);
      expect(repo.pages.toSet(), {(0, 50, 'line_name ASC')});
    });

    testWidgets('Past to Future reads the future trips', (t) async {
      final repo = _FakeRepo(_fiveTrips());
      await pumpTable(t, () => view(repo));
      await t.pumpWidget(
        _app(settings, trainlog, view(repo, moment: TimeMoment.future)),
      );
      await t.pumpAndSettle();
      expect(find.text('Origin 1\nDestination 1'), findsOneWidget);
      expect(
        t
            .widget<PaginatedDataTable>(find.byType(PaginatedDataTable))
            .source
            .rowCount,
        5,
      );
    });

    testWidgets('no trips: an empty table', (t) async {
      await pumpTable(t, () => view(_FakeRepo([])));
      expect(find.text('Origin/Destination'), findsOneWidget);
      expect(
        t
            .widget<PaginatedDataTable>(find.byType(PaginatedDataTable))
            .source
            .rowCount,
        0,
      );
    });

    testWidgets('a tap on a row opens the trip details', (t) async {
      final repo = _FakeRepo(_fiveTrips());
      await pumpTable(t, () => view(repo));
      await t.tap(find.text('Origin 2\nDestination 2'));
      await t.pumpAndSettle();
      expect(find.byType(TripDetailsMaterialSheet), findsOneWidget);
    });
  });
}

Widget _app(SettingsProvider settings, TrainlogProvider trainlog, Widget body) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: trainlog),
      ChangeNotifierProvider(create: (_) => TripsProvider()),
      ChangeNotifierProvider(create: (_) => PolylineProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: body),
    ),
  );
}
