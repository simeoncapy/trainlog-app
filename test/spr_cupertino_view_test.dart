import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/data/models/geolog_note.dart';
import 'package:trainlog_app/core/data/models/pre_record_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/services/pre_record_service.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/spr/cupertino/spr_cupertino_view.dart';
import 'package:trainlog_app/features/spr/smart_prerecorder_page.dart';
import 'package:trainlog_app/features/spr/widgets/spr_page_actions.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/ui/cupertino/app_glass_toast.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/shimmer_box.dart';

import 'fake_trainlog_server.dart';

/// Keeps the records in memory instead of the cache file.
class _MemoryService extends PreRecordService {
  _MemoryService(this.stored);

  List<PreRecordModel> stored;
  int saves = 0;

  @override
  Future<List<PreRecordModel>> loadAll() async => List.of(stored);

  @override
  Future<void> saveAll(List<PreRecordModel> records) async {
    saves++;
    stored = List.of(records);
  }
}

final _now = DateTime.now();
final _today = DateTime(_now.year, _now.month, _now.day);

PreRecordModel _record(
  int id,
  String? station,
  DateTime at, {
  GeologNote? note,
}) => PreRecordModel(
  id: id,
  stationName: station,
  address: station == null ? null : '$station street',
  lat: 45.76,
  long: 4.86,
  dateTime: at,
  type: station == null ? VehicleType.unknown : VehicleType.train,
  loaded: true,
  note: note,
);

/// Two Geologs today, one on 3 March 2025.
List<PreRecordModel> _records() => [
  _record(1, 'Lyon Part-Dieu', _today.add(const Duration(hours: 1))),
  _record(
    2,
    'Paris Gare de Lyon',
    _today.add(const Duration(hours: 1, minutes: 2)),
    note: const GeologNote(seat: '12'),
  ),
  _record(3, null, DateTime(2025, 3, 3, 9)),
];

void main() {
  group('PreRecordProvider.deleteRecord', () {
    test('removes the record, drops it from the selection, saves', () async {
      final service = _MemoryService(_records());
      final provider = PreRecordProvider(service: service);
      await provider.loadRecords();
      provider.toggleSelection(1);
      provider.toggleSelection(2);

      await provider.deleteRecord(1);

      expect(provider.records.map((r) => r.id), [2, 3]);
      expect(provider.selectedIds, [2]);
      expect(service.stored.map((r) => r.id), [2, 3]);
      expect(service.saves, 1);
    });

    test('an unknown id deletes nothing', () async {
      final service = _MemoryService(_records());
      final provider = PreRecordProvider(service: service);
      await provider.loadRecords();
      expect(await provider.deleteRecord(99), isNull);
      expect(provider.records, hasLength(3));
      expect(service.saves, 0);
    });
  });

  group('PreRecordProvider.restoreRecord', () {
    test('puts the record back where it was, note and selection too', () async {
      final service = _MemoryService(_records());
      final provider = PreRecordProvider(service: service);
      await provider.loadRecords();
      // Newest first: 2, 1, 3. Departure 2, arrival 1.
      expect(provider.records.map((r) => r.id), [2, 1, 3]);
      provider.toggleSelection(2);
      provider.toggleSelection(1);

      final deleted = await provider.deleteRecord(2);
      expect(provider.records.map((r) => r.id), [1, 3]);
      expect(provider.selectedIds, [1]);

      await provider.restoreRecord(deleted!);
      expect(provider.records.map((r) => r.id), [2, 1, 3]);
      expect(provider.recordById(2).note?.seat, '12');
      expect(provider.selectedIds, [2, 1]);
      expect(service.stored.map((r) => r.id), [2, 1, 3]);
      expect(service.stored.first.note?.seat, '12');

      // Undone once only.
      await provider.restoreRecord(deleted);
      expect(provider.records.map((r) => r.id), [2, 1, 3]);
    });

    test('follows the order if it changed meanwhile', () async {
      final provider = PreRecordProvider(service: _MemoryService(_records()));
      await provider.loadRecords();
      final deleted = await provider.deleteRecord(1);
      provider.toggleSortOrder();
      expect(provider.records.map((r) => r.id), [3, 2]);

      await provider.restoreRecord(deleted!);
      expect(provider.records.map((r) => r.id), [3, 1, 2]);
    });
  });

  group('PreRecordProvider selection', () {
    PreRecordModel loading(int id) =>
        PreRecordModel(id: id, dateTime: _today, loaded: false);

    test('a Geolog still being recorded cannot be selected', () async {
      final provider = PreRecordProvider(
        service: _MemoryService([..._records(), loading(9)]),
      );
      await provider.loadRecords();
      var changes = 0;
      provider.addListener(() => changes++);

      provider.toggleSelection(9);
      provider.toggleSelection(404);
      expect(provider.selectedIds, isEmpty);
      expect(changes, 0);

      provider.toggleSelection(1);
      expect(provider.selectedIds, [1]);
    });

    test('a selected id always has its record', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final service = _MemoryService([..._records(), loading(9)]);
      final provider = PreRecordProvider(service: service);
      await provider.loadRecords();
      provider.toggleSelection(1);
      provider.toggleSelection(2);

      // Recording fails (no location plugin here): the unfinished Geologs
      // go, the selection keeps only what is left.
      final outcome = await provider.recordNewLog(
        trainlog: TrainlogProvider(),
        radiusMeters: 500,
        pickStation: (_) async => null,
      );
      expect(outcome, RecordOutcome.failed);
      expect(provider.records.map((r) => r.id), [2, 1, 3]);
      expect(provider.selectedIds, [1, 2]);
      expect(provider.validateSelection().isEmpty, isFalse);

      // The file changed under the page: what is gone is unselected.
      service.stored = [service.stored.last];
      await provider.loadRecords();
      expect(provider.selectedIds, isEmpty);
      expect(provider.validateSelection().isEmpty, isTrue);
    });
  });

  group('SprCupertinoView', () {
    tearDown(() => AppPlatform.debugDesignOverride = null);

    late PreRecordProvider provider;
    late List<String> calls;

    Future<void> pump(
      WidgetTester t, {
      List<PreRecordModel>? records,
      Brightness brightness = Brightness.light,
    }) async {
      AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
      calls = [];
      late SettingsProvider settings;
      await t.runAsync(() async {
        SharedPreferences.setMockInitialValues({});
        settings = SettingsProvider();
        await settings.ready;
        provider = PreRecordProvider(
          service: _MemoryService(records ?? _records()),
        );
        await provider.loadRecords();
      });

      await t.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: provider),
          ],
          child: MaterialApp(
            theme: brightness == Brightness.dark
                ? AppTheme.dark
                : AppTheme.light,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Consumer<PreRecordProvider>(
              builder: (context, p, _) {
                final valid = p.validateSelection().isValid;
                return SprCupertinoView(
                  actions: SprPageActions(
                    onPrimaryActionsReady: (_) {},
                    explanation: const SizedBox.shrink(),
                    errorBanner: const [],
                    isValidSelection: valid,
                    createTrip: valid ? () => calls.add('create') : null,
                    record: () => calls.add('record'),
                    delete: () => calls.add('delete'),
                    openNote: (r) => calls.add('note ${r.id}'),
                    sortIcon: Icons.sort,
                    sortTooltip: '',
                    deleteLabel: ({bool short = false}) => '',
                    selectionHint: switch (p.selectedIds.length) {
                      0 => null,
                      1 => const SprSelectionHint('pick arrival'),
                      _ => SprSelectionHint('pair', isError: !valid),
                    },
                    deleteAll: () => calls.add('delete all'),
                    deleteOne: (r, {bool confirm = true}) =>
                        calls.add('delete ${r.id} $confirm'),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await t.pump();
    }

    testWidgets('groups the Geologs by day, under the large title', (t) async {
      await pump(t);
      expect(find.text('Geolog'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Monday, March 3, 2025'), findsOneWidget);
      expect(find.text('Lyon Part-Dieu'), findsOneWidget);
      expect(find.text('Paris Gare de Lyon'), findsOneWidget);
      // No station found: "Unknown station" and the coordinates.
      expect(find.text('Unknown station'), findsOneWidget);
      expect(find.text('45.760000, 4.860000'), findsOneWidget);
      // Newest first.
      expect(
        t.getTopLeft(find.text('Paris Gare de Lyon')).dy,
        lessThan(t.getTopLeft(find.text('Lyon Part-Dieu')).dy),
      );
      expect(find.text('Record'), findsOneWidget);
      expect(find.byKey(const ValueKey('spr-selection-hint')), findsNothing);
    });

    testWidgets('the note button tells a Geolog with a note', (t) async {
      await pump(t);
      expect(find.byKey(const ValueKey('geolog-note-add')), findsNWidgets(2));
      expect(find.byKey(const ValueKey('geolog-note-edit')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('geolog-note-edit')));
      expect(calls, ['note 2']);
      expect(provider.selectedIds, isEmpty);
    });

    testWidgets('a tap selects the departure, then the arrival', (t) async {
      await pump(t);
      await t.tap(find.text('Lyon Part-Dieu'));
      await t.pump();
      expect(provider.selectedIds, [1]);
      expect(find.text('D'), findsOneWidget);
      expect(find.text('pick arrival'), findsOneWidget);
      expect(find.text('Delete (1)'), findsOneWidget);
      expect(find.text('Record'), findsNothing);

      // Create a trip is disabled until the pair is valid.
      await t.tap(find.text('Create a trip'));
      expect(calls, isEmpty);

      await t.tap(find.text('Paris Gare de Lyon'));
      await t.pump();
      expect(find.text('A'), findsOneWidget);
      expect(find.text('Delete (2)'), findsOneWidget);
      await t.tap(find.text('Create a trip'));
      await t.tap(find.text('Delete (2)'));
      expect(calls, ['create', 'delete']);

      // A second tap deselects.
      await t.tap(find.text('Lyon Part-Dieu'));
      await t.pump();
      expect(provider.selectedIds, [2]);
    });

    testWidgets('a Geolog being recorded: no selection, no swipe', (t) async {
      await pump(
        t,
        records: [
          ..._records(),
          PreRecordModel(
            id: 9,
            dateTime: _today.add(const Duration(hours: 2)),
            loaded: false,
          ),
        ],
      );
      final row = find.ancestor(
        of: find.byType(ShimmerBox),
        matching: find.byType(AppListTile),
      );
      expect(row, findsOneWidget);

      await t.tap(row);
      await t.pump();
      expect(provider.selectedIds, isEmpty);

      await t.drag(row, const Offset(-200, 0));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('Delete'), findsNothing);
      expect(calls, isEmpty);

      // A finished one still swipes.
      await t.drag(find.text('Lyon Part-Dieu'), const Offset(-200, 0));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('a full swipe deletes without asking', (t) async {
      await pump(t);
      final width = t.getSize(find.byType(AppListTile).first).width;
      await t.drag(find.text('Lyon Part-Dieu'), Offset(-width * 0.9, 0));
      await t.pump(const Duration(milliseconds: 500));
      expect(calls, ['delete 1 false']);
    });

    testWidgets('the bin in the header deletes all', (t) async {
      await pump(t);
      await t.tap(find.bySemanticsLabel('Delete all'));
      expect(calls, ['delete all']);
    });

    testWidgets('no Geolog: the empty state above Record', (t) async {
      await pump(t, records: []);
      expect(find.text('No Geologs'), findsOneWidget);
      await t.tap(find.text('Record'));
      // Nothing to delete: the bin is disabled.
      await t.tap(find.bySemanticsLabel('Delete all'), warnIfMissed: false);
      expect(calls, ['record']);
    });

    testWidgets('dark mode builds', (t) async {
      await pump(t, brightness: Brightness.dark);
      await t.tap(find.text('Lyon Part-Dieu'));
      await t.pump();
      expect(find.text('D'), findsOneWidget);
    });
  });

  group('Geolog page: a full swipe can be undone', () {
    tearDown(() {
      AppGlassToast.hide();
      AppPlatform.debugDesignOverride = null;
    });

    late _MemoryService service;

    Future<void> pumpPage(WidgetTester t) async {
      AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
      service = _MemoryService(_records());
      late SettingsProvider settings;
      late TrainlogProvider trainlog;
      await t.runAsync(() async {
        SharedPreferences.setMockInitialValues({});
        settings = SettingsProvider();
        await settings.ready;
        final client = TrainlogHttpClient()
          ..dio.httpClientAdapter = FakeAdapter(
            fakeServer(signedIn: () => true),
          );
        trainlog = TrainlogProvider(client: client);
      });
      await t.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: trainlog),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SmartPrerecorderPage(
              onPrimaryActionsReady: (_) {},
              service: service,
            ),
          ),
        ),
      );
      await t.pump();
      await t.pump();
    }

    Future<void> fullSwipe(WidgetTester t, String station) async {
      final width = t.getSize(find.byType(AppListTile).first).width;
      await t.drag(find.text(station), Offset(-width * 0.9, 0));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
    }

    testWidgets('Undo puts the Geolog back, with its note', (t) async {
      await pumpPage(t);
      expect(find.text('Paris Gare de Lyon'), findsOneWidget);

      await fullSwipe(t, 'Paris Gare de Lyon');
      // Gone at once, without a confirmation.
      expect(find.text('Paris Gare de Lyon'), findsNothing);
      expect(service.stored.map((r) => r.id), [1, 3]);
      expect(find.text('Geolog deleted'), findsOneWidget);

      await t.tap(find.text('Undo'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text('Paris Gare de Lyon'), findsOneWidget);
      expect(find.text('Geolog deleted'), findsNothing);
      expect(service.stored.map((r) => r.id), [2, 1, 3]);
      expect(service.stored.first.note?.seat, '12');
      // Newest first, as before.
      expect(
        t.getTopLeft(find.text('Paris Gare de Lyon')).dy,
        lessThan(t.getTopLeft(find.text('Lyon Part-Dieu')).dy),
      );
      await t.pump(const Duration(seconds: 6));
    });

    testWidgets('without Undo the Geolog stays deleted', (t) async {
      await pumpPage(t);
      await fullSwipe(t, 'Lyon Part-Dieu');
      expect(find.text('Undo'), findsOneWidget);

      await t.pump(const Duration(seconds: 5));
      await t.pump(const Duration(seconds: 1));
      expect(find.text('Undo'), findsNothing);
      expect(find.text('Lyon Part-Dieu'), findsNothing);
      expect(service.stored.map((r) => r.id), [2, 3]);
    });
  });
}
