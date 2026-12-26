import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/friends_provider.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/api/friends_api.dart';
import 'package:trainlog_app/core/services/api/tags_api.dart';
import 'package:trainlog_app/core/services/api/tickets_api.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/app_keys.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';
import 'fake_user_lists.dart';

/// A signed-in user's tags and tickets, on a fake server that keeps the
/// changes it is sent in [sent].
class UserListHarness {
  UserListHarness({
    Map<String, dynamic>? tags,
    Map<String, dynamic>? tickets,
    Map<String, dynamic>? friends,
  }) : friendsJson = friends ?? friendListJson(),
       tagsJson = tags ?? tagListJson([]),
      ticketsJson = tickets ?? ticketListJson([]) {
    final client = TrainlogHttpClient()
      ..dio.httpClientAdapter = FakeAdapter(_answer);
    this.tags.updateDeps(
      api: TagsApi(client),
      username: 'alice',
      tripsRevision: 0,
    );
    this.friends.updateDeps(api: FriendsApi(client), username: 'alice');
    this.tickets.updateDeps(
      api: TicketsApi(client),
      username: 'alice',
      tripsRevision: 0,
    );
  }

  Map<String, dynamic> tagsJson;
  Map<String, dynamic> ticketsJson;
  Map<String, dynamic> friendsJson;

  /// Who the friend search finds: [uid, username] pairs.
  List<List<Object>> found = const [];
  final List<String> searches = [];

  /// The server's reason to refuse every change; null to accept them.
  String? refusal;

  /// What the server says of a change it accepts (`tagInviteExists`…).
  String? outcome;

  /// The server predates the app's answers: it sends web pages.
  bool isOld = false;
  final List<RequestOptions> sent = [];

  final tags = TagsProvider(store: FakeUserListsStore());
  final tickets = TicketsProvider(store: FakeUserListsStore());
  final friends = FriendsProvider(store: FakeUserListsStore());

  ResponseBody _answer(RequestOptions o) {
    if (isOld) {
      return ResponseBody.fromString(
        '<html>',
        200,
        headers: {
          Headers.contentTypeHeader: ['text/html'],
        },
      );
    }
    Object body;
    var status = 200;
    if (o.method == 'POST') {
      sent.add(o);
      status = refusal == null ? 200 : 400;
      body = {
        'success': refusal == null,
        'message': refusal ?? outcome,
        'uid': 7,
      };
    } else if (o.path.endsWith('/tag_list')) {
      body = tagsJson;
    } else if (o.path.endsWith('/friends')) {
      body = friendsJson;
    } else if (o.path.endsWith('/friends/search')) {
      searches.add(o.queryParameters['q'] as String);
      body = found;
    } else if (o.path.endsWith('/ticket_list')) {
      body = ticketsJson;
    } else {
      body = {
        'operatorCanonical': {'dticket': 'Deutschlandticket'},
      };
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  Future<void> pump(
    WidgetTester t,
    DesignLanguage design,
    Widget home, {
    List<SingleChildWidget> providers = const [],
    ThemeData? theme,
  }) async {
    AppPlatform.debugDesignOverride = design;
    late SettingsProvider settings;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      settings = SettingsProvider();
      await settings.ready;
      await pumpEventQueue();
    });
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: tags),
          ChangeNotifierProvider.value(value: tickets),
          ChangeNotifierProvider.value(value: friends),
          ChangeNotifierProvider(create: (_) => TrainlogProvider()),
          ChangeNotifierProvider(create: (_) => TripsProvider()),
          ...providers,
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: rootNavigatorKey,
          scaffoldMessengerKey: rootScaffoldMessengerKey,
          theme: theme ?? AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await settle(t);
  }

  /// Lets the fake server answer, then the page draw it.
  static Future<void> settle(WidgetTester t) async {
    // Not runAsync: the fonts would then really be fetched, and fail.
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 10));
    }
    await t.pumpAndSettle();
  }
}
