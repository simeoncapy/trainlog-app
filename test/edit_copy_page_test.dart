import 'dart:async';
import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/core/services/api/trips_api.dart';
import 'package:trainlog_app/core/services/trip_edit_copy_service.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/when_step_cupertino.dart';
import 'package:trainlog_app/features/trips_edit_copy/cupertino/edit_copy_cupertino_view.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_copy_controller.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_page.dart';
import 'package:trainlog_app/features/trips_edit_copy/material/edit_copy_material_view.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/discard_changes_scope.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/primary_action_button.dart';

import 'fake_trainlog_server.dart';

/// The edit/copy endpoint's context for trip 7, Shinjuku → Kawaguchiko by
/// bus, as edit_copy_trip renders it.
Map<String, dynamic> _context({required bool copy}) => {
  'tripId': '7',
  'username': 'alice',
  'origin': 'Shinjuku',
  'destination': 'Kawaguchiko',
  'start_datetime': '2026-10-23 13:05:00',
  'end_datetime': '2026-10-23 15:15:00',
  'precision': 'precise',
  'tripType': 'bus',
  'tripDepartureDelay': copy ? '' : 5,
  'tripArrivalDelay': copy ? '' : 10,
  'operator': 'Fujikyu',
  'wplist': [
    [35.69, 139.70],
    [35.50, 138.76],
  ],
  'trip': {
    'utc_start_datetime': '2026-10-23 04:05:00',
    'utc_end_datetime': '2026-10-23 06:15:00',
  },
};

/// A fake Trainlog answering the edit page's calls, recording them.
class _Server {
  final requests = <RequestOptions>[];

  Handler get handler => (options) {
    requests.add(options);
    final path = options.path;
    if (path == '/u/alice/patchTrip') {
      return jsonBody(
        jsonEncode({
          'trip_id': 7,
          'patched': (options.data as Map).keys
              .where((k) => k != 'trip_id' && k != 'copy')
              .toList(),
          'ignored': [],
        }),
      );
    }
    if (path.startsWith('/u/alice/edit/')) {
      return jsonBody(jsonEncode(_context(copy: false)));
    }
    if (path.startsWith('/u/alice/copy/')) {
      return jsonBody(jsonEncode(_context(copy: true)));
    }
    return ResponseBody.fromString('', 404);
  };

  Iterable<String> get paths => requests.map((r) => r.path);
}

EditCopyController _controller(_Server server, EditCopy mode) {
  final client = TrainlogHttpClient()
    ..dio.httpClientAdapter = FakeAdapter(server.handler);
  return EditCopyController(
    tripId: 7,
    mode: mode,
    username: 'alice',
    service: TripEditCopyService(api: TripsApi(client), trips: TripsProvider()),
  );
}

/// A Trainlog whose web view cookies never come, so the path editor's
/// routing page keeps its spinner: a test has no web view platform.
class _NoWebViewTrainlog extends TrainlogProvider {
  _NoWebViewTrainlog({super.client});

  @override
  Future<List<Cookie>> getCookiesForWebView() =>
      Completer<List<Cookie>>().future;
}

/// Pushes the view of [design] around a loaded [controller] over a blank
/// home, so closing it can be checked.
Future<void> _pump(
  WidgetTester tester,
  EditCopyController controller, {
  required DesignLanguage design,
  double width = 1170,
}) async {
  AppPlatform.debugDesignOverride = design;
  tester.view.physicalSize = Size(width, 2532);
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
    trainlog = _NoWebViewTrainlog(client: client);
    await controller.load();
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
        home: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ChangeNotifierProvider<EditCopyController>.value(
                        value: controller,
                        child: DiscardChangesScope(
                          needsConfirmation: () =>
                              controller.needsExitConfirmation,
                          child: PlatformView(
                            material: (_) => const EditCopyMaterialView(),
                            cupertino: (_) => const EditCopyCupertinoView(),
                          ),
                        ),
                      ),
                ),
              ),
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
  setUpAll(tzdata.initializeTimeZones);
  tearDown(() => AppPlatform.debugDesignOverride = null);

  group('EditCopyController', () {
    test('an edit loads the trip, unchanged until the user edits it', () async {
      final controller = _controller(_Server(), EditCopy.edit);
      expect(controller.loading, isTrue);
      await controller.load();

      expect(controller.loading, isFalse);
      expect(controller.form?.departureStationName, 'Shinjuku');
      expect(controller.storedType, VehicleType.bus);
      expect(controller.needsExitConfirmation, isFalse);

      controller.form!.notes = 'Window seat';
      expect(controller.needsExitConfirmation, isTrue);
    });

    test('saving an unchanged edit sends nothing', () async {
      final server = _Server();
      final controller = _controller(server, EditCopy.edit);
      await controller.load();
      final loads = server.requests.length;

      expect(await controller.save(), isA<EditCopyUnchanged>());
      expect(server.requests.length, loads);
      expect(controller.needsExitConfirmation, isFalse);
    });

    test('a saved edit no longer asks before closing', () async {
      final server = _Server();
      final controller = _controller(server, EditCopy.edit);
      await controller.load();
      controller.form!.notes = 'Window seat';

      expect(await controller.save(), isA<EditCopySaved>());
      expect(server.paths, contains('/u/alice/patchTrip'));
      expect(controller.needsExitConfirmation, isFalse);
    });

    test('a copy starts today and is not a change by itself', () async {
      final controller = _controller(_Server(), EditCopy.copy);
      await controller.load();

      final today = DateTime.now();
      final start = controller.form!.departureDateLocal!;
      expect(
        DateTime(start.year, start.month, start.day),
        DateTime(today.year, today.month, today.day),
      );
      expect(controller.needsExitConfirmation, isFalse);
    });

    test('only the vehicle types the trip can turn into are offered', () async {
      final controller = _controller(_Server(), EditCopy.edit);
      await controller.load();

      for (final type in EditCopyController.vehicleTypes) {
        expect(
          controller.canPickVehicleType(type),
          VehicleType.canTransform(VehicleType.bus, type),
        );
      }
      expect(EditCopyController.vehicleTypes, isNot(contains(VehicleType.poi)));
    });
  });

  group('iOS view', () {
    testWidgets('shows the form as groups, with the section chips', (
      tester,
    ) async {
      await _pump(
        tester,
        _controller(_Server(), EditCopy.edit),
        design: DesignLanguage.cupertino,
      );

      expect(find.text('Edit trip'), findsOneWidget);
      expect(find.byKey(const ValueKey('edit-trip-vehicle')), findsOneWidget);
      expect(find.byKey(const ValueKey('edit-trip-departure')), findsOneWidget);
      expect(find.text('Shinjuku'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('edit-trip-add-operator')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('edit-trip-save')), findsOneWidget);
      // No Material card nor Material button on iOS.
      expect(find.byType(PrimaryActionButton), findsNothing);
    });

    testWidgets('the When rows open the wizard step', (tester) async {
      await _pump(
        tester,
        _controller(_Server(), EditCopy.edit),
        design: DesignLanguage.cupertino,
        // The test font draws every letter as wide as it is tall: a real
        // date and time only fit the wizard's rows on a wider screen.
        width: 2400,
      );

      await tester.ensureVisible(find.byKey(const ValueKey('edit-trip-when')));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byKey(const ValueKey('edit-trip-when')),
              matching: find.byType(CupertinoButton),
            )
            .first,
      );
      await tester.pumpAndSettle();

      expect(find.byType(WhenStepCupertino), findsOneWidget);
    });

    testWidgets('✕ closes at once while nothing was changed', (tester) async {
      await _pump(
        tester,
        _controller(_Server(), EditCopy.edit),
        design: DesignLanguage.cupertino,
      );

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('✕ asks first once the trip was changed', (tester) async {
      final controller = _controller(_Server(), EditCopy.edit);
      await _pump(tester, controller, design: DesignLanguage.cupertino);
      controller.form!.notes = 'Window seat';

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Discard the changes?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('Edit trip'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard changes'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('a duplicate says so and saves as a new trip', (tester) async {
      await _pump(
        tester,
        _controller(_Server(), EditCopy.copy),
        design: DesignLanguage.cupertino,
      );

      expect(find.text('Duplicate trip'), findsOneWidget);
      expect(find.text('Create a new trip'), findsOneWidget);
    });

    testWidgets('Modify the path opens the path editor', (tester) async {
      await _pump(
        tester,
        _controller(_Server(), EditCopy.edit),
        design: DesignLanguage.cupertino,
      );

      final row = find.byKey(const ValueKey('edit-trip-modify-path'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      // The routing page keeps its spinner in a test: no pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byType(EditTripPathPage), findsOneWidget);
    });
  });

  group('Android view', () {
    testWidgets('keeps the Material form and its save button', (tester) async {
      await _pump(
        tester,
        _controller(_Server(), EditCopy.edit),
        design: DesignLanguage.material,
      );

      expect(find.byType(PrimaryActionButton), findsWidgets);
      expect(find.byKey(const ValueKey('edit-trip-save')), findsNothing);
    });

    testWidgets('Modify the path opens the path editor', (tester) async {
      await _pump(
        tester,
        _controller(_Server(), EditCopy.edit),
        design: DesignLanguage.material,
      );

      final button = find.text('Modify the path');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      // The routing page keeps its spinner in a test: no pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byType(EditTripPathPage), findsOneWidget);
    });

    testWidgets('closing with changes asks first', (tester) async {
      final controller = _controller(_Server(), EditCopy.edit);
      await _pump(tester, controller, design: DesignLanguage.material);
      controller.form!.notes = 'Window seat';

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Discard the changes?'), findsOneWidget);
      await tester.tap(find.text('Discard changes'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });
  });
}
