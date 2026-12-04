// The labels, icons and images of the core models, which the views add as
// extensions (lib/ui/models): lib/core knows no translation and no widget.

import 'dart:ui' show PlatformDispatcher;

import 'package:country_picker/country_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/data/models/ranking_model.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/models/country_view.dart';
import 'package:trainlog_app/ui/models/operator_logos.dart';
import 'package:trainlog_app/ui/models/trip_visibility_view.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  Future<BuildContext> context(WidgetTester t, {String locale = 'en'}) async {
    late BuildContext context;
    await t.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          CountryLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    return context;
  }

  testWidgets('a vehicle type has a label and an icon', (t) async {
    final c = await context(t);
    expect(VehicleType.train.label(c), 'Train');
    expect(VehicleType.plane.label(c), 'Plane');
    expect(VehicleType.unknown.label(c), 'unknown');
    expect(VehicleType.train.icon().icon, Icons.train);
    expect(VehicleType.plane.icon().icon, Icons.flight);
    expect(VehicleType.unknown.icon().icon, Icons.question_mark);
    // Every type has both.
    for (final type in VehicleType.values) {
      expect(type.label(c), isNotEmpty);
      expect(type.icon().icon, isNotNull);
    }

    final fr = await context(t, locale: 'fr');
    expect(VehicleType.plane.label(fr), 'Avion');
  });

  testWidgets('a visibility has a label, a long label and an icon per design', (
    t,
  ) async {
    final c = await context(t);
    final loc = AppLocalizations.of(c)!;
    expect(TripVisibility.public.label(loc), loc.visibilityPublic);
    expect(TripVisibility.friends.label(loc), loc.visibilityFriends);
    expect(TripVisibility.private.label(loc), loc.visibilityPrivate);
    expect(TripVisibility.private.longLabel(loc), loc.visibilityPrivateLong);

    AppPlatform.debugDesignOverride = DesignLanguage.material;
    final material = TripVisibility.values.map((v) => v.icon()).toList();
    expect(material.toSet().length, 3);
    expect(material.every((i) => i.fontFamily == 'MaterialIcons'), isTrue);

    AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
    final cupertino = TripVisibility.values.map((v) => v.icon()).toList();
    expect(cupertino.toSet().length, 3);
    expect(
      cupertino.every((i) => i.fontFamily == CupertinoIcons.iconFont),
      isTrue,
    );
  });

  testWidgets('a country code resolves to its name in the app language', (
    t,
  ) async {
    final c = await context(t);
    final france = countryDetailOf('FR', c);
    expect(france.code, 'FR');
    expect(france.name, 'France');
    expect(france.emoji, '🇫🇷');
    expect(countryDetailOf('DE', c).name, 'Germany');

    final fr = await context(t, locale: 'fr');
    expect(countryDetailOf('DE', fr).name, 'Allemagne');
  });

  test('the ranking model sorts countries by the names it is given', () {
    const entry = CountryLeaderboardEntry(
      username: 'u',
      isNonPublic: false,
      countryCount: 3,
      countriesVisited: ['FR', 'DE', 'JP'],
    );
    String nameOf(String code) =>
        {'FR': 'France', 'DE': 'Allemagne', 'JP': 'Japon'}[code]!;
    expect(entry.countryDetails(nameOf).map((d) => d.code), ['FR', 'DE', 'JP']);
    expect(entry.countryDetailsSortedByName(nameOf).map((d) => d.name), [
      'Allemagne',
      'France',
      'Japon',
    ]);
  });

  testWidgets('an operator without a logo gets the fallback image', (t) async {
    late TrainlogProvider trainlog;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final client = TrainlogHttpClient()
        ..dio.httpClientAdapter = FakeAdapter(fakeServer(signedIn: () => true));
      trainlog = TrainlogProvider(client: client);
    });
    expect(trainlog.operatorLogoUrl('SNCF'), isNull);

    final images = trainlog.getOperatorImages(
      'SNCF && DB',
      maxWidth: 36,
      maxHeight: 24,
    );
    expect(images.length, 2);
    for (final image in images) {
      expect(
        (image.image as AssetImage).assetName,
        'assets/images/logo_fallback.png',
      );
      expect(image.width, 36);
      expect(image.height, 24);
    }
    final first = trainlog.getOperatorImage(
      'SNCF',
      maxWidth: 10,
      maxHeight: 10,
    );
    expect(first.image, isA<AssetImage>());
  });

  test('without a saved language, only a supported one is taken from the '
      'device', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final device = PlatformDispatcher.instance.locale.languageCode;

    final supported = SettingsProvider(supportedLanguageCodes: [device]);
    await supported.ready;
    expect(supported.locale, Locale(device));

    final unsupported = SettingsProvider(supportedLanguageCodes: const ['xx']);
    await unsupported.ready;
    expect(unsupported.locale, const Locale('en', 'GB'));

    SharedPreferences.setMockInitialValues({'language_code': 'ja'});
    final saved = SettingsProvider(supportedLanguageCodes: const ['xx']);
    await saved.ready;
    expect(saved.locale, const Locale('ja'));
  });
}
