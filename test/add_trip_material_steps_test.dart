// The Material (Android) steps of the "Add Trip" wizard: what they show
// and what they write into the trip. Written before the steps were wired
// to the shared step controllers, to prove Android did not change.
import 'dart:async';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/app/app_globals.dart';
import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/settings/settings_controller.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/material/steps/add_trip_check_route_step.dart';
import 'package:trainlog_app/features/trips_add/material/steps/add_trip_operator_step.dart';
import 'package:trainlog_app/features/trips_add/material/steps/add_trip_route_step.dart';
import 'package:trainlog_app/features/trips_add/material/steps/add_trip_ticket_step.dart';
import 'package:trainlog_app/features/trips_add/material/steps/add_trip_when_step.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';

/// A provider whose station search and account settings are scripted.
class _FakeTrainlog extends TrainlogProvider {
  _FakeTrainlog({super.client});

  final List<String> stationQueries = [];
  Map<String, String> accountSettings = const {};

  @override
  Future<List<StationInfo>> fetchStations(
    String query,
    VehicleType type,
  ) async {
    stationQueries.add(query);
    return [
      ('Paris Gare de Lyon', 'Paris Gare de Lyon (FR)', const LatLng(48.8443, 2.3744), 'Place Louis-Armand', false),
      ('My stop', 'My stop', const LatLng(1, 2), '', true),
    ];
  }

  @override
  Future<Map<String, String>> fetchAccountSettings() async => accountSettings;

  /// Never answers, so the routing web view (which has no platform in a
  /// test) is never built: the router page keeps its spinner.
  @override
  Future<List<Cookie>> getCookiesForWebView() => Completer<List<Cookie>>().future;

  @override
  List<String> getClosestOperators(String query, {int limit = 10}) =>
      ['SNCF', 'SBB'].where((o) => o.toLowerCase().contains(query.toLowerCase())).take(limit).toList();
}

late TripFormModel _model;
late _FakeTrainlog _trainlog;
late SettingsProvider _settings;
late AppLocalizations _loc;
late BuildContext _context;

Future<void> _pump(
  WidgetTester tester,
  Widget step, {
  void Function(TripFormModel model)? prepare,
  Map<String, String> accountSettings = const {},
  bool settle = true,
}) async {
  AppPlatform.debugDesignOverride = DesignLanguage.material;
  // Wide enough for the test font in the tab bars.
  tester.view.physicalSize = const Size(1500, 2700);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    _settings = SettingsProvider();
    await _settings.ready;
    final client = TrainlogHttpClient()
      ..dio.httpClientAdapter = FakeAdapter(fakeServer(signedIn: () => true));
    _trainlog = _FakeTrainlog(client: client)..accountSettings = accountSettings;
  });
  _model = TripFormModel()..initState();
  prepare?.call(_model);
  _model.initState();
  final wizard = AddTripWizardController(
    model: _model,
    routingController: TrainlogWebPageController(),
    insertTrip: (_) async {},
  );

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: _settings),
        ChangeNotifierProvider<TrainlogProvider>.value(value: _trainlog),
        ChangeNotifierProvider<TripFormModel>.value(value: _model),
        ChangeNotifierProvider(create: (_) => TripsProvider()),
        ChangeNotifierProvider<AddTripWizardController>.value(value: wizard),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SafeArea(child: step)),
      ),
    ),
  );
  settle ? await tester.pumpAndSettle() : await tester.pump();
  _context = tester.element(find.byWidget(step));
  _loc = AppLocalizations.of(_context)!;
}

void _stations(TripFormModel m) {
  m.setDeparture(
    name: 'Paris Gare de Lyon',
    baseName: 'Paris Gare de Lyon',
    lat: 48.8443,
    long: 2.3744,
    geoMode: false,
    address: 'Place Louis-Armand',
  );
  m.setArrival(
    name: 'Lyon Part-Dieu',
    baseName: 'Lyon Part-Dieu',
    lat: 45.7606,
    long: 4.86,
    geoMode: false,
    address: 'Boulevard Vivier-Merle',
  );
}

/// Both ends in Paris time: 1 March 2026, 10:00 to 12:30.
void _timedTrip(TripFormModel m) {
  _stations(m);
  m.setDepartureDateTime(
    DateTime(2026, 3, 1),
    const TimeOfDay(hour: 10, minute: 0),
    'Europe/Paris',
  );
  m.setArrivalDateTime(
    DateTime(2026, 3, 1),
    const TimeOfDay(hour: 12, minute: 30),
    'Europe/Paris',
  );
}

String _day(DateTime d) => formatDateTime(_context, d, hasTime: false);

Future<void> _pickDay(WidgetTester tester, Finder field, int day) async {
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(DatePickerDialog),
      matching: find.text('$day'),
    ),
  );
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Finder _tab(String label, {int at = 0}) => find.text(label).at(at);

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  group('Android when step', () {
    testWidgets('opens on a departure filled from now, arrival empty', (
      tester,
    ) async {
      final before = DateTime.now();
      await _pump(tester, const AddTripWhenStep(), prepare: _stations);

      expect(find.text(_loc.addTripWhenTitle), findsOneWidget);
      expect(find.text(_loc.timezoneInformation), findsOneWidget);
      expect(
        find.text('${_loc.addTripTimezoneLabel} Europe/Paris'),
        findsNWidgets(2),
      );
      // Today as the departure day only: the arrival day is not offered.
      expect(
        find.text(_day(DateTime(before.year, before.month, before.day))),
        findsOneWidget,
      );
      expect(_model.departureDate, isNotNull);
      expect(_model.arrivalDate, isNull);
      expect(_model.hasBeenChanged, isFalse);
      // The departure shown counts; only the arrival is missing.
      expect(_model.hasDepartureDateTime, (depDate: true, depTime: true));
      expect(_model.validateDate(), isFalse);
    });

    testWidgets('the arrival day follows the first departure day only', (
      tester,
    ) async {
      await _pump(tester, const AddTripWhenStep(), prepare: _stations);
      final now = DateTime.now();
      final departureField = find.byIcon(Icons.calendar_today).first;

      await _pickDay(tester, departureField, 15);
      expect(find.text(_day(DateTime(now.year, now.month, 15))), findsNWidgets(2));
      expect(_model.hasArrivalDateTime, (arrDate: true, arrTime: false));

      // Once the arrival has a day, another departure day leaves it.
      await _pickDay(tester, departureField, 20);
      expect(find.text(_day(DateTime(now.year, now.month, 20))), findsOneWidget);
      expect(find.text(_day(DateTime(now.year, now.month, 15))), findsOneWidget);
    });

    testWidgets('an arrival day picked first is kept', (tester) async {
      await _pump(tester, const AddTripWhenStep(), prepare: _stations);
      final now = DateTime.now();

      await _pickDay(tester, find.byIcon(Icons.calendar_today).at(1), 20);
      await _pickDay(tester, find.byIcon(Icons.calendar_today).first, 15);
      expect(find.text(_day(DateTime(now.year, now.month, 20))), findsOneWidget);
      expect(find.text(_day(DateTime(now.year, now.month, 15))), findsOneWidget);
    });

    testWidgets('a trip with times shows them and its duration', (
      tester,
    ) async {
      await _pump(tester, const AddTripWhenStep(), prepare: _timedTrip);

      expect(find.text(_day(DateTime(2026, 3, 1))), findsNWidgets(2));
      expect(
        find.text(const TimeOfDay(hour: 10, minute: 0).format(_context)),
        findsOneWidget,
      );
      expect(
        find.text(const TimeOfDay(hour: 12, minute: 30).format(_context)),
        findsOneWidget,
      );
      expect(
        find.text(
          _loc.addTripDurationSummary(
            formatDurationFixed(const Duration(hours: 2, minutes: 30)),
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(_loc.addTripDepartureAfterArrival), findsNothing);
    });

    testWidgets('a delay in minutes goes into the trip and the duration', (
      tester,
    ) async {
      await _pump(tester, const AddTripWhenStep(), prepare: _timedTrip);
      expect(find.text(_loc.addTripDelayHelper), findsNothing);

      // Arrival: delayed by 15 minutes.
      await tester.tap(_tab(_loc.addTripDelayed, at: 1));
      await tester.pumpAndSettle();
      expect(find.text(_loc.addTripDelayHelper), findsOneWidget);
      // Before a delay is typed, the actual time previews the scheduled one.
      expect(
        find.text(formatDateTime(_context, DateTime(2026, 3, 1, 12, 30), timeOnly: true)),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextFormField), '15');
      await tester.pumpAndSettle();

      expect(_model.delayArrivalMinute, 15);
      expect(_model.delayArrivalMinuteMode, isTrue);
      expect(
        find.text(formatDateTime(_context, DateTime(2026, 3, 1, 12, 45), timeOnly: true)),
        findsOneWidget,
      );
      expect(
        find.text(
          _loc.addTripDurationSummaryScheduled(
            formatDurationFixed(const Duration(hours: 2, minutes: 45)),
            formatDurationFixed(const Duration(hours: 2, minutes: 30)),
          ),
        ),
        findsOneWidget,
      );

      // Back on time: the delay is dropped, and the field comes back empty.
      await tester.tap(_tab(_loc.addTripOnTime, at: 1));
      await tester.pumpAndSettle();
      expect(_model.delayArrivalMinute, isNull);
      expect(find.byType(TextFormField), findsNothing);
      await tester.tap(_tab(_loc.addTripDelayed, at: 1));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
        '',
      );
    });

    testWidgets('the actual time sets the delay, past midnight too', (
      tester,
    ) async {
      await _pump(tester, const AddTripWhenStep(), prepare: _timedTrip);
      await tester.tap(_tab(_loc.addTripDelayed));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '10');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.access_time));
      await tester.pumpAndSettle();
      expect(find.text(_loc.addTripRealTime), findsOneWidget);
      expect(find.text(_loc.addTripResetToScheduled), findsOneWidget);
      await tester.tap(find.byTooltip('Next day'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_loc.setBtnLabel));
      await tester.pumpAndSettle();

      expect(_model.delayDepartureMinute, 1450);
      expect(_model.delayDepartureMinuteMode, isFalse);
      expect(_model.delayDepartureTime, DateTime(2026, 3, 2, 10, 10));
      expect(
        tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
        '+1450',
      );
      expect(find.text('${_loc.daySingleCharacter}+1'), findsOneWidget);
    });

    testWidgets('the actual time asks for the scheduled time first', (
      tester,
    ) async {
      await _pump(tester, const AddTripWhenStep(), prepare: _stations);
      await tester.tap(_tab(_loc.addTripDelayed, at: 1));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.access_time));
      await tester.pump();
      expect(find.text(_loc.addTripSelectScheduledTimeFirst), findsOneWidget);
      expect(find.text(_loc.addTripRealTime), findsNothing);
    });

    testWidgets('a delay kept in the trip is shown again', (tester) async {
      await _pump(
        tester,
        const AddTripWhenStep(),
        prepare: (m) {
          _timedTrip(m);
          m.setDepartureDelay(true, null, -3);
        },
      );
      expect(
        tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
        '-3',
      );
      expect(
        find.text(formatDateTime(_context, DateTime(2026, 3, 1, 9, 57), timeOnly: true)),
        findsOneWidget,
      );
    });

    testWidgets('date mode: today by default, held by the trip', (
      tester,
    ) async {
      await _pump(tester, const AddTripWhenStep(), prepare: _stations);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      await tester.tap(_tab(_loc.addTripDateTypeDate));
      await tester.pumpAndSettle();
      expect(_model.dateType, DateType.date);
      expect(_model.departureDayDateOnly, today);
      expect(find.text(_day(today)), findsOneWidget);
      expect(find.text(_loc.addTripDateOnlyHelper), findsOneWidget);
      expect(find.text(_loc.addTripDurationNotSet), findsOneWidget);
      expect(_model.validateDate(), isTrue);

      await _pickDay(tester, find.byIcon(Icons.calendar_today), 15);
      expect(_model.departureDayDateOnly, DateTime(now.year, now.month, 15));
      expect(find.text(_day(DateTime(now.year, now.month, 15))), findsOneWidget);
    });

    testWidgets('the optional duration is typed in a dialog', (tester) async {
      await _pump(
        tester,
        const AddTripWhenStep(),
        prepare: (m) {
          _stations(m);
          m.dateType = DateType.date;
        },
      );
      // The step opens in the trip's mode.
      expect(find.text(_loc.addTripDateOnlyHelper), findsOneWidget);

      await tester.tap(find.text(_loc.addTripDurationNotSet));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '2');
      await tester.enterText(find.byType(TextFormField).last, '30');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(_model.durationHourByType(DateType.date), 2);
      expect(_model.durationMinuteByType(DateType.date), 30);
      expect(
        find.text(formatDurationFixed(const Duration(hours: 2, minutes: 30))),
        findsOneWidget,
      );

      // Cancel leaves it.
      await tester.tap(
        find.text(formatDurationFixed(const Duration(hours: 2, minutes: 30))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(_model.durationHourByType(DateType.date), 2);
    });

    testWidgets('unknown mode: past or future, and a duration', (
      tester,
    ) async {
      await _pump(tester, const AddTripWhenStep(), prepare: _stations);
      await tester.tap(_tab(_loc.addTripDateTypeUnknown));
      await tester.pumpAndSettle();
      expect(_model.dateType, DateType.unknown);
      expect(find.text(_loc.addTripRoughlyWhen.toUpperCase()), findsOneWidget);
      expect(_model.isPast, isTrue);

      await tester.tap(find.text(_loc.addTripFuture));
      await tester.pumpAndSettle();
      expect(_model.isPast, isFalse);
      expect(find.text(_loc.addTripDurationNotSet), findsOneWidget);
    });
  });

  group('Android operator step', () {
    testWidgets('lists the operators picked; ✕ removes one', (tester) async {
      await _pump(
        tester,
        const AddTripOperatorStep(),
        prepare: (m) => m.setOperators(['SNCF', 'Custom rail']),
      );
      expect(find.text(_loc.addTripOperatorTitle), findsOneWidget);
      expect(find.text(_loc.addTripOperatorHint), findsOneWidget);
      expect(find.text('SNCF'), findsOneWidget);
      expect(find.text('Custom rail'), findsOneWidget);
      expect(find.text(_loc.addTripSuggestedOperators.toUpperCase()), findsNothing);

      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();
      expect(_model.selectedOperators, ['Custom rail']);
      expect(find.text('SNCF'), findsNothing);
    });

    testWidgets('the search waits for a pause in typing; picking closes the keyboard', (
      tester,
    ) async {
      await _pump(tester, const AddTripOperatorStep());
      await tester.tap(find.byType(TextFormField));
      await tester.pump();
      await tester.pump();

      await tester.enterText(find.byType(TextField).last, 'sn');
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('SNCF'), findsNothing); // still typing
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('SNCF'), findsOneWidget);

      final input = tester.testTextInput;
      expect(input.isVisible, isTrue);
      await tester.tap(find.text('SNCF'));
      await tester.pumpAndSettle();
      expect(_model.selectedOperators, ['SNCF']);
      expect(input.isVisible, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the search adds a known or a custom operator', (
      tester,
    ) async {
      await _pump(tester, const AddTripOperatorStep());
      expect(find.byIcon(Icons.close), findsNothing);

      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'sn');
      await tester.pumpAndSettle();
      await tester.tap(find.text('SNCF'));
      await tester.pumpAndSettle();
      expect(_model.selectedOperators, ['SNCF']);
      expect(_model.operatorHasError, isFalse);

      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, ' My line ');
      await tester.pumpAndSettle();
      await tester.tap(find.text(_loc.addTripAddCustomOperator));
      await tester.pumpAndSettle();
      expect(_model.selectedOperators, ['SNCF', 'My line']);

      // The same operator is not added twice.
      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'sncf');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(_model.selectedOperators, ['SNCF', 'My line']);
    });
  });

  group('Android route step', () {
    testWidgets('shows the stations of the trip; swap exchanges them', (
      tester,
    ) async {
      await _pump(tester, const AddTripRouteStep(), prepare: _stations);
      expect(find.text(_loc.addTripRouteTitle), findsOneWidget);
      expect(find.text(_loc.addTripModeByName), findsNWidgets(2));
      expect(find.text(_loc.addTripModeManual), findsNWidgets(2));
      expect(find.text('Place Louis-Armand'), findsOneWidget);

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Paris Gare de Lyon'), lessThan(top('Lyon Part-Dieu')));

      await tester.tap(find.byTooltip(_loc.addTripSwapTooltip));
      await tester.pumpAndSettle();
      expect(_model.departureStationName, 'Lyon Part-Dieu');
      expect(top('Lyon Part-Dieu'), lessThan(top('Paris Gare de Lyon')));
      expect(top('Boulevard Vivier-Merle'), lessThan(top('Place Louis-Armand')));
    });

    testWidgets('an empty end shows the search hint and no address', (
      tester,
    ) async {
      await _pump(tester, const AddTripRouteStep());
      expect(find.text(_loc.searchStationHint('train')), findsNWidgets(2));
      expect(find.text(_loc.typeStationAddress('train')), findsNWidgets(2));
      expect(_model.hasBeenChanged, isFalse);
    });

    testWidgets('the search waits for a pause, then a tap picks a station', (
      tester,
    ) async {
      await _pump(tester, const AddTripRouteStep());

      await tester.tap(find.text(_loc.searchStationHint('train')).first);
      await tester.pumpAndSettle();
      final field = find.byType(TextField).last;
      await tester.enterText(field, 'Par');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(field, 'Pari');
      await tester.pump(const Duration(milliseconds: 399));
      expect(_trainlog.stationQueries, isEmpty);
      await tester.pump(const Duration(milliseconds: 2));
      await tester.pumpAndSettle();
      expect(_trainlog.stationQueries, ['Pari']);
      expect(find.text('Paris Gare de Lyon (FR)'), findsOneWidget);
      // A station of the user's own is marked as such.
      expect(find.text(_loc.manual), findsOneWidget);

      await tester.tap(find.text('Paris Gare de Lyon (FR)'));
      await tester.pumpAndSettle();
      expect(_model.departureStationName, 'Paris Gare de Lyon (FR)');
      expect(_model.departureStationBaseName, 'Paris Gare de Lyon');
      expect(_model.departureLat, 48.8443);
      expect(_model.departureLong, 2.3744);
      expect(_model.departureAddress, 'Place Louis-Armand');
      expect(_model.departureGeoMode, isFalse);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Paris Gare de Lyon (FR)'), findsOneWidget);
      expect(find.text('Place Louis-Armand'), findsOneWidget);
    });

    testWidgets('a station of the user reads "manual" as its address', (
      tester,
    ) async {
      await _pump(tester, const AddTripRouteStep());
      await tester.tap(find.text(_loc.searchStationHint('train')).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'My');
      await tester.pump(const Duration(milliseconds: 401));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My stop'));
      await tester.pumpAndSettle();
      expect(_model.arrivalStationName, 'My stop');
      expect(_model.arrivalAddress, _loc.manual);
      expect(_model.arrivalLat, 1);
    });

    testWidgets('manual mode: a name and coordinates typed by hand', (
      tester,
    ) async {
      await _pump(tester, const AddTripRouteStep(), prepare: _stations);

      await tester.tap(_tab(_loc.addTripModeManual));
      await tester.pumpAndSettle();
      expect(_model.departureGeoMode, isTrue);
      expect(_model.departureStationName, '');
      expect(_model.departureLat, 0);
      expect(_model.departureLong, 0);
      expect(_model.departureAddress, '');
      expect(find.text(_loc.addTripMapUsageHelper), findsOneWidget);
      expect(find.text(_loc.manualNameStation('train')), findsOneWidget);

      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(3));
      await tester.enterText(fields.at(0), 'Halt');
      await tester.enterText(fields.at(1), '46.5');
      await tester.enterText(fields.at(2), '6.25');
      await tester.pumpAndSettle();
      expect(_model.departureStationName, 'Halt');
      expect(_model.departureStationBaseName, 'Halt');
      expect(_model.departureLat, 46.5);
      expect(_model.departureLong, 6.25);
      // What was typed stays as typed.
      expect(
        tester.widget<TextFormField>(fields.at(1)).controller!.text,
        '46.5',
      );

      // Back by name: the station picked before is still there.
      await tester.tap(_tab(_loc.addTripModeByName));
      await tester.pumpAndSettle();
      expect(_model.departureGeoMode, isFalse);
      expect(_model.departureStationName, 'Paris Gare de Lyon');
      expect(_model.departureLat, 48.8443);
      expect(_model.departureAddress, 'Place Louis-Armand');

      // And the point placed by hand too.
      await tester.tap(_tab(_loc.addTripModeManual));
      await tester.pumpAndSettle();
      expect(_model.departureStationName, 'Halt');
      expect(_model.departureLat, 46.5);
    });

    testWidgets('stations cleared from elsewhere empty the fields', (
      tester,
    ) async {
      await _pump(tester, const AddTripRouteStep(), prepare: _stations);
      // What picking another kind of vehicle does.
      _model.setDeparture(
        name: null,
        lat: null,
        long: null,
        address: null,
        geoMode: false,
      );
      await tester.pumpAndSettle();
      expect(find.text('Paris Gare de Lyon'), findsNothing);
      expect(find.text(_loc.searchStationHint('train')), findsOneWidget);
      expect(find.text('Lyon Part-Dieu'), findsOneWidget);
    });

    testWidgets('emptying the search clears what it found', (tester) async {
      await _pump(tester, const AddTripRouteStep());
      await tester.tap(find.text(_loc.searchStationHint('train')).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Pari');
      // No spinner while the search waits for the typing to pause.
      await tester.pump(const Duration(milliseconds: 399));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pump(const Duration(milliseconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('My stop'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, '');
      await tester.pump(const Duration(milliseconds: 401));
      expect(find.text('My stop'), findsNothing);
      expect(_trainlog.stationQueries, ['Pari']);
    });

    testWidgets('a refused Continue outlines the end without a station', (
      tester,
    ) async {
      await _pump(tester, const AddTripRouteStep());
      _model.validateBasics();
      await tester.pumpAndSettle();
      expect(_model.highlightDepartureErrors, isTrue);

      await tester.tap(_tab(_loc.addTripModeManual));
      await tester.pumpAndSettle();
      expect(_model.highlightDepartureErrors, isFalse);
    });
  });

  group('Android check route step', () {
    testWidgets('router choice for a train, summary of the trip', (
      tester,
    ) async {
      final errors = <bool>[];
      await _pump(
        tester,
        AddTripCheckRouteStep(
          routingController: TrainlogWebPageController(),
          onRoutingError: errors.add,
        ),
        settle: false,
        prepare: (m) {
          _timedTrip(m);
          m.setOperators(['SNCF']);
          m.price = 12.5;
          m.initCurrencyCode('EUR');
        },
      );
      expect(find.text(_loc.addTripCheckRouteTitle), findsOneWidget);
      expect(find.text(_loc.addTripPathUseNewRouter), findsOneWidget);
      expect(find.text('Paris Gare de Lyon'), findsOneWidget);
      expect(find.text('SNCF'), findsOneWidget);
      // The theoretical duration comes from the times of the trip.
      expect(
        find.text(formatDurationFixed(const Duration(hours: 2, minutes: 30))),
        findsOneWidget,
      );

      // The help is a dialog closed by its button.
      await tester.tap(find.byIcon(Icons.help_outline));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text(_loc.helpTitle), findsOneWidget);
      expect(find.text(_loc.addTripPathHelp), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(AlertDialog), findsNothing);

      // Another router: the wizard is told the error is gone.
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(errors, [false]);
    });

    testWidgets('no router choice for a bus', (tester) async {
      await _pump(
        tester,
        AddTripCheckRouteStep(routingController: TrainlogWebPageController()),
        settle: false,
        prepare: (m) {
          _stations(m);
          m.vehicleType = VehicleType.bus;
        },
      );
      expect(find.text(_loc.addTripPathUseNewRouter), findsNothing);
      expect(find.text(_loc.addTripDurationNotSet), findsOneWidget);
    });
  });

  group('Android ticket step', () {
    testWidgets('defaults: the currency of the settings, the visibility of '
        'the account, without editing the trip', (tester) async {
      await _pump(
        tester,
        const AddTripTicketStep(),
        accountSettings: {SettingsController.accountSettingsKeyVisibility: '2'},
      );
      expect(find.text(_loc.addTripTicketExtrasTitle), findsOneWidget);
      expect(_model.currencyCode, _settings.currency);
      expect(find.text(_settings.currency), findsOneWidget);
      expect(_model.tripVisibility, TripVisibility.public);
      expect(_model.hasBeenChanged, isFalse);
    });

    testWidgets('the visibility is private without an account setting', (
      tester,
    ) async {
      await _pump(tester, const AddTripTicketStep());
      expect(_model.tripVisibility, TripVisibility.private);
    });

    testWidgets('a trip keeps its own currency and visibility', (
      tester,
    ) async {
      await _pump(
        tester,
        const AddTripTicketStep(),
        prepare: (m) {
          m.initCurrencyCode('CHF');
          m.setVisibility(TripVisibility.friends, init: true);
        },
        accountSettings: {SettingsController.accountSettingsKeyVisibility: '2'},
      );
      expect(_model.currencyCode, 'CHF');
      expect(find.text('CHF'), findsOneWidget);
      expect(_model.tripVisibility, TripVisibility.friends);
    });

    testWidgets('the price accepts a comma; today sets the purchase date', (
      tester,
    ) async {
      await _pump(tester, const AddTripTicketStep());
      await tester.enterText(find.byType(TextFormField), '12,5');
      await tester.pumpAndSettle();
      expect(_model.price, 12.5);
      await tester.enterText(find.byType(TextFormField), '');
      await tester.pumpAndSettle();
      expect(_model.price, isNull);

      expect(find.text(_loc.addTripDurationNotSet), findsOneWidget);
      await tester.tap(find.text(_loc.addTripTodayButton));
      await tester.pumpAndSettle();
      final now = DateTime.now();
      expect(_model.purchaseDate, DateTime(now.year, now.month, now.day));
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(_model.purchaseDate, isNull);
    });
  });
}
