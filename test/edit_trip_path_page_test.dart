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
import 'package:trainlog_app/features/trips_edit_copy/cupertino/edit_trip_path_cupertino_view.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_controller.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_page.dart';
import 'package:trainlog_app/features/trips_edit_copy/material/edit_trip_path_material_view.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_routing_page.dart';
import 'fake_trainlog_server.dart';

class _FakeTrainlog extends TrainlogProvider {
  _FakeTrainlog({super.client});

  @override
  Future<List<Cookie>> getCookiesForWebView() =>
      Completer<List<Cookie>>().future;
}

late TripFormModel _model;
late AppLocalizations _loc;
late FakeRoutingPage _page;
late EditTripPathController _controller;

/// A view over a controller whose routing page the test scripts. The
/// controller is made on the first build, once the trip is ready.
Widget _scripted(Widget view) => ChangeNotifierProvider<EditTripPathController>(
  create: (context) {
    _page = FakeRoutingPage();
    return _controller = EditTripPathController(
      form: context.read<TripFormModel>(),
      web: _page,
    );
  },
  child: view,
);

/// The route is read, then redrawn through another town.
Future<void> _redraw(WidgetTester tester) async {
  _page.route = routeVia('Dijon');
  await _controller.refreshRoute();
  _page.route = routeVia('Mâcon');
  await _controller.refreshRoute();
  await _settle(tester);
}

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

  group('Android path editor, route redrawn', () {
    testWidgets('Save shows, keeps the route and closes the page', (
      tester,
    ) async {
      await _open(
        tester,
        DesignLanguage.material,
        _scripted(const EditTripPathMaterialView()),
      );
      expect(find.text(_loc.editPathSaveButton), findsNothing);
      await _redraw(tester);
      expect(
        find.widgetWithText(FilledButton, _loc.editPathSaveButton),
        findsOneWidget,
      );

      await tester.tap(find.text(_loc.editPathSaveButton));
      await _settle(tester);
      expect(_model.editedRoute, isNotNull);
      expect(find.text('open'), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
    });

    testWidgets('a route not ready is said, and the page stays', (
      tester,
    ) async {
      await _open(
        tester,
        DesignLanguage.material,
        _scripted(const EditTripPathMaterialView()),
      );
      await _redraw(tester);
      _page.route = {'ok': false, 'error': 'loading'};
      await tester.tap(find.text(_loc.editPathSaveButton));
      await _settle(tester);
      expect(find.text(_loc.editPathRouteNotReady), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
      expect(_model.editedRoute, isNull);
    });

    testWidgets('back asks first, in a Material dialog', (tester) async {
      await _open(
        tester,
        DesignLanguage.material,
        _scripted(const EditTripPathMaterialView()),
      );
      await _redraw(tester);

      await tester.tap(find.byTooltip('Back'));
      await _settle(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text(_loc.editPathExitDialogTitle), findsOneWidget);
      expect(find.text(_loc.editPathExitDialogContent), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await _settle(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(AppBar), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await _settle(tester);
      await tester.tap(
        find.widgetWithText(TextButton, _loc.editPathExitDialogConfirm),
      );
      await _settle(tester);
      expect(find.text('open'), findsOneWidget);
      expect(_model.editedRoute, isNull);
    });

    testWidgets('the router card: its switch and its help dialog', (
      tester,
    ) async {
      await _open(
        tester,
        DesignLanguage.material,
        _scripted(const EditTripPathMaterialView()),
      );
      await _redraw(tester);
      await tester.tap(find.text(_loc.editPathTabDetails));
      await _settle(tester);
      expect(find.text(_loc.addTripPathUseNewRouter), findsOneWidget);
      expect(find.text('Mâcon'), findsOneWidget);
      expect(find.text(_loc.editPathVia), findsOneWidget);

      await tester.tap(find.byIcon(Icons.help_outline));
      await _settle(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text(_loc.addTripPathHelp), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Close'));
      await _settle(tester);
      expect(find.byType(AlertDialog), findsNothing);

      await tester.tap(find.byType(Switch));
      await _settle(tester);
      expect(_page.calls, ['router:false']);
      expect(_controller.isNewRouter, isFalse);

      // Freehand hides the router choice.
      await tester.tap(find.text(_loc.editPathModeFreehand));
      await _settle(tester);
      expect(_page.calls, ['router:false', 'freehand:true']);
      expect(find.text(_loc.addTripPathUseNewRouter), findsNothing);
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

  group('iOS path editor, route redrawn', () {
    testWidgets('Save keeps the route and closes the page', (tester) async {
      await _open(
        tester,
        DesignLanguage.cupertino,
        _scripted(const EditTripPathCupertinoView()),
      );
      await _redraw(tester);
      await tester.tap(find.byTooltip(_loc.editPathSaveButton));
      await _settle(tester);
      expect(_model.editedRoute, isNotNull);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('back asks first, in the glass alert', (tester) async {
      await _open(
        tester,
        DesignLanguage.cupertino,
        _scripted(const EditTripPathCupertinoView()),
      );
      await _redraw(tester);

      await tester.tap(find.byTooltip('Back'));
      await _settle(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(_loc.editPathExitDialogTitle), findsOneWidget);
      await tester.tap(find.text(_loc.editPathExitDialogConfirm));
      await _settle(tester);
      expect(find.text('open'), findsOneWidget);
      expect(_model.editedRoute, isNull);
    });
  });
}
