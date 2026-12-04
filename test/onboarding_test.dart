import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/onboarding/cupertino/onboarding_cupertino_view.dart';
import 'package:trainlog_app/features/onboarding/material/onboarding_material_view.dart';
import 'package:trainlog_app/features/onboarding/onboarding_screen.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

Future<SettingsProvider> _pump(WidgetTester t, DesignLanguage design) async {
  AppPlatform.debugDesignOverride = design;
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  late SettingsProvider settings;
  await t.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsProvider();
    await settings.ready;
  });
  await t.pumpWidget(
    ChangeNotifierProvider<SettingsProvider>.value(
      value: settings,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const OnboardingScreen(),
      ),
    ),
  );
  await t.pumpAndSettle();
  return settings;
}

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  for (final design in DesignLanguage.values) {
    testWidgets('${design.name}: its own view', (t) async {
      await _pump(t, design);
      final isMaterial = design == DesignLanguage.material;
      expect(
        find.byType(OnboardingMaterialView),
        isMaterial ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(OnboardingCupertinoView),
        isMaterial ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('iOS: Next to the location page, Not now completes', (t) async {
    final settings = await _pump(t, DesignLanguage.cupertino);
    for (var i = 0; i < 4; i++) {
      await t.tap(find.byKey(const ValueKey('onboarding-next')));
      await t.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('onboarding-location')), findsOneWidget);
    await t.runAsync(() async {
      await t.tap(find.byKey(const ValueKey('onboarding-skip')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    expect(settings.onboardingCompleted, isTrue);
    expect(settings.refusedToSharePosition, isTrue);
  });
}
