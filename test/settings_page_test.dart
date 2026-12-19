import 'dart:async';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/app/app_globals.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/settings/settings_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/widget/adaptive_destructive_button.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/cached_data_utils.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';

/// The settings page, opened as the shells open it on iOS: pushed on the
/// root navigator, which can then always pop.
void main() {
  late Directory dir;

  setUp(() {
    // A cache of 2 MB, so "Clear cache" is enabled.
    dir = Directory.systemTemp.createTempSync('settings_page_test');
    final cache = File('${dir.path}/cache.bin')
      ..writeAsBytesSync(List.filled(2 * 1024 * 1024, 0));
    AppCacheFilePath.all = [cache.path];
  });

  tearDown(() {
    AppPlatform.debugDesignOverride = null;
    dir.deleteSync(recursive: true);
  });

  Future<void> openSettings(WidgetTester t, DesignLanguage design) async {
    AppPlatform.debugDesignOverride = design;
    // Tall enough for the list to build every section.
    t.view.physicalSize = const Size(430, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);

    late SettingsProvider settings;
    late TrainlogProvider trainlog;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      settings = SettingsProvider();
      await settings.ready;
      final client = TrainlogHttpClient()
        ..dio.httpClientAdapter = FakeAdapter(fakeServer(signedIn: () => true));
      trainlog = TrainlogProvider(client: client);
    });

    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: trainlog),
          ChangeNotifierProvider(create: (_) => TripsProvider()),
        ],
        child: MaterialApp(
          navigatorKey: rootNavigatorKey,
          scaffoldMessengerKey: rootScaffoldMessengerKey,
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Text('Home')),
        ),
      ),
    );
    unawaited(
      rootNavigatorKey.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
      ),
    );
    await t.pumpAndSettle();
    expect(rootNavigatorKey.currentState!.canPop(), isTrue);
  }

  for (final design in DesignLanguage.values) {
    testWidgets('${design.name}: Clear cache asks for a confirmation', (
      t,
    ) async {
      await openSettings(t, design);
      final loc = AppLocalizations.of(rootNavigatorKey.currentContext!)!;

      // iOS: the whole row is the button. Android: its bin button.
      await t.tap(
        design == DesignLanguage.cupertino
            ? find.text(loc.settingsCacheTitle)
            : find.byType(AdaptiveDestructiveButton),
      );
      await t.pumpAndSettle();

      expect(find.text(loc.settingsCacheClearConfirmTitle), findsOneWidget);
      expect(find.text(loc.settingsCacheClearConfirmMessage), findsOneWidget);
      expect(find.text(loc.settingsCacheClearGeologsToggle), findsOneWidget);

      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.text(loc.settingsCacheClearConfirmTitle), findsNothing);
      // Nothing was cleared, and the page is still there.
      expect(File(AppCacheFilePath.all.single).existsSync(), isTrue);
      expect(find.text(loc.settingsCacheTitle), findsOneWidget);
    });
  }

  testWidgets('iOS: the instance row explains itself in an alert', (t) async {
    await openSettings(t, DesignLanguage.cupertino);
    final loc = AppLocalizations.of(rootNavigatorKey.currentContext!)!;

    await t.tap(find.text(loc.settingsInstanceUrl));
    await t.pumpAndSettle();
    expect(find.text(loc.settingsInstanceMsg), findsOneWidget);

    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(find.text(loc.settingsInstanceMsg), findsNothing);
  });
}
