import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:trainlog_app/core/data/models/polyline_entry.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/models/trips_filter.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/features/map/filter/map_filter_sheet.dart';
import 'package:trainlog_app/features/trips/search_filter_sheet/trips_filter_controller.dart';
import 'package:trainlog_app/features/trips/search_filter_sheet/trips_search_filter_sheet.dart';
import 'package:trainlog_app/features/trips/trips_page_controller.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_user_lists.dart';
import 'user_list_harness.dart';

/// Counts the trips of the filter's tags; the user's own trips are 1 to 3.
class _FakeRepo implements TripsRepository {
  @override
  Future<int> countFilteredTrips({
    required bool showFutureTrips,
    TripsFilterResult? filter,
  }) async => filter?.taggedTripIds?.length ?? 9;

  @override
  Future<Set<int>> getTripIds() async => {1, 2, 3};

  @override
  Future<LinkedHashMap<String, ({int past, int future})>>
  fetchOperatorsByTripPF({TripsFilterResult? filter}) async => LinkedHashMap();

  @override
  Future<LinkedHashMap<String, ({int past, int future})>>
  fetchCountriesByTripPF({TripsFilterResult? filter}) async => LinkedHashMap();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Trains only, all of 2025.
class _FakeTrips extends TripsProvider {
  @override
  List<int> get years => const [2025];
  @override
  List<VehicleType> get vehicleTypes => const [VehicleType.train];
}

PolylineEntry _line(int id) => PolylineEntry(
  polyline: Polyline(points: const [LatLng(0, 0), LatLng(1, 1)]),
  type: VehicleType.train,
  startDate: DateTime(2025, 3),
  creationDate: DateTime(2025, 3),
  utcStartDate: DateTime.utc(2025, 3),
  utcEndDate: DateTime.utc(2025, 3),
  hasTimeRange: false,
  tripId: id,
);

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  // Trip 50 is another member's.
  Map<String, dynamic> tagsJson() => tagListJson([
    tagJson(uid: 1, name: 'Japan', tripIds: [1, 2]),
    tagJson(uid: 2, name: 'Night trains', tripIds: [2, 3, 50]),
  ]);

  group('filter', () {
    final list = TagList.fromJson(tagsJson());

    test('several tags: the trips with any of them', () {
      const none = TripsFilterResult();
      expect(none.taggedTripIds, isNull);
      final both = none.copyWith(
        tags: {for (final tag in list.tags) tag.uid: tag.tripIds},
      );
      expect(both.taggedTripIds, {1, 2, 3, 50});
      expect(both.isEmpty, isFalse);
      expect(both, isNot(none));
    });

    test('follows the tags as they change', () {
      const filter = TripsFilterResult(
        tags: {
          1: {1},
          9: {7},
        },
      );
      final updated = filter.withTagsOf(list);
      expect(updated.tags.keys, [1], reason: 'tag 9 is gone');
      expect(updated.taggedTripIds, {1, 2});
      expect(updated, isNot(filter));
      expect(updated.hashCode, isNot(filter.hashCode));
      expect(updated.withTagsOf(list), updated);
      // A tag without trips shows none, not all of them.
      const empty = TripsFilterResult(tags: {1: {}});
      expect(empty.taggedTripIds, isEmpty);
      expect(empty.isEmpty, isFalse);
    });

    test('the trips page applies it, and drops it with its last tag', () async {
      SharedPreferences.setMockInitialValues({});
      final page = TripsPageController()..repository = _FakeRepo();
      addTearDown(page.dispose);
      page.updateTags(list);
      page.applyFilter(const TripsFilterResult(tags: {1: {}}));
      await pumpEventQueue();
      expect(page.summaryCount, 2);
      page.updateTags(const TagList());
      expect(page.activeFilter, isNull);
    });

    test('the query of the trips', () async {
      sqfliteFfiInit();
      final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      addTearDown(db.close);
      await db.execute(
        'CREATE TABLE trips (uid TEXT PRIMARY KEY, utc_start_datetime TEXT, '
        'origin_station TEXT, destination_station TEXT, material_type TEXT, '
        'line_name TEXT, operator TEXT)',
      );
      for (var id = 1; id <= 4; id++) {
        await db.insert('trips', {
          'uid': '$id',
          'utc_start_datetime': '2025-03-01T10:00:00',
          'origin_station': id == 4 ? 'Kyoto' : 'Köln',
        });
      }
      final repo = TripsRepository(db);
      expect(await repo.getTripIds(), {1, 2, 3, 4});
      Future<int> count(Map<int, Set<int>> tags) => repo.countFilteredTrips(
        showFutureTrips: false,
        filter: TripsFilterResult(tags: tags),
      );
      expect(await count({}), 4);
      expect(
        await count({
          1: {1, 2},
          2: {2, 3, 50},
        }),
        3,
      );
      expect(await count({1: {}}), 0);
      // More than SQLite takes arguments.
      expect(
        await count({
          1: {for (var i = 3; i < 40000; i++) i},
        }),
        2,
      );

      // The text finds stations and tags alike, within the other filters.
      Future<int> search(
        String keyword, [
        Map<int, Set<int>> tags = const {},
      ]) => repo.countFilteredTrips(
        showFutureTrips: false,
        filter: TripsFilterResult(
          keyword: keyword,
          tags: tags,
        ).withTagsOf(list),
      );
      expect(await search('kyoto'), 1);
      expect(await search('japan'), 2);
      expect(await search('japan', {2: {}}), 1);
      expect(await search('nowhere'), 0);

      // Whatever the case and the accents, on either side.
      for (final keyword in ['koln', 'Köln', 'KÖLN', 'Ko\u0308ln', ' öln ']) {
        expect(await search(keyword), 3, reason: keyword);
      }
      Future<void> set(int id, Map<String, Object?> values) =>
          db.update('trips', values, where: 'uid = ?', whereArgs: ['$id']);
      await set(1, {'origin_station': 'Gießen', 'destination_station': 'Łódź'});
      await set(2, {'operator': '%C3%96BB&&Deutsche%20Bahn'});
      await set(3, {'line_name': 'Ligne É', 'material_type': 'ČD 100%'});
      await set(4, {'destination_station': '東京'});
      for (final (keyword, count) in [
        ('Gießen', 1),
        ('giessen', 1),
        ('lodz', 1),
        ('öbb', 1),
        ('OBB', 1),
        ('deutsche bahn', 1),
        ('ligne e', 1),
        ('cd 1', 1),
        ('100%', 1),
        ('東京', 1),
        // Neither a wildcard nor the encoding of the operators.
        ('%', 1),
        ('c3', 0),
        ('k_oto', 0),
      ]) {
        expect(await search(keyword), count, reason: keyword);
      }
    });

    test('a text search is read once, until the trips change', () async {
      sqfliteFfiInit();
      final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      addTearDown(db.close);
      await db.execute(
        'CREATE TABLE trips (uid TEXT PRIMARY KEY, utc_start_datetime TEXT, '
        'origin_station TEXT, destination_station TEXT, material_type TEXT, '
        'line_name TEXT, operator TEXT)',
      );
      for (var id = 1; id <= 3; id++) {
        await db.insert('trips', {
          'uid': '$id',
          'utc_start_datetime': '2025-03-01T10:00:00',
          'origin_station': 'Köln',
        });
      }
      final repo = TripsRepository(db);
      Future<int> search(String keyword) => repo.countFilteredTrips(
        showFutureTrips: false,
        filter: TripsFilterResult(keyword: keyword),
      );
      expect(await search('koln'), 3);

      // Written behind the repository's back: the search kept is used.
      await db.update(
        'trips',
        {'origin_station': 'Kyoto'},
        where: 'uid = ?',
        whereArgs: ['1'],
      );
      expect(await search('Köln'), 3);

      // Through the repository, by this one or another: read again.
      await TripsRepository(db).deleteTripById('2');
      expect(await search('koln'), 1);
      expect(await search('kyoto'), 1);
    });

    test('the text names tags, whatever the case and the accents', () async {
      final tags = TagList.fromJson(
        tagListJson([
          tagJson(uid: 1, name: 'Été 2025', tripIds: [1, 2]),
          tagJson(uid: 2, name: 'Night trains', tripIds: [3]),
        ]),
      );
      Set<int> trips(String keyword) =>
          TripsFilterResult.tripsOfTagsNamed(keyword, tags.tags);
      expect(trips(' ete '), {1, 2});
      expect(trips('ÉTÉ'), {1, 2});
      expect(trips('t'), {1, 2, 3});
      expect(trips('  '), isEmpty);
      expect(trips('alps'), isEmpty);

      final sheet = TripsFilterController(
        repo: _FakeRepo(),
        countryCodes: const [],
        typeOptions: const [],
        showFutureTrips: false,
        tagOptions: tags.tags,
      )..setKeyword('night');
      addTearDown(sheet.dispose);
      expect(sheet.result.keywordTripIds, {3});
      expect(sheet.result.tags, isEmpty);

      // The active search follows a renamed tag.
      SharedPreferences.setMockInitialValues({});
      final page = TripsPageController()..repository = _FakeRepo();
      addTearDown(page.dispose);
      page.applyFilter(sheet.result);
      page.updateTags(list);
      expect(page.activeFilter!.keywordTripIds, {2, 3, 50});
      page.updateTags(const TagList());
      expect(page.activeFilter!.keywordTripIds, isEmpty);
      expect(page.activeFilter!.keyword, 'night');
    });
  });

  for (final design in DesignLanguage.values) {
    final isIos = design == DesignLanguage.cupertino;

    testWidgets('${design.name}: tags in the trips search', (t) async {
      final h = UserListHarness(tags: tagsJson());
      final changes = <TripsFilterResult>[];
      Widget sheet() => Scaffold(
        body: TripsSearchFilterSheet(
          key: UniqueKey(),
          repo: _FakeRepo(),
          countryOptions: const {},
          typeOptions: const [VehicleType.train],
          showFutureTrips: false,
          onChanged: changes.add,
        ),
      );
      // The tags are there before the sheet is.
      final open = ValueNotifier(false);
      addTearDown(open.dispose);
      await h.pump(
        t,
        design,
        ValueListenableBuilder(
          valueListenable: open,
          builder: (_, isOpen, _) => isOpen ? sheet() : const SizedBox(),
        ),
      );
      open.value = true;
      await t.pumpAndSettle();

      if (isIos) {
        await t.tap(find.text('Tags'));
      } else {
        await t.ensureVisible(find.text('Add').last);
        await t.tap(find.text('Add').last);
      }
      await t.pumpAndSettle();
      expect(find.text('Japan'), findsOneWidget);
      await t.tap(find.text('Night trains'));
      await t.pumpAndSettle();
      expect(changes.last.tags, {
        2: {2, 3, 50},
      });
      await t.tap(isIos ? find.byTooltip('Done') : find.text('Done'));
      await t.pumpAndSettle();
      expect(find.text('Night trains'), findsOneWidget);
      expect(find.text('Japan'), findsNothing);
    });

    testWidgets('${design.name}: tags in the map filter', (t) async {
      final h = UserListHarness(tags: tagsJson());
      late PolylineProvider poly;
      await h.pump(
        t,
        design,
        Scaffold(body: MapFilterSheet(onClose: () {})),
        providers: [
          ChangeNotifierProvider(
            create: (context) {
              poly = PolylineProvider(tags: h.tags)
                ..updateDependencies(
                  trips: _FakeTrips(),
                  settings: context.read<SettingsProvider>(),
                );
              for (final id in [1, 2, 3, 4]) {
                poly.upsertPolyline(_line(id));
              }
              return poly;
            },
          ),
        ],
      );
      expect(poly.visibleTripCount, 4);
      expect(poly.tagChoices.map((c) => c.count), [2, 2]);

      await t.tap(find.text(isIos ? 'Tags' : 'Add'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('map-tag-1')));
      await t.pumpAndSettle();
      expect(poly.visibleTripCount, 2);
      await t.tap(find.byKey(const ValueKey('map-tag-2')));
      await t.pumpAndSettle();
      expect(poly.visibleTripCount, 3);

      await t.enterText(find.byType(EditableText).last, 'night');
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('map-tag-1')), findsNothing);
      await t.tap(isIos ? find.byTooltip('Close').last : find.text('Done'));
      await t.pumpAndSettle();
      if (isIos) expect(find.text('Japan, Night trains'), findsOneWidget);

      // A trip leaves a tag, then the tag is deleted.
      h.tagsJson = tagListJson([
        tagJson(uid: 1, name: 'Japan', tripIds: [1]),
      ]);
      unawaited(h.tags.refresh());
      await UserListHarness.settle(t);
      expect(poly.selectedTags, {1});
      expect(poly.visibleTripCount, 1);

      unawaited(poly.resetFilters());
      await t.pumpAndSettle();
      expect(poly.selectedTags, isEmpty);
      expect(poly.visibleTripCount, 4);
      await t.pumpAndSettle();
    });

    testWidgets('${design.name}: no tag, no tag filter', (t) async {
      final h = UserListHarness();
      await h.pump(
        t,
        design,
        Scaffold(body: MapFilterSheet(onClose: () {})),
        providers: [
          ChangeNotifierProvider(create: (_) => PolylineProvider(tags: h.tags)),
        ],
      );
      expect(find.text('Tags'), findsNothing);
    });
  }
}
