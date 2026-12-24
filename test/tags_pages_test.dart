import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/adaptive/adaptive_colour_slider.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/friends/friends_page.dart';
import 'package:trainlog_app/features/tags/tag_form.dart';
import 'package:trainlog_app/features/tags/tag_form_controller.dart';
import 'package:trainlog_app/features/tags/tag_page.dart';
import 'package:trainlog_app/features/tags/tag_page_controller.dart';
import 'package:trainlog_app/features/tags/tags_page.dart';
import 'package:trainlog_app/features/tags/tags_page_controller.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_user_lists.dart';
import 'user_list_harness.dart';

Map<String, dynamic> _tags() => tagListJson(
  [
    tagJson(
      members: [
        {'username': 'bob', 'status': 'accepted'},
      ],
    ),
    tagJson(uid: 2, name: 'Alps', isOwner: false, owner: 'carol'),
  ],
  invitations: [
    {'tag_id': 9, 'name': 'Balkans', 'colour': '#112233', 'owner': 'bob'},
  ],
  friends: ['bob', 'dave'],
);

Map<String, dynamic> _sharedWithBob(List<String> friends) => tagListJson([
  tagJson(
    members: [
      {'username': 'bob', 'status': 'accepted'},
    ],
  ),
], friends: friends);

/// The friends page is a web page, and a test has no web view: only the cookie
/// store is asked for, as nobody is signed in.
class _FakeWebView extends InAppWebViewPlatform {
  @override
  PlatformCookieManager createPlatformCookieManager(
    PlatformCookieManagerCreationParams params,
  ) => _FakeCookies(params);
}

class _FakeCookies extends PlatformCookieManager {
  _FakeCookies(super.params) : super.implementation();
}

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  group('controllers', () {
    late UserListHarness h;
    setUp(() async {
      h = UserListHarness(tags: _tags());
      await pumpEventQueue();
    });

    test('an own tag is deleted, a shared one is left', () async {
      final c = TagsPageController(h.tags);
      addTearDown(c.dispose);
      expect(await c.remove(c.tags.first), isTrue);
      expect(await c.remove(c.tags.last), isTrue);
      expect(h.sent.map((o) => o.path), [
        '/u/alice/delete_tag/1',
        '/u/alice/tag/2/leave',
      ]);
    });

    test('an older server: its web page is needed', () async {
      final old = UserListHarness()..isOld = true;
      await pumpEventQueue();
      final c = TagsPageController(old.tags);
      addTearDown(c.dispose);
      expect(c.needsWebPage, isTrue);
    });

    test('friends already in the tag are not offered', () async {
      final c = TagPageController(h.tags, 1, loadTrips: (_) async => const []);
      addTearDown(c.dispose);
      expect(c.invitableFriends, ['dave']);
      expect(await c.invite(['dave']), isTrue);
    });

    test('trips of other members are counted apart', () async {
      Set<int>? asked;
      final c = TagPageController(
        h.tags,
        1,
        loadTrips: (ids) async {
          asked = ids;
          return const <Trips>[];
        },
      );
      addTearDown(c.dispose);
      await pumpEventQueue();
      expect(asked, {10, 11});
      expect(c.otherTripCount, 2);
    });

    test('the form of a new tag', () async {
      final c = TagFormController(h.tags);
      addTearDown(c.dispose);
      expect(c.colour, '#3366cc');
      expect(c.canSave, isFalse);
      c.name = '  Night trains ';
      c.type = TagType.collection;
      expect(await c.save(), isTrue);
      expect(c.savedId, 7);
      expect((h.sent.single.data as Map)['name'], 'Night trains');
    });

    test('a refusal keeps the form open', () async {
      h.refusal = 'whatever';
      final c = TagFormController(h.tags, name: 'x');
      addTearDown(c.dispose);
      expect(await c.save(), isFalse);
      expect(c.failure, isNotNull);
      expect(c.isBusy, isFalse);
    });
  });

  test('colours', () {
    expect(tagColour('#ff8800'), const Color(0xFFFF8800));
    expect(tagColourCode(const Color(0xFFFF8800)), '#ff8800');
    expect(tagColour('red'), tagColour(''));
    expect(onTagColour(const Color(0xFFFFFF00)).computeLuminance() < 0.2, true);
    expect(onTagColour(const Color(0xFF000080)).computeLuminance() > 0.8, true);
  });

  for (final design in DesignLanguage.values) {
    final isIos = design == DesignLanguage.cupertino;

    group(design.name, () {
      Future<UserListHarness> invite(
        WidgetTester t,
        List<String> friends,
      ) async {
        InAppWebViewPlatform.instance = _FakeWebView();
        final h = UserListHarness(tags: _sharedWithBob(friends));
        await h.pump(t, design, const TagPage(tagId: 1));
        await t.tap(find.text('Invite Friends'));
        await t.pumpAndSettle();
        return h;
      }

      testWidgets('every friend invited: it says so', (t) async {
        await invite(t, ['bob']);
        expect(find.textContaining('All your friends'), findsOneWidget);
        await t.pump(const Duration(seconds: 5));
        await t.pumpAndSettle();
      });

      testWidgets('no friends: a way to the friends page', (t) async {
        final h = await invite(t, []);
        expect(find.textContaining('no friends on Trainlog'), findsOneWidget);
        await t.tap(find.text('Add Friends'));
        await t.pumpAndSettle();
        expect(find.byType(FriendsPage), findsOneWidget);

        // A friend made there can be invited at once.
        h.tagsJson = _sharedWithBob(['dave']);
        t.state<NavigatorState>(find.byType(Navigator).first).pop();
        await UserListHarness.settle(t);
        await t.tap(find.text('Invite Friends'));
        await t.pumpAndSettle();
        expect(find.text('dave'), findsOneWidget);
      });

      testWidgets('the list: invitations, tags, accept', (t) async {
        final h = UserListHarness(tags: _tags());
        List<AppPrimaryAction>? actions;
        await h.pump(
          t,
          design,
          Scaffold(body: TagsPage(onPrimaryActionsReady: (a) => actions = a)),
        );
        expect(find.text('Japan 2025'), findsOneWidget);
        expect(find.text('Alps'), findsOneWidget);
        expect(find.text('Balkans'), findsOneWidget);
        expect(actions?.length, isIos ? null : 1);
        await t.tap(find.text('Accept'));
        await UserListHarness.settle(t);
        expect(h.sent.single.path, '/u/alice/tag/9/respond');
      });

      testWidgets('no tag', (t) async {
        final h = UserListHarness();
        await h.pump(
          t,
          design,
          Scaffold(body: TagsPage(onPrimaryActionsReady: (_) {})),
        );
        expect(t.takeException(), isNull);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(CupertinoActivityIndicator), findsNothing);
      });

      testWidgets('a tag: members, delete after a confirmation', (t) async {
        final h = UserListHarness(tags: _tags());
        await h.pump(t, design, const TagPage(tagId: 1));
        expect(find.text('Japan 2025'), findsOneWidget);
        expect(find.text('bob'), findsOneWidget);
        await t.tap(
          isIos ? find.byIcon(AdaptiveIcons.delete) : find.byTooltip('Delete'),
        );
        await t.pumpAndSettle();
        expect(h.sent, isEmpty);
        await t.tap(find.text('Delete').last);
        await UserListHarness.settle(t);
        expect(h.sent.single.path, '/u/alice/delete_tag/1');
      });

      testWidgets('the form creates a tag', (t) async {
        final h = UserListHarness();
        int? saved;
        await h.pump(
          t,
          design,
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => saved = await showTagForm(context),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        await t.enterText(find.byType(EditableText).first, 'Night trains');
        await t.tap(
          find.byKey(ValueKey('tag-colour-${TagFormController.colours[3]}')),
        );
        await t.pump();
        expect(find.text('Hue'), findsNothing);
        await t.tap(find.byKey(const ValueKey('tag-colour-custom')));
        await t.pump();
        // Each slider says what it changes, and changes it.
        expect(find.text('Hue'), findsOneWidget);
        expect(find.text('Lightness'), findsOneWidget);
        await t.ensureVisible(
          find.byKey(const ValueKey('tag-colour-lightness')),
        );
        await t.pump();
        final track = t.getRect(
          isIos ? find.byType(lg.GlassSlider).first : find.byType(Slider).first,
        );
        // From the thumb: the iOS slider is only dragged by it, or its track.
        final hue = t
            .widget<AdaptiveColourSlider>(
              find.byKey(const ValueKey('tag-colour-hue')),
            )
            .value;
        await t.dragFrom(
          Offset(track.left + 15 + (track.width - 30) * hue, track.center.dy),
          const Offset(60, 0),
        );
        await t.pump();
        expect(t.takeException(), isNull);
        await t.tap(isIos ? find.byTooltip('Save') : find.text('Save'));
        await UserListHarness.settle(t);
        expect(saved, 7);
        final sent = h.sent.single.data as Map;
        expect(sent['name'], 'Night trains');
        expect(TagFormController.colours, isNot(contains(sent['colour'])));
      });
    });
  }
}
