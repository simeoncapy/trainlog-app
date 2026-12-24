import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/features/friends/friends_page.dart';
import 'package:trainlog_app/features/friends/friends_page_controller.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_user_lists.dart';
import 'user_list_harness.dart';

Map<String, dynamic> _friends() => friendListJson(
  friends: [
    friendJson(2, 'bob', more: {'trips': 12, 'km': 3400, 'traveling': true}),
    friendJson(3, 'carol', more: {'trips': 0, 'km': 0, 'traveling': false}),
  ],
  incoming: [friendJson(4, 'dave')],
  outgoing: [friendJson(5, 'erin')],
);

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  group('controller', () {
    late UserListHarness h;
    late FriendsPageController c;
    var changes = 0;

    setUp(() async {
      changes = 0;
      h = UserListHarness(friends: _friends());
      await pumpEventQueue();
      c = FriendsPageController(h.friends, onFriendsChanged: () => changes++);
      addTearDown(c.dispose);
    });

    test('reads the friends and the requests', () {
      expect(c.friends.map((f) => f.username), ['bob', 'carol']);
      expect(c.friends.first.isTravelling, isTrue);
      expect(c.friends.first.km, 3400);
      expect(c.friends.first.since, DateTime(2026, 3, 14));
      expect(c.incoming.single.username, 'dave');
      expect(c.outgoing.single.username, 'erin');
    });

    test('changes, and who has to know the friends changed', () async {
      expect(await c.accept(c.incoming.single), isTrue);
      expect(changes, 1);
      expect(await c.remove(c.friends.first), isTrue);
      expect(changes, 2);
      expect(await c.dropRequest(c.outgoing.single), isTrue);
      expect(await c.request((uid: 9, username: 'frank')), isNull);
      expect(c.failure, isNull);
      expect(changes, 2);
      expect(h.sent.map((o) => o.path), [
        '/u/alice/acceptFriendship/4',
        '/u/alice/cancelFriendship/2',
        '/u/alice/cancelFriendship/5',
        '/u/alice/requestFriend/9',
      ]);
    });

    test('a refusal says why, and changes nothing', () async {
      h.refusal = 'friendNoFriendshipFound';
      expect(await c.accept(c.incoming.single), isFalse);
      expect(c.failure?.code, 'friendNoFriendshipFound');
      expect(changes, 0);
    });

    test('searches from two letters, once typing pauses', () async {
      h.found = [
        [9, 'frank'],
      ];
      expect(await c.search(' f '), isEmpty);
      final first = c.search('fr');
      final second = c.search('fra ');
      expect(await first, isEmpty);
      expect(await second, [(uid: 9, username: 'frank')]);
      expect(h.searches, ['fra']);
      expect(c.searchFailed, isFalse);
    });

    test('an older server: its web page is needed', () async {
      final old = UserListHarness()..isOld = true;
      await pumpEventQueue();
      final c = FriendsPageController(old.friends);
      addTearDown(c.dispose);
      expect(c.needsWebPage, isTrue);
      // Its search answers with a page too: a failure, not "nobody".
      expect(await c.search('bob'), isEmpty);
      expect(c.searchFailed, isTrue);
    });
  });

  for (final design in DesignLanguage.values) {
    final isIos = design == DesignLanguage.cupertino;

    group(design.name, () {
      List<AppPrimaryAction>? actions;

      Future<UserListHarness> open(
        WidgetTester t, [
        Map<String, dynamic>? friends,
      ]) async {
        actions = null;
        t.view.physicalSize = const Size(1179, 3600);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        final h = UserListHarness(friends: friends);
        await h.pump(
          t,
          design,
          Scaffold(
            body: FriendsPage(onPrimaryActionsReady: (a) => actions = a),
          ),
        );
        return h;
      }

      testWidgets('the friends, and the requests both ways', (t) async {
        final h = await open(t, _friends());
        expect(
          find.text(isIos ? 'Friend Requests' : 'FRIEND REQUESTS'),
          findsOneWidget,
        );
        expect(
          find.text(isIos ? 'Sent Requests' : 'SENT REQUESTS'),
          findsOneWidget,
        );
        expect(find.textContaining('On a trip'), findsOneWidget);
        expect(find.text('12 trips · 3,400 km'), findsOneWidget);
        expect(find.text('Friends since March 2026'), findsNWidgets(2));

        await t.tap(find.text('Accept'));
        await UserListHarness.settle(t);
        await t.tap(find.text('Cancel'));
        await UserListHarness.settle(t);
        expect(h.sent.map((o) => o.path), [
          '/u/alice/acceptFriendship/4',
          '/u/alice/cancelFriendship/5',
        ]);
      });

      testWidgets('removing a friend asks first', (t) async {
        final h = await open(t, _friends());
        if (isIos) {
          await t.longPress(find.text('bob'));
        } else {
          await t.tap(find.byType(PopupMenuButton<VoidCallback>).first);
        }
        await t.pumpAndSettle();
        await t.tap(find.text('Remove').last);
        await t.pumpAndSettle();
        expect(find.text('Remove bob?'), findsOneWidget);
        expect(h.sent, isEmpty);
        await t.tap(find.text('Remove').last);
        await UserListHarness.settle(t);
        expect(h.sent.single.path, '/u/alice/cancelFriendship/2');
      });

      testWidgets('nobody yet: search, then send a request', (t) async {
        final h = await open(t);
        expect(find.textContaining('No friends yet'), findsOneWidget);
        h.found = [
          [9, 'frank'],
        ];
        if (isIos) {
          await t.tap(find.byIcon(CupertinoIcons.person_add));
        } else {
          actions!.single.onPressed();
        }
        await t.pumpAndSettle();
        expect(find.textContaining('at least 2 letters'), findsOneWidget);
        await t.enterText(find.byType(EditableText), 'fra');
        await t.pump(const Duration(milliseconds: 500));
        await UserListHarness.settle(t);
        await t.tap(find.text('frank'));
        await UserListHarness.settle(t);
        expect(find.text('Send a friend request to frank?'), findsOneWidget);
        expect(h.sent, isEmpty);
        await t.tap(find.text('Send'));
        await UserListHarness.settle(t);
        expect(h.sent.single.path, '/u/alice/requestFriend/9');
        expect(find.text('Friend request sent to frank'), findsOneWidget);
        await t.pump(const Duration(seconds: 5));
        await t.pumpAndSettle();
      });
    });
  }
}
