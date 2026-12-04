// The Material (Android) station search of a Geolog's note. Written before
// its loading and filtering moved to a controller, to prove Android does
// not change.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/spr/material/geolog_station_search_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';

/// Answers the station search with [answer], once [gate] opens.
class _Stations extends TrainlogProvider {
  _Stations({super.client});

  List<StationCandidate> answer = [];
  bool fail = false;
  Completer<void>? gate;
  final calls = <(double, double, int)>[];

  @override
  Future<List<(String?, String?, VehicleType, double)>>
  findStationsFromCoordinate(
    double lat,
    double long, {
    int distanceLimitMeters = 500,
    bool returnUniqueEvenIfOutOfRange = true,
  }) async {
    calls.add((lat, long, distanceLimitMeters));
    await gate?.future;
    if (fail) throw Exception('offline');
    return List.of(answer);
  }
}

const _threeStations = <StationCandidate>[
  ('Lyon Part-Dieu', 'Boulevard Vivier-Merle', VehicleType.train, 480.0),
  ('Gare Part-Dieu Villette', 'Rue de la Villette', VehicleType.tram, 120.0),
  ('Brotteaux', 'Place Jules Ferry', VehicleType.metro, 950.0),
];

void main() {
  setUp(() => AppPlatform.debugDesignOverride = DesignLanguage.material);
  tearDown(() => AppPlatform.debugDesignOverride = null);

  late _Stations trainlog;
  late SettingsProvider settings;
  final popped = <StationChoice?>[];

  /// Opens the search page from a button; [popped] gets what it pops with.
  Future<void> open(
    WidgetTester t, {
    List<StationCandidate> answer = _threeStations,
    bool fail = false,
    Completer<void>? gate,
    int? radius,
  }) async {
    popped.clear();
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      settings = SettingsProvider();
      await settings.ready;
      if (radius != null) settings.setSprRadius(radius);
      final client = TrainlogHttpClient()
        ..dio.httpClientAdapter = FakeAdapter(fakeServer(signedIn: () => true));
      trainlog = _Stations(client: client)
        ..answer = answer
        ..fail = fail
        ..gate = gate;
    });
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsProvider>.value(value: settings),
          ChangeNotifierProvider<TrainlogProvider>.value(value: trainlog),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  popped.add(
                    await Navigator.of(context).push<StationChoice>(
                      MaterialPageRoute(
                        builder: (_) => const GeologStationSearchPage(
                          lat: 45.760585,
                          long: 4.859435,
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
  }

  /// The station names listed, top to bottom.
  List<String> listed(WidgetTester t) {
    final names = [
      'Lyon Part-Dieu',
      'Gare Part-Dieu Villette',
      'Brotteaux',
    ].where((n) => find.text(n).evaluate().isNotEmpty).toList();
    names.sort(
      (a, b) => t
          .getTopLeft(find.text(a))
          .dy
          .compareTo(t.getTopLeft(find.text(b)).dy),
    );
    return names;
  }

  testWidgets('a spinner, then the stations around, nearest first', (t) async {
    final gate = Completer<void>();
    await open(t, gate: gate);
    expect(find.text('Stations nearby'), findsOneWidget);
    expect(find.text('Search a station'), findsOneWidget);
    expect(find.text('45.760585, 4.859435'), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsOneWidget);
    expect(find.text('Unknown station'), findsOneWidget);
    expect(find.byIcon(Icons.not_listed_location), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete();
    await t.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(listed(t), [
      'Gare Part-Dieu Villette',
      'Lyon Part-Dieu',
      'Brotteaux',
    ]);
    expect(find.text('120 m away'), findsOneWidget);
    expect(find.text('480 m away'), findsOneWidget);
    expect(find.text('950 m away'), findsOneWidget);
    expect(find.byIcon(Icons.train), findsOneWidget);
    expect(find.byType(Divider), findsNWidgets(2));
    // The address is searched, not shown.
    expect(find.text('Rue de la Villette'), findsNothing);
  });

  testWidgets('the search reaches 1000 m at least', (t) async {
    await open(t);
    expect(trainlog.calls, [(45.760585, 4.859435, 1000)]);
  });

  testWidgets('... and further with the Geolog radius setting', (t) async {
    await open(t, radius: 2500);
    expect(trainlog.calls, [(45.760585, 4.859435, 2500)]);
  });

  testWidgets('the field filters by name or address; ✕ clears it', (t) async {
    await open(t);
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.close), findsNothing);

    await t.enterText(find.byType(TextField), ' part-DIEU ');
    await t.pump();
    expect(listed(t), ['Gare Part-Dieu Villette', 'Lyon Part-Dieu']);
    expect(find.byIcon(Icons.close), findsOneWidget);

    // By address.
    await t.enterText(find.byType(TextField), 'jules');
    await t.pump();
    expect(listed(t), ['Brotteaux']);

    await t.enterText(find.byType(TextField), 'nowhere');
    await t.pump();
    expect(listed(t), isEmpty);
    expect(find.text('No station found around this position'), findsOneWidget);

    await t.tap(find.byIcon(Icons.close));
    await t.pump();
    expect(listed(t).length, 3);
    expect(find.byIcon(Icons.close), findsNothing);
    // Asked once, however the field changes.
    expect(trainlog.calls.length, 1);
  });

  testWidgets('no station around: the page says so', (t) async {
    await open(t, answer: const []);
    await t.pumpAndSettle();
    expect(find.text('No station found around this position'), findsOneWidget);
    expect(find.text('Error while fetching the stations'), findsNothing);
  });

  testWidgets('a failed search says so', (t) async {
    await open(t, fail: true);
    await t.pumpAndSettle();
    expect(find.text('Error while fetching the stations'), findsOneWidget);
    expect(find.text('No station found around this position'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a tap on a station pops with it', (t) async {
    await open(t);
    await t.pumpAndSettle();
    await t.tap(find.text('Brotteaux'));
    await t.pumpAndSettle();
    expect(popped, [('Brotteaux', 'Place Jules Ferry', VehicleType.metro)]);
  });

  testWidgets('"Unknown station" pops with no station', (t) async {
    await open(t);
    await t.pumpAndSettle();
    await t.tap(find.text('Unknown station'));
    await t.pumpAndSettle();
    expect(popped, [(null, null, VehicleType.unknown)]);
  });

  testWidgets('each opening asks for the stations again', (t) async {
    await open(t);
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    expect(popped, [null]);

    await t.tap(find.text('open'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(trainlog.calls.length, 2);
  });
}
