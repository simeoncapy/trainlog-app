import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/data/models/location_search_result.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/map/cupertino/map_controls_cupertino.dart';
import 'package:trainlog_app/features/map/cupertino/map_cupertino_view.dart';
import 'package:trainlog_app/features/map/cupertino/map_search_cupertino.dart';
import 'package:trainlog_app/features/map/map_page.dart';
import 'package:trainlog_app/features/map/map_page_controller.dart';
import 'package:trainlog_app/features/map/material/map_controls_material.dart';
import 'package:trainlog_app/features/map/material/map_material_view.dart';
import 'package:trainlog_app/features/map/material/map_search_overlay_material.dart';
import 'package:trainlog_app/features/map/material/locked_on_position_pill_material.dart';
import 'package:trainlog_app/features/map/cupertino/locked_on_position_pill_cupertino.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/cupertino/osm_mark_cupertino.dart';
import 'package:trainlog_app/widgets/material/osm_mark_material.dart';

class _GrantedLocation implements MapLocationSource {
  @override
  Future<bool> hasPermission() async => true;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<LatLng?> currentPosition() async => const LatLng(35.68, 139.76);
  @override
  Stream<LatLng> positionUpdates() => const Stream.empty();
  @override
  LatLng? get lastKnownPosition => null;
  @override
  void rememberPosition(LatLng position) {}
}

final _kyoto = LocationSearchResult(
  name: 'Kyoto',
  subtitle: 'Japan',
  countryCode: 'JP',
  point: const LatLng(35.01, 135.76),
  category: LocationCategory.city,
  source: LocationSearchSource.photon,
);

/// A [PolylineProvider] whose loading state is set by the test.
class _FakePolylines extends PolylineProvider {
  bool _loading = false;

  @override
  bool get isLoading => _loading;

  set loading(bool value) {
    _loading = value;
    notifyListeners();
  }
}

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  testWidgets('cupertino: the paths reloading closes the place search', (
    t,
  ) async {
    AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
    late SettingsProvider settings;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      settings = SettingsProvider();
      await settings.ready;
    });
    final polylines = _FakePolylines();
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider<PolylineProvider>.value(value: polylines),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: MapPage(onPrimaryActionsReady: (_) {})),
        ),
      ),
    );
    await t.pump();

    await t.tap(find.bySemanticsLabel('Search a place'));
    await t.pump();
    expect(find.byType(CupertinoMapSearch), findsOneWidget);

    // Non-blocking loading: the map stays mounted, only the loading pill
    // shows, and the place search is closed.
    polylines.loading = true;
    await t.pump();
    expect(find.byType(MapCupertinoView), findsOneWidget);
    expect(find.byType(CupertinoMapSearch), findsNothing);

    // Loaded again: still the map, still no search.
    polylines.loading = false;
    await t.pump();
    expect(find.byType(MapCupertinoView), findsOneWidget);
    expect(find.byType(CupertinoMapSearch), findsNothing);
    expect(find.byType(EditableText), findsNothing);
  });
  late MapPageActions actions;

  Future<MapPageController> pump(WidgetTester t, DesignLanguage design) async {
    AppPlatform.debugDesignOverride = design;
    late SettingsProvider settings;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      settings = SettingsProvider();
      await settings.ready;
    });
    final controller = MapPageController(
      location: _GrantedLocation(),
      search: (q) async => q == 'Kyoto' ? [_kyoto] : [],
      searchDebounce: Duration.zero,
    );
    actions = MapPageActions(
      mapController: MapController(),
      rotation: ValueNotifier(0),
      openFilter: () {},
      resetOrientation: () {},
    );
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider(create: (_) => PolylineProvider()),
          ChangeNotifierProvider.value(value: controller),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PlatformView(
              material: (_) => MapMaterialView(actions: actions),
              cupertino: (_) => MapCupertinoView(actions: actions),
            ),
          ),
        ),
      ),
    );
    await t.pump();
    return controller;
  }

  for (final design in DesignLanguage.values) {
    final isMaterial = design == DesignLanguage.material;
    final pill = isMaterial
        ? MaterialLockedOnPositionPill
        : CupertinoLockedOnPositionPill;

    testWidgets('${design.name}: its own view and controls', (t) async {
      await pump(t, design);

      expect(
        find.byType(MapMaterialView),
        isMaterial ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(MapCupertinoView),
        isMaterial ? findsNothing : findsOneWidget,
      );
      expect(
        find.byType(MaterialMapSearchButton),
        isMaterial ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(CupertinoMapSearchFilterGroup),
        isMaterial ? findsNothing : findsOneWidget,
      );
      expect(
        find.byType(isMaterial ? MaterialOsmMark : CupertinoOsmMark),
        findsOneWidget,
      );
      expect(find.byType(pill), findsNothing);
    });

    testWidgets('${design.name}: following shows the pill', (t) async {
      final controller = await pump(t, design);

      await t.runAsync(controller.toggleFollow);
      await t.pump();

      expect(controller.following, isTrue);
      expect(find.byType(pill), findsOneWidget);
    });

    testWidgets('${design.name}: search and pick a place', (t) async {
      final controller = await pump(t, design);

      await t.tap(
        isMaterial
            ? find.byType(MaterialMapSearchButton)
            : find.bySemanticsLabel('Search a place'),
      );
      await t.pump();
      await t.enterText(find.byType(EditableText), 'Kyoto');
      await t.pump();
      await t.pump(const Duration(milliseconds: 10));
      await t.pump();

      expect(find.textContaining('Kyoto'), findsWidgets);
      await t.tap(find.text('🇯🇵 Kyoto'));
      await t.pump();

      expect(controller.searchedPlace, _kyoto);
      expect(controller.searchOpen, isFalse);
      expect(find.byType(EditableText), findsNothing);
      expect(find.byType(CupertinoMapSearch), findsNothing);
    });

    testWidgets('${design.name}: nothing found, a big centred message', (
      t,
    ) async {
      await pump(t, design);

      await t.tap(
        isMaterial
            ? find.byType(MaterialMapSearchButton)
            : find.bySemanticsLabel('Search a place'),
      );
      await t.pump();
      await t.enterText(find.byType(EditableText), 'zzz');
      await t.pump();
      await t.pump(const Duration(milliseconds: 10));
      await t.pump();

      expect(
        find.byType(
          isMaterial ? MaterialMapSearchNoResult : CupertinoMapSearchNoResult,
        ),
        findsOneWidget,
      );
      expect(find.text('No place found'), findsOneWidget);
      expect(find.textContaining('No results for “zzz”.'), findsOneWidget);
    });

    testWidgets('${design.name}: rotating alone shows the compass', (t) async {
      await pump(t, design);
      expect(find.byTooltip('Point north'), findsNothing);

      actions.mapController.rotate(30);
      await t.pumpAndSettle();

      expect(actions.rotation.value, 30);
      expect(find.byTooltip('Point north'), findsOneWidget);
    });
  }
}
