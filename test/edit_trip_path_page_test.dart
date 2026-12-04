// The path editor of the edit / duplicate form, in both designs. The
// routing web view has no platform in a test: the session cookies it waits
// for never come, so the router page keeps its spinner.
import 'dart:async';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/app/app_globals.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/trips_add/widgets/route_itinerary_card.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';

class _FakeTrainlog extends TrainlogProvider {
  _FakeTrainlog({super.client});

  @override
  Future<List<Cookie>> getCookiesForWebView() =>
      Completer<List<Cookie>>().future;
}

late TripFormModel _model;
late AppLocalizations _loc;

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

/// Opens [page] over a blank home, so leaving it can be checked.
Future<void> _open(
  WidgetTester tester,
  DesignLanguage design,
  Widget page, {
  VehicleType vehicle = VehicleType.train,
}) async {
  AppPlatform.debugDesignOverride = design;
  tester.view.physicalSize = const Size(1290, 2796);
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
    trainlog = _FakeTrainlog(client: client);
  });
  _model = TripFormModel()
    ..vehicleType = vehicle
    ..setDeparture(
      name: 'Paris Gare de Lyon',
      baseName: 'Paris Gare de Lyon',
      lat: 48.8443,
      long: 2.3744,
      geoMode: false,
      address: '',
    )
    ..setArrival(
      name: 'Lyon Part-Dieu',
      baseName: 'Lyon Part-Dieu',
      lat: 45.7606,
      long: 4.86,
      geoMode: false,
      address: '',
    )
    ..initState();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider<TrainlogProvider>.value(value: trainlog),
        ChangeNotifierProvider<TripFormModel>.value(value: _model),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<bool>(builder: (_) => page)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  _loc = AppLocalizations.of(tester.element(find.text('open')))!;
  await tester.tap(find.text('open'));
  await _settle(tester);
}

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  group('Android path editor', () {
    testWidgets('Map and Details tabs in the app bar, no Save yet', (
      tester,
    ) async {
      await _open(tester, DesignLanguage.material, const EditTripPathPage());
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text(_loc.editPathTabMap), findsOneWidget);
      expect(find.text(_loc.editPathTabDetails), findsOneWidget);
      expect(find.text(_loc.editPathSaveButton), findsNothing);
      // The details are built, but behind the map.
      expect(find.byType(RouteItineraryCard).hitTestable(), findsNothing);

      await tester.tap(find.text(_loc.editPathTabDetails));
      await _settle(tester);
      expect(find.byType(RouteItineraryCard).hitTestable(), findsOneWidget);
      expect(find.text('Paris Gare de Lyon'), findsOneWidget);
      expect(find.text('Lyon Part-Dieu'), findsOneWidget);
      expect(find.text(_loc.editPathModeRouter), findsOneWidget);
      expect(find.text(_loc.editPathModeFreehand), findsOneWidget);
      // The router is not known before the page has answered.
      expect(find.text(_loc.addTripPathUseNewRouter), findsNothing);
    });

    testWidgets('no drawing mode for a flight', (tester) async {
      await _open(
        tester,
        DesignLanguage.material,
        const EditTripPathPage(),
        vehicle: VehicleType.plane,
      );
      expect(
        find.text(_loc.editPathModeFreehand, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byType(RouteItineraryCard, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('back leaves at once while nothing changed', (tester) async {
      await _open(tester, DesignLanguage.material, const EditTripPathPage());
      await tester.tap(find.byTooltip('Back'));
      await _settle(tester);
      expect(find.text('open'), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
    });
  });

  group('iOS path editor', () {
    testWidgets('title, Map / Details and Save as glass buttons', (
      tester,
    ) async {
      await _open(tester, DesignLanguage.cupertino, const EditTripPathPage());
      expect(find.byType(AppBar), findsNothing);
      expect(find.text(_loc.editPathTitle), findsOneWidget);
      expect(find.bySemanticsLabel(_loc.editPathTabMap), findsOneWidget);
      expect(find.bySemanticsLabel(_loc.editPathTabDetails), findsOneWidget);
      expect(find.byTooltip(_loc.editPathSaveButton), findsOneWidget);
      expect(find.byType(RouteItineraryCard).hitTestable(), findsNothing);

      await tester.tap(find.bySemanticsLabel(_loc.editPathTabDetails));
      await _settle(tester);
      expect(find.byType(RouteItineraryCard).hitTestable(), findsOneWidget);
      expect(find.text(_loc.editPathModeFreehand), findsOneWidget);

      // Save does nothing while the route is as it was.
      await tester.tap(find.byTooltip(_loc.editPathSaveButton));
      await _settle(tester);
      expect(find.text(_loc.editPathTitle), findsOneWidget);
      expect(_model.editedRoute, isNull);
    });
  });
}
