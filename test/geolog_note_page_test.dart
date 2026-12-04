import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/core/data/models/geolog_note.dart';
import 'package:trainlog_app/core/data/models/pre_record_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/spr/geolog_note_controller.dart';
import 'package:trainlog_app/features/spr/geolog_note_page.dart';
import 'package:trainlog_app/features/spr/widgets/pre_record_tile.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/widgets/trip_form/energy_choice_card_selector.dart';
import 'package:trainlog_app/widgets/trip_form/visibility_choice_card_selector.dart';

import 'fake_trainlog_server.dart';

/// The station search fails the first time, then finds a station.
class _FlakyStations extends TrainlogProvider {
  _FlakyStations({super.client});

  int calls = 0;

  @override
  Future<List<(String?, String?, VehicleType, double)>>
  findStationsFromCoordinate(
    double lat,
    double long, {
    int distanceLimitMeters = 500,
    bool returnUniqueEvenIfOutOfRange = true,
  }) async {
    if (++calls == 1) throw Exception('offline');
    return [('Lyon Jean Macé', 'Place Jean Macé', VehicleType.train, 120.0)];
  }
}

PreRecordModel _record({GeologNote? note}) => PreRecordModel(
  id: 7,
  stationName: 'Lyon Part-Dieu',
  lat: 45.760585,
  long: 4.859435,
  dateTime: DateTime(2026, 10, 31, 8, 0),
  type: VehicleType.train,
  loaded: true,
  note: note,
);

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  DesignLanguage design = DesignLanguage.material,
  TrainlogProvider Function(TrainlogHttpClient client)? buildTrainlog,
}) async {
  AppPlatform.debugDesignOverride = design;
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  late SettingsProvider settings;
  late TrainlogProvider trainlog;
  await tester.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsProvider();
    await settings.ready;
    final client = TrainlogHttpClient()
      ..dio.httpClientAdapter = FakeAdapter(fakeServer(signedIn: () => true));
    trainlog =
        buildTrainlog?.call(client) ?? TrainlogProvider(client: client);
  });

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider<TrainlogProvider>.value(value: trainlog),
        ChangeNotifierProvider(create: (_) => TripsProvider()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A button opening the note page of [record]; [onClosed] gets what the
/// page popped with.
Widget _opener(
  PreRecordModel record,
  void Function(GeologNoteResult? result) onClosed,
) => Builder(
  builder: (context) => Scaffold(
    body: TextButton(
      onPressed: () async {
        final result = await Navigator.of(context).push<GeologNoteResult>(
          MaterialPageRoute(builder: (_) => GeologNotePage(record: record)),
        );
        onClosed(result);
      },
      child: const Text('open'),
    ),
  ),
);

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  testWidgets('the card tells a Geolog with a note from one without', (
    tester,
  ) async {
    await _pump(
      tester,
      Scaffold(
        body: Column(
          children: [
            PreRecordTile(
              record: _record(),
              selected: false,
              selectionIndex: -1,
              onTap: () {},
              onNote: () {},
            ),
            PreRecordTile(
              record: _record(note: const GeologNote(seat: '12')),
              selected: false,
              selectionIndex: -1,
              onTap: () {},
              onNote: () {},
            ),
          ],
        ),
      ),
    );

    expect(find.text('Add note'), findsOneWidget);
    expect(find.text('Edit note'), findsOneWidget);
    expect(find.byTooltip('This Geolog has a note'), findsOneWidget);
  });

  testWidgets('the note page shows the station, its position and the note', (
    tester,
  ) async {
    GeologNoteResult? result;
    await _pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<GeologNoteResult>(
                MaterialPageRoute(
                  builder: (_) => GeologNotePage(
                    record: _record(
                      note: const GeologNote(seat: '12', delayMinutes: 4),
                    ),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Geolog note'), findsOneWidget);
    expect(find.text('Lyon Part-Dieu'), findsOneWidget);
    expect(find.text('45.760585, 4.859435'), findsOneWidget);
    expect(find.byTooltip('Delete note'), findsOneWidget);
    // No visibility choice on a note.
    expect(
      find.byType(VisibilityChoiceCardSelector, skipOffstage: false),
      findsNothing,
    );
    expect(
      find.byType(EnergyChoiceCardSelector, skipOffstage: false),
      findsOneWidget,
    );
    // No path block on a note.
    expect(find.text('PATH'), findsNothing);

    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.station, isNull);
    expect(result!.note?.seat, '12');
    expect(result!.note?.delayMinutes, 4);
  });

  testWidgets('deleting the note asks for confirmation first', (tester) async {
    GeologNoteResult? result;
    var closed = false;
    await _pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<GeologNoteResult>(
                MaterialPageRoute(
                  builder: (_) => GeologNotePage(
                    record: _record(note: const GeologNote(seat: '12')),
                  ),
                ),
              );
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Cancelling keeps the page and the note.
    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    expect(
      find.text('Delete the note of this Geolog? The Geolog itself is kept.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(closed, isFalse);
    expect(find.text('Geolog note'), findsOneWidget);

    // Confirming closes the page with the note removed.
    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    expect(result, isNotNull);
    expect(result!.note, isNull);
    expect(result!.station, isNull);
  });

  group('iOS view', () {
    testWidgets('shows the station and its position, and saves the note', (
      tester,
    ) async {
      GeologNoteResult? result;
      var closed = false;
      await _pump(
        tester,
        _opener(_record(note: const GeologNote(seat: '12', delayMinutes: 4)), (
          r,
        ) {
          result = r;
          closed = true;
        }),
        design: DesignLanguage.cupertino,
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Geolog note'), findsOneWidget);
      expect(find.text('Lyon Part-Dieu'), findsWidgets);
      expect(find.text('45.760585, 4.859435'), findsOneWidget);
      expect(find.byTooltip('Delete note'), findsOneWidget);
      expect(find.text('+4'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('geolog-note-save')));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(result?.note?.seat, '12');
      expect(result?.note?.delayMinutes, 4);
    });

    testWidgets('a failed station search is tried again, not kept', (
      tester,
    ) async {
      late _FlakyStations trainlog;
      await _pump(
        tester,
        _opener(_record(), (_) {}),
        design: DesignLanguage.cupertino,
        buildTrainlog: (client) => trainlog = _FlakyStations(client: client),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Offline: nothing found, and the search says so.
      await tester.tap(find.byKey(const ValueKey('geolog-note-station')));
      await tester.pumpAndSettle();
      expect(trainlog.calls, 1);
      expect(find.text('Lyon Jean Macé'), findsNothing);
      expect(find.text('No station found around this position'), findsOneWidget);
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pumpAndSettle();

      // Opened again: the stations are asked for again, and listed without
      // the "none found" line above them.
      await tester.tap(find.byKey(const ValueKey('geolog-note-station')));
      await tester.pumpAndSettle();
      expect(trainlog.calls, 2);
      expect(find.text('Lyon Jean Macé'), findsOneWidget);
      expect(find.text('No station found around this position'), findsNothing);
    });

    testWidgets('✕ closes at once while nothing was changed', (tester) async {
      var closed = false;
      await _pump(
        tester,
        _opener(_record(), (_) => closed = true),
        design: DesignLanguage.cupertino,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
    });

    testWidgets('✕ asks first once the note was changed', (tester) async {
      GeologNoteResult? result;
      var closed = false;
      await _pump(
        tester,
        _opener(_record(), (r) {
          result = r;
          closed = true;
        }),
        design: DesignLanguage.cupertino,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delayed'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('geolog-note-delay')),
        '5',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Discard the changes?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
      expect(find.text('Geolog note'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard changes'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(result, isNull);
    });
  });

  testWidgets('Android: closing with changes asks first', (tester) async {
    var closed = false;
    await _pump(tester, _opener(_record(), (_) => closed = true));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Geolog note'));
    Provider.of<GeologNoteController>(
      context,
      listen: false,
    ).setDelayMinutes(3);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Discard the changes?'), findsOneWidget);
    await tester.tap(find.text('Discard changes'));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
  });
}
