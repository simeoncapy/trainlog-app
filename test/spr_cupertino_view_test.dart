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
import 'package:trainlog_app/features/spr/cupertino/spr_cupertino_view.dart';
import 'package:trainlog_app/features/spr/widgets/spr_page_actions.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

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
}
