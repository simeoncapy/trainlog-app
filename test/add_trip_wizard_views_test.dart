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
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_wizard_cupertino_view.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/details_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/ticket_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/material/add_trip_wizard_material_view.dart';
import 'package:trainlog_app/features/trips_add/widgets/wizard_step_indicator.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';

late TripFormModel _model;
late AddTripWizardController _controller;

/// Pushes [page] over a blank home, so closing it can be checked.
Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  DesignLanguage design = DesignLanguage.cupertino,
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
    testWidgets('first step: vehicle tiles, Continue, no back nor skip', (
      tester,
    ) async {
      await _pump(tester, const AddTripWizardCupertinoView());

      expect(find.text('How did you travel?'), findsOneWidget);
      expect(find.byKey(const ValueKey('vehicle-tile-bus')), findsOneWidget);
      expect(find.byKey(const ValueKey('add-trip-continue')), findsOneWidget);
      expect(find.byKey(const ValueKey('add-trip-skip')), findsNothing);
      expect(find.byTooltip('Back'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('vehicle-tile-bus')));
      await tester.pump();
      expect(_model.vehicleType, VehicleType.bus);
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
  });

  testWidgets('Android wizard keeps its step indicator', (tester) async {
    await _pump(
      tester,
      const AddTripWizardMaterialView(),
      design: DesignLanguage.material,
    );
    expect(find.byType(WizardStepIndicator), findsOneWidget);
    expect(find.text('How did you travel?'), findsOneWidget);
  });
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
