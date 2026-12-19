import 'package:country_picker/country_picker.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:trainlog_app/app/app_globals.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/app/home_gate.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/debug_log.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

/// Wraps [CountryLocalizations.delegate] and falls back to English for any
/// locale the country_picker package does not ship a translation for (e.g. tl).
class _FallbackCountryLocalizationsDelegate
    extends LocalizationsDelegate<CountryLocalizations> {
  const _FallbackCountryLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CountryLocalizations> load(Locale locale) {
    final effective = CountryLocalizations.delegate.isSupported(locale)
        ? locale
        : const Locale('en');
    return CountryLocalizations.delegate.load(effective);
  }

  @override
  bool shouldReload(_FallbackCountryLocalizationsDelegate old) => false;
}

class CrashlyticsNavigationObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    debugLog('Navigated to ${route.settings.name}', level: LogLevel.info);
    FirebaseCrashlytics.instance.log(
      'Navigated to ${route.settings.name}',
    );
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    debugLog('Popped ${route.settings.name}', level: LogLevel.info);
    FirebaseCrashlytics.instance.log(
      'Popped ${route.settings.name}',
    );
  }
}

class AppRoot extends StatelessWidget {
  final WidgetBuilder signedInBuilder;

  const AppRoot({
    super.key,
    required this.signedInBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (_, settings, __) {
        final design = AppPlatform.design;
        debugLog('AppRoot: building app (design=$design, locale=${settings.locale})', level: LogLevel.info);
        return AppDesign(
          language: design,
          child: switch (design) {
            DesignLanguage.cupertino => _buildCupertinoApp(settings),
            DesignLanguage.material => _buildMaterialApp(settings),
          },
        );
      },
    );
  }

  Widget _buildMaterialApp(SettingsProvider settings) {
    return MaterialApp(
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      navigatorKey: rootNavigatorKey,
      navigatorObservers: kDebugMode ? [] : [
        CrashlyticsNavigationObserver(),
      ],
      locale: settings.locale,
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        const _FallbackCountryLocalizationsDelegate(),
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? SystemUiOverlayStyle.light
              : const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.dark,
                  statusBarBrightness: Brightness.light,
                ),
          child: child!,
        );
      },
      home: HomeGate(signedInBuilder: signedInBuilder),
    );
  }

  Widget _buildCupertinoApp(SettingsProvider settings) {
    // null = follow the system appearance (ThemeMode.system), like Material.
    final Brightness? brightness = switch (settings.themeMode) {
      ThemeMode.dark => Brightness.dark,
      ThemeMode.light => Brightness.light,
      ThemeMode.system => null,
    };

    return CupertinoApp(
      navigatorKey: rootNavigatorKey,
      locale: settings.locale,
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        const _FallbackCountryLocalizationsDelegate(),
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.cupertino(brightness),

      builder: (context, child) {
        final effective =
            brightness ?? MediaQuery.platformBrightnessOf(context);
        final themeData =
            effective == Brightness.dark ? AppTheme.dark : AppTheme.light;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          // App-wide default; pages drawn under the status bar (the map)
          // override it locally.
          value: effective == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: Theme(
            data: themeData,
            child: ScaffoldMessenger(
              key: rootScaffoldMessengerKey,
              child: child!,
            ),
          ),
        );
      },

      home: HomeGate(signedInBuilder: signedInBuilder),
    );
  }
}
