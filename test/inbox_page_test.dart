import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/data/models/news_model.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/inbox/cupertino/inbox_cupertino_view.dart';
import 'package:trainlog_app/features/inbox/cupertino/news_detail_cupertino_page.dart';
import 'package:trainlog_app/features/inbox/inbox_controller.dart';
import 'package:trainlog_app/features/inbox/material/inbox_material_view.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

NewsModel _news(int id, {bool isNew = false, bool modified = false}) {
  final created = DateTime(2026, 11, id);
  return NewsModel(
    id: id,
    title: 'News $id',
    content: '# Heading $id\n\nSome **bold** text for news $id.',
    author: id == 1 ? 'admin' : 'lea',
    created: created,
    lastModified: modified ? created.add(const Duration(days: 1)) : created,
    isNew: isNew,
  );
}

void main() {
  group('InboxController', () {
    test('loads the news and counts the unread ones', () async {
      final c = InboxController(() async => [_news(1, isNew: true), _news(2)]);
      expect(c.isLoading, isTrue);
      await pumpEventQueue();
      expect(c.isLoading, isFalse);
      expect(c.news.map((n) => n.id), [1, 2]);
      expect(c.unreadCount, 1);
      c.markRead(c.news.first);
      expect(c.unreadCount, 0);
    });

    test('a reload keeps the unopened news new', () async {
      var first = true;
      final c = InboxController(() async {
        // The second fetch sees everything as read (last visit moved).
        final list = [_news(1, isNew: first), _news(2, isNew: first)];
        first = false;
        return list;
      });
      await pumpEventQueue();
      c.markRead(c.news.first);
      await c.load();
      expect([for (final n in c.news) n.isNew], [false, true]);
    });

    test('a failure is counted; the list stays', () async {
      var fail = false;
      final c = InboxController(() async {
        if (fail) throw Exception('offline');
        return [_news(1)];
      });
      await pumpEventQueue();
      expect(c.loadFailed, isFalse);
      fail = true;
      await c.load();
      expect(c.failures, 1);
      expect(c.news, hasLength(1));
      expect(c.loadFailed, isFalse);
    });

    test('a failed first load has nothing to show', () async {
      final c = InboxController(() async => throw Exception('offline'));
      await pumpEventQueue();
      expect(c.loadFailed, isTrue);
    });

    test('plain text drops the Markdown syntax', () {
      expect(
        InboxController.plainText('# Title\n\nSome **bold** [link](x).'),
        'Title Some bold link.',
      );
    });
  });

  group('Inbox views', () {
    late SettingsProvider settings;

    tearDown(() => AppPlatform.debugDesignOverride = null);

    Future<InboxController> pump(
      WidgetTester t,
      DesignLanguage design,
      Future<List<NewsModel>> Function() fetch,
    ) async {
      AppPlatform.debugDesignOverride = design;
      await t.runAsync(() async {
        SharedPreferences.setMockInitialValues({});
        settings = SettingsProvider();
        await settings.ready;
      });
      final controller = InboxController(fetch);
      await t.pumpWidget(
        ChangeNotifierProvider<SettingsProvider>.value(
          value: settings,
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ChangeNotifierProvider.value(
              value: controller,
              child: Scaffold(
                body: PlatformView(
                  material: (_) => const InboxMaterialView(),
                  cupertino: (_) => const InboxCupertinoView(),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      return controller;
    }

    testWidgets('Material: cards, the whole news in a dialog', (t) async {
      final c = await pump(
        t,
        DesignLanguage.material,
        () async => [_news(1, isNew: true), _news(2, modified: true)],
      );
      expect(find.byType(InboxMaterialView), findsOneWidget);
      expect(find.text('News 1'), findsOneWidget);
      expect(find.text('NEW'), findsOneWidget);
      await t.tap(find.text('News 1'));
      await t.pumpAndSettle();
      expect(c.unreadCount, 0);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('iOS: grouped rows, a tap pushes the news', (t) async {
      final c = await pump(
        t,
        DesignLanguage.cupertino,
        () async => [_news(1, isNew: true), _news(2, modified: true)],
      );
      expect(find.byType(InboxCupertinoView), findsOneWidget);
      expect(find.text('News & Updates'), findsOneWidget);
      expect(find.text('News 2'), findsOneWidget);
      expect(find.text('(modified)'), findsOneWidget);
      await t.tap(find.text('News 1'));
      await t.pumpAndSettle();
      expect(c.unreadCount, 0);
      expect(find.byType(NewsDetailCupertinoPage), findsOneWidget);
      expect(find.text('Heading 1'), findsOneWidget);
    });

    testWidgets('iOS: a failed load says so in the page', (t) async {
      await pump(
        t,
        DesignLanguage.cupertino,
        () => Future.error(Exception('offline')),
      );
      expect(
        find.text(
          "Couldn't load the news. Check your connection and try again.",
        ),
        findsOneWidget,
      );
    });
  });
}
