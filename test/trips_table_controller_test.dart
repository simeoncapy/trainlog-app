import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/models/time_moment.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/models/trips_filter.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/features/trips/trips_list_controller.dart';
import 'package:trainlog_app/features/trips/trips_table_controller.dart';

Trips _trip(int i) => Trips(
  uid: '$i',
  username: 'simtester',
  originStation: 'Origin $i',
  destinationStation: 'Destination $i',
  startDatetime: DateTime(2026, 11, 20, 8).subtract(Duration(days: i)),
  endDatetime: DateTime(2026, 11, 20, 10).subtract(Duration(days: i)),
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

class _FakeRepo implements TripsRepository {
  _FakeRepo(int n) : trips = [for (var i = 0; i < n; i++) _trip(i)];

  List<Trips> trips;
  final pages = <(int?, int?, String?)>[];
  bool failPages = false;

  /// While set, pages wait for it.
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
    final answer = trips.skip(offset ?? 0).take(limit ?? trips.length).toList();
    await gate?.future;
    if (failPages) throw StateError('database is closed');
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('TripsTableController', () {
    TripsTableController table(_FakeRepo repo) => TripsTableController(
      repo: repo,
      filter: null,
      timeMoment: TimeMoment.past,
    );

    test('counts, then reads a page once for all its rows', () async {
      final repo = _FakeRepo(120);
      final c = table(repo);
      var notified = 0;
      c.addListener(() => notified++);

      expect(c.rowCount, 0);
      expect(c.tripAt(0), isNull);
      await c.refresh();
      expect(c.rowCount, 120);
      expect(notified, 1);
      expect(repo.pages, isEmpty);

      // The rows of the first page, then one of the third.
      expect(c.tripAt(0), isNull);
      expect(c.tripAt(1), isNull);
      expect(c.tripAt(49), isNull);
      expect(c.tripAt(100), isNull);
      await pumpEventQueue();
      expect(repo.pages, [
        (0, 50, 'start_datetime ASC'),
        (100, 50, 'start_datetime ASC'),
      ]);
      expect(c.tripAt(0)!.uid, '0');
      expect(c.tripAt(49)!.uid, '49');
      expect(c.tripAt(119)!.uid, '119');
      expect(notified, 3);

      // Out of range: no row, no read.
      expect(c.tripAt(120), isNull);
      expect(c.tripAt(-1), isNull);
      await pumpEventQueue();
      expect(repo.pages.length, 2);
    });

    test('sorting reads the rows again, by the column', () async {
      final repo = _FakeRepo(5);
      final c = table(repo);
      await c.refresh();
      c.tripAt(0);
      await pumpEventQueue();
      expect(c.tripAt(0), isNotNull);

      c.sort('lineName', ascending: false);
      expect(c.rowCount, 5);
      expect(c.tripAt(0), isNull);
      await pumpEventQueue();
      expect(repo.pages.last, (0, 50, 'line_name DESC'));
      expect(c.tripAt(0), isNotNull);

      // A column without a database column of its own: by start time.
      c.sort('origin_destination', ascending: true);
      c.tripAt(0);
      await pumpEventQueue();
      expect(repo.pages.last, (0, 50, 'start_datetime ASC'));
    });

    test('a page read before a sort is dropped', () async {
      final repo = _FakeRepo(5)..gate = Completer<void>();
      final c = table(repo);
      await c.refresh();
      c.tripAt(0);
      await pumpEventQueue();
      expect(repo.pages.length, 1);

      // The first read answers after the trips changed and the sort did.
      repo.trips = [_trip(7)];
      c.sort('type', ascending: true);
      c.tripAt(0);
      repo.gate!.complete();
      await pumpEventQueue();
      expect(repo.pages.last, (0, 50, 'type ASC'));
      expect(c.tripAt(0)!.uid, '7');
    });

    test('refresh counts again and re-reads', () async {
      final repo = _FakeRepo(5);
      final c = table(repo);
      await c.refresh();
      c.tripAt(0);
      await pumpEventQueue();

      repo.trips = [_trip(7), _trip(8)];
      await c.refresh();
      expect(c.rowCount, 2);
      expect(c.tripAt(0), isNull);
      await pumpEventQueue();
      expect(c.tripAt(0)!.uid, '7');
    });

    test(
      'a page that fails leaves its rows empty, without asking again',
      () async {
        final repo = _FakeRepo(5)..failPages = true;
        final c = table(repo);
        await c.refresh();
        c.tripAt(0);
        await pumpEventQueue();
        expect(c.tripAt(0), isNull);
        expect(c.tripAt(1), isNull);
        await pumpEventQueue();
        expect(repo.pages.length, 1);

        repo.failPages = false;
        await c.refresh();
        c.tripAt(0);
        await pumpEventQueue();
        expect(c.tripAt(0), isNotNull);
      },
    );
  });

  group('TripsListController, as the Material cards read it', () {
    test('the loaded trips in order, and how many are still to load', () async {
      final repo = _FakeRepo(45);
      final list = TripsListController(
        repo: repo,
        filter: null,
        timeMoment: TimeMoment.past,
      );
      await list.load();
      expect(list.trips.map((t) => t.uid), [for (var i = 0; i < 20; i++) '$i']);
      expect(list.pendingCount, 25);

      await list.loadMore();
      await list.loadMore();
      expect(list.trips.length, 45);
      expect(list.pendingCount, 0);
      expect(list.hasMore, isFalse);
    });
  });
}
