// Logic that used to sit in widgets: the HTML page fetch of the privacy
// tab, the changelog decision of the home gate, and the paired settings
// writes of the settings page.

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/data/models/changelog.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/services/changelog_service.dart';
import 'package:trainlog_app/core/services/geo_permission_service.dart';
import 'package:trainlog_app/core/services/html_page_service.dart';
import 'package:trainlog_app/features/settings/settings_controller.dart';
import 'package:trainlog_app/utils/app_user_agent.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';

class _FakeGeo implements GeoPermissionService {
  _FakeGeo({required this.has, required this.grants});

  final bool has;
  final bool grants;
  int asked = 0;

  @override
  Future<bool> hasPermission() async => has;

  @override
  Future<bool> requestPermission(SettingsProvider settings) async {
    asked++;
    return grants;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HtmlPageService', () {
    final url = Uri.parse('https://trainlog.me/privacy/en');

    test(
      'fetches with the app user agent, then answers from the cache',
      () async {
        final requests = <http.Request>[];
        final service = HtmlPageService(
          client: MockClient((request) async {
            requests.add(request);
            return http.Response('<p>page ${requests.length}</p>', 200);
          }),
        );

        expect(await service.fetch(url), '<p>page 1</p>');
        expect(await service.fetch(url), '<p>page 1</p>');
        expect(requests.length, 1);
        expect(requests.single.url, url);
        expect(requests.single.headers['User-Agent'], AppUserAgent.http);
        expect(AppUserAgent.http, contains('TrainlogApp/'));

        // Another page is another fetch.
        await service.fetch(Uri.parse('https://trainlog.me/privacy/fr'));
        expect(requests.length, 2);

        // Pull to refresh.
        expect(await service.fetch(url, forceReload: true), '<p>page 3</p>');
        expect(await service.fetch(url), '<p>page 3</p>');
      },
    );

    test('an error status throws and is not cached', () async {
      var status = 404;
      final service = HtmlPageService(
        client: MockClient((_) async => http.Response('body', status)),
      );
      await expectLater(
        service.fetch(url),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            'Exception: Failed to load: 404',
          ),
        ),
      );
      status = 200;
      expect(await service.fetch(url), 'body');
    });
  });

  group('ChangelogService.takeUnseenEntries', () {
    ChangelogEntry entry(String version, List<ChangelogChange> changes) =>
        ChangelogEntry(
          version: version,
          date: DateTime(2026, 11, 1),
          changes: changes,
        );
    const forAll = ChangelogChange(
      type: ChangelogChangeType.feature,
      text: 'For everyone',
    );
    const forIos = ChangelogChange(
      type: ChangelogChangeType.fix,
      text: 'iOS only',
      os: ChangelogOs.ios,
    );
    // Newest first, as the service loads them.
    final doc = ChangelogDocument(
      entries: [
        entry('1.3.0', const [forIos]),
        entry('1.2.0', const [forAll, forIos]),
        entry('1.1.0', const [forAll]),
      ],
      isFallback: false,
    );

    Future<SettingsProvider> settings(Map<String, Object> prefs) async {
      SharedPreferences.setMockInitialValues(prefs);
      final settings = SettingsProvider();
      await settings.ready;
      return settings;
    }

    Future<List<ChangelogEntry>> take(
      SettingsProvider settings, {
      ChangelogOs os = ChangelogOs.android,
      ChangelogDocument? of,
    }) => ChangelogService.takeUnseenEntries(
      doc: of ?? doc,
      settings: settings,
      os: os,
    );

    test('an empty changelog shows and records nothing', () async {
      final s = await settings({'onboarding_completed': true});
      const empty = ChangelogDocument(entries: [], isFallback: false);
      expect(await take(s, of: empty), isEmpty);
      expect(s.lastSeenChangelogVersion, '');
    });

    test('a fresh install records the version without showing', () async {
      final s = await settings({});
      expect(await take(s), isEmpty);
      expect(s.lastSeenChangelogVersion, '1.3.0');
    });

    test('no stored version: only the latest entry', () async {
      final s = await settings({'onboarding_completed': true});
      final shown = await take(s, os: ChangelogOs.ios);
      expect(shown.map((e) => e.version), ['1.3.0']);
      expect(s.lastSeenChangelogVersion, '1.3.0');
    });

    test('an update shows the newer entries, for the platform', () async {
      final ios = await settings({
        'onboarding_completed': true,
        'last_seen_changelog_version': '1.1.0',
      });
      final onIos = await take(ios, os: ChangelogOs.ios);
      expect(onIos.map((e) => e.version), ['1.3.0', '1.2.0']);
      expect(onIos.last.changes.length, 2);
      expect(ios.lastSeenChangelogVersion, '1.3.0');

      // On Android the iOS-only entry is recorded silently.
      final android = await settings({
        'onboarding_completed': true,
        'last_seen_changelog_version': '1.1.0',
      });
      final onAndroid = await take(android);
      expect(onAndroid.map((e) => e.version), ['1.2.0']);
      expect(onAndroid.single.changes.single.text, 'For everyone');
      expect(android.lastSeenChangelogVersion, '1.3.0');
    });

    test('up to date: nothing, and nothing again the next time', () async {
      final s = await settings({
        'onboarding_completed': true,
        'last_seen_changelog_version': '1.2.0',
      });
      expect((await take(s, os: ChangelogOs.ios)).length, 1);
      expect(await take(s, os: ChangelogOs.ios), isEmpty);
    });
  });

  group('SettingsController', () {
    Future<SettingsProvider> settings() async {
      SharedPreferences.setMockInitialValues({
        'should_reload_polylines': false,
        'display_user_marker': false,
      });
      final settings = SettingsProvider();
      await settings.ready;
      return settings;
    }

    test('a new path order or palette makes the map draw again', () async {
      final s = await settings();
      final c = SettingsController();
      expect(s.shouldReloadPolylines, isFalse);

      c.setPathDisplayOrder(s, PathDisplayOrder.tripDate);
      expect(s.pathDisplayOrder, PathDisplayOrder.tripDate);
      expect(s.shouldReloadPolylines, isTrue);

      s.setShouldReloadPolylines(false);
      c.setMapColorPalette(s, MapColorPalette.colorBlind);
      expect(s.mapColorPalette, MapColorPalette.colorBlind);
      expect(s.shouldReloadPolylines, isTrue);
      await pumpEventQueue();
    });

    test('the position marker turns on only with the permission', () async {
      final s = await settings();
      final c = SettingsController();

      final refused = _FakeGeo(has: false, grants: false);
      await c.setDisplayUserLocationMarker(s, true, geo: refused);
      expect(refused.asked, 1);
      expect(s.mapDisplayUserLocationMarker, isFalse);

      final granted = _FakeGeo(has: false, grants: true);
      await c.setDisplayUserLocationMarker(s, true, geo: granted);
      expect(s.mapDisplayUserLocationMarker, isTrue);

      // Turning it off asks nothing.
      await c.setDisplayUserLocationMarker(s, false, geo: refused);
      expect(refused.asked, 1);
      expect(s.mapDisplayUserLocationMarker, isFalse);

      // Already allowed: no prompt.
      final has = _FakeGeo(has: true, grants: false);
      await c.setDisplayUserLocationMarker(s, true, geo: has);
      expect(has.asked, 0);
      expect(s.mapDisplayUserLocationMarker, isTrue);
      await pumpEventQueue();
    });
  });
}
