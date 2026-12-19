import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_wizard_cupertino_view.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/details_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/route_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/when_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/ticket_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/material/add_trip_wizard_material_view.dart';
import 'package:trainlog_app/features/trips_add/widgets/wizard_step_indicator.dart';
import 'package:trainlog_app/widgets/trip_form/vehicle_type_grid.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';

late TripFormModel _model;
late AddTripWizardController _controller;

/// Pushes [page] over a blank home, so closing it can be checked.
Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  DesignLanguage design = DesignLanguage.cupertino,
  void Function(TripFormModel model)? prepare,
}) async {
  AppPlatform.debugDesignOverride = design;
  // An iPhone-sized screen, so the grid is not under the bar.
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
    trainlog = TrainlogProvider(client: client);
  });
  _model = TripFormModel()..initState();
  prepare?.call(_model);
  _controller = AddTripWizardController(
    model: _model,
    routingController: TrainlogWebPageController(),
    insertTrip: (_) async {},
  );

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider<TrainlogProvider>.value(value: trainlog),
        ChangeNotifierProvider<TripFormModel>.value(value: _model),
        ChangeNotifierProvider(create: (_) => TripsProvider()),
        ChangeNotifierProvider<AddTripWizardController>.value(
          value: _controller,
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => page)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  group('iOS wizard', () {
    testWidgets('first step: vehicle tiles, no Continue, back nor skip', (
      tester,
    ) async {
      await _pump(tester, const AddTripWizardCupertinoView());

      expect(find.text('How did you travel?'), findsOneWidget);
      expect(find.byKey(const ValueKey('vehicle-tile-bus')), findsOneWidget);
      expect(find.byKey(const ValueKey('add-trip-continue')), findsNothing);
      expect(find.byKey(const ValueKey('add-trip-skip')), findsNothing);
      expect(find.byTooltip('Back'), findsNothing);

      // A tile picks the vehicle and moves on.
      await tester.tap(find.byKey(const ValueKey('vehicle-tile-bus')));
      await tester.pumpAndSettle();
      expect(_model.vehicleType, VehicleType.bus);
      expect(_controller.step, AddTripStep.route);
      expect(find.byKey(const ValueKey('add-trip-continue')), findsOneWidget);
    });

    testWidgets('an optional step: Skip, then Continue once changed', (
      tester,
    ) async {
      await _pump(tester, const AddTripWizardCupertinoView());
      _controller
        ..skip()
        ..skip(); // operator
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-trip-skip')), findsOneWidget);
      expect(find.byKey(const ValueKey('add-trip-continue')), findsNothing);
      _model.setOperators(['SNCF']);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-trip-skip')), findsNothing);
      expect(find.byKey(const ValueKey('add-trip-continue')), findsOneWidget);
    });

    testWidgets('✕ closes at once while nothing was changed', (tester) async {
      await _pump(tester, const AddTripWizardCupertinoView());
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('✕ asks first once the trip was changed', (tester) async {
      await _pump(tester, const AddTripWizardCupertinoView());
      await tester.tap(find.byKey(const ValueKey('vehicle-tile-bus')));
      await tester.pump();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Do you want to exit?'), findsOneWidget);
    });
  });

  group('iOS steps', () {
    testWidgets('details: typed text goes into the trip', (tester) async {
      await _pump(tester, const CupertinoDetailsHost());
      await tester.enterText(find.byType(EditableText).first, 'TGV 6611');
      expect(_model.line, 'TGV 6611');
    });

    testWidgets('ticket: segmented controls set energy and visibility', (
      tester,
    ) async {
      await _pump(tester, const CupertinoTicketHost());
      await tester.tap(find.text('Public'));
      await tester.pumpAndSettle();
      expect(_model.visibility, TripVisibility.public);
      expect(find.byKey(const ValueKey('ticket-price')), findsOneWidget);
    });

    testWidgets('when: a delay typed in minutes goes into the trip', (
      tester,
    ) async {
      await _pump(tester, const _Host(WhenStepCupertino()), prepare: _stations);
      expect(find.text('Departure'), findsOneWidget);
      expect(find.text('Arrival'), findsOneWidget);
      expect(find.byKey(const ValueKey('when-delay-dep')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('when-delayed-dep')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('when-delay-dep')),
          matching: find.byType(EditableText),
        ),
        '+12',
      );
      expect(_model.delayDepartureMinute, 12);
      expect(find.byKey(const ValueKey('when-actual-dep')), findsOneWidget);
    });

    testWidgets('when: a refused Continue shows what is missing in red', (
      tester,
    ) async {
      await _pump(tester, const _Host(WhenStepCupertino()), prepare: _stations);
      expect(find.byKey(const ValueKey('when-missing-arr')), findsNothing);
      _model.validateDate();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('when-missing-arr')), findsOneWidget);
      expect(find.byKey(const ValueKey('when-missing-dep')), findsNothing);
    });

    testWidgets('when: closing the time wheels accepts the time proposed', (
      tester,
    ) async {
      await _pump(tester, const _Host(WhenStepCupertino()), prepare: _stations);
      expect(_model.validateDate(), isFalse);

      // The arrival wheels open on the departure time; closing them by a
      // tap outside, without moving them, takes it.
      await tester.tap(find.byKey(const ValueKey('when-time-arr')));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoDatePicker), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoDatePicker), findsNothing);

      expect(_model.arrivalDate, isNotNull);
      expect(_model.arrivalDate, _model.departureDate);
      expect(_model.validateDate(), isTrue);
    });

    testWidgets('when: closing the duration wheels accepts the duration', (
      tester,
    ) async {
      await _pump(tester, const _Host(WhenStepCupertino()), prepare: _stations);
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('when-duration')));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoTimerPicker), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(_model.durationHourByType(DateType.date), 1);
      expect(_model.durationMinuteByType(DateType.date), 0);
    });

    testWidgets('when: date mode shows the day and the duration', (
      tester,
    ) async {
      await _pump(tester, const _Host(WhenStepCupertino()), prepare: _stations);
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      expect(_model.dateType, DateType.date);
      expect(find.byKey(const ValueKey('when-date-only')), findsOneWidget);
      expect(find.byKey(const ValueKey('when-duration')), findsOneWidget);
    });

    testWidgets('route: a point placed on the map names the departure', (
      tester,
    ) async {
      await _pump(tester, const AddTripWizardCupertinoView());
      _controller.pickVehicleType(VehicleType.train); // to the route step
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('station-row-dep')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Place on the map'));
      await tester.pumpAndSettle();
      final confirm = find.byKey(const ValueKey('map-picker-confirm'));
      expect(confirm, findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('map-picker-name')),
        'Gare',
      );
      await tester.pump();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(_model.departureStationName, 'Gare');
      expect(find.text('Gare'), findsOneWidget);
    });

    testWidgets('route: a station row for each end', (tester) async {
      await _pump(tester, const _Host(RouteStepCupertino()));
      expect(find.byKey(const ValueKey('station-row-dep')), findsOneWidget);
      expect(find.byKey(const ValueKey('station-row-arr')), findsOneWidget);
      expect(find.byKey(const ValueKey('route-swap')), findsOneWidget);
    });
  });

  testWidgets('Android wizard keeps its step indicator', (tester) async {
    await _pump(
      tester,
      const AddTripWizardMaterialView(),
      design: DesignLanguage.material,
    );
    expect(find.byType(WizardStepIndicator), findsOneWidget);
    expect(find.text('How did you travel?'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    await tester.tap(find.byType(VehicleTypeCard).first);
    await tester.pumpAndSettle();
    expect(_controller.step, AddTripStep.route);
    expect(find.text('Continue'), findsOneWidget);
  });
}

void _stations(TripFormModel m) {
  m.setDeparture(
    name: 'Paris Gare de Lyon',
    baseName: 'Paris Gare de Lyon',
    lat: 48.8443,
    long: 2.3744,
    geoMode: false,
    address: '',
  );
  m.setArrival(
    name: 'Lyon Part-Dieu',
    baseName: 'Lyon Part-Dieu',
    lat: 45.7606,
    long: 4.86,
    geoMode: false,
    address: '',
  );
}

class _Host extends StatelessWidget {
  const _Host(this.step);

  final Widget step;

  @override
  Widget build(BuildContext context) => Material(child: step);
}

/// A step alone, as the wizard shows it.
class CupertinoDetailsHost extends StatelessWidget {
  const CupertinoDetailsHost({super.key});

  @override
  Widget build(BuildContext context) =>
      const Material(child: DetailsStepCupertino());
}

class CupertinoTicketHost extends StatelessWidget {
  const CupertinoTicketHost({super.key});

  @override
  Widget build(BuildContext context) =>
      const Material(child: TicketStepCupertino());
}
