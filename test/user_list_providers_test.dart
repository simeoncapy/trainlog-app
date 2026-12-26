import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/data/user_lists_store.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/core/providers/user_list_provider.dart';
import 'package:trainlog_app/core/services/api/session_expiry.dart';
import 'package:trainlog_app/core/services/api/tags_api.dart';
import 'package:trainlog_app/core/services/api/tickets_api.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/core/services/api/user_list_api.dart';

import 'fake_trainlog_server.dart';
import 'fake_user_lists.dart';

TrainlogHttpClient _client(FakeAdapter adapter) {
  final client = TrainlogHttpClient()..dio.httpClientAdapter = adapter;
  client.dio.interceptors.add(
    SessionExpiryInterceptor(({required bool background}) {}),
  );
  return client;
}

ResponseBody _json(Object body, [int status = 200]) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody _html() => ResponseBody.fromString(
  '<html>',
  200,
  headers: {
    Headers.contentTypeHeader: ['text/html; charset=utf-8'],
  },
);

void main() {
  group('models', () {
    test('a tag list', () {
      final list = TagList.fromJson(
        tagListJson(
          [
            tagJson(
              members: [
                {'username': 'bob', 'status': 'accepted'},
                {'username': 'carol', 'status': 'pending'},
              ],
            ),
            tagJson(uid: 2, type: 'collection', tripIds: [11]),
          ],
          invitations: [
            {'tag_id': 9, 'name': 'Alps', 'colour': '#112233', 'owner': 'bob'},
          ],
          friends: ['bob'],
        ),
      );
      expect(list.tags.first.type, TagType.voyage);
      expect(list.tags.last.type, TagType.collection);
      expect(list.tags.first.duration, const Duration(hours: 2));
      expect(list.tags.first.members.map((m) => m.accepted), [true, false]);
      expect(list.ofTrip(10).map((t) => t.uid), [1]);
      expect(list.ofTrip(11).map((t) => t.uid), [1, 2]);
      expect(list.invitations.single.tagId, 9);
    });

    test('an older tag without uuid or colour is still read', () {
      final list = TagList.fromJson(
        tagListJson(
          [
            {...tagJson(), 'uuid': null, 'colour': null},
          ],
          invitations: [
            {'tag_id': 9, 'name': 'Alps', 'colour': null, 'owner': 'bob'},
          ],
        ),
      );
      expect(list.tags.single.uuid, isNull);
      expect(list.tags.single.colour, fallbackTagColour);
      expect(list.invitations.single.colour, fallbackTagColour);
    });

    test('the kind of a ticket follows from its fields', () {
      Ticket ticket(Map<String, dynamic> more) =>
          Ticket.fromJson(ticketJson(more: more));
      expect(ticket({}).kind, TicketKind.single);
      expect(ticket({'valid_on': '2025-04-01'}).kind, TicketKind.single);
      expect(ticket({'valid_until': '2025-04-01'}).kind, TicketKind.pass);
      expect(
        ticket({'uses': 10, 'valid_until': '2025-04-01'}).kind,
        TicketKind.clippingCard,
      );
    });

    test("a trip's tickets keep the server's order, main one first", () {
      final list = TicketList.fromJson(
        ticketListJson(
          [ticketJson(uid: 1), ticketJson(uid: 2)],
          trips: {
            '10': [
              {'ticket_id': 2, 'share': 12.5},
              {'ticket_id': 1, 'share': 3},
            ],
          },
        ),
      );
      expect(list.ofTrip(10).map((t) => t.uid), [2, 1]);
      expect(list.shares[10]!.first.amount, 12.5);
      expect(list.ofTrip(11), isEmpty);
    });
  });

  group('provider', () {
    late FakeAdapter server;
    late FakeUserListsStore store;
    late TagsProvider tags;
    late List<RequestOptions> requests;

    setUp(() {
      requests = [];
      store = FakeUserListsStore();
      server = FakeAdapter((o) {
        requests.add(o);
        return _json(tagListJson([tagJson()]));
      });
      tags = TagsProvider(store: store);
    });

    tearDown(() => tags.dispose());

    void signIn({String? username = 'alice', int tripsRevision = 0}) =>
        tags.updateDeps(
          api: TagsApi(_client(server)),
          username: username,
          tripsRevision: tripsRevision,
        );

    test('fetches at sign-in and keeps a local copy', () async {
      signIn();
      await pumpEventQueue();
      expect(requests.single.path, '/u/alice/tag_list');
      expect(requests.single.queryParameters, {'fromApp': 'true'});
      expect(tags.list.tags.single.name, 'Japan 2025');
      expect(tags.error, isNull);
      expect(store.saved['tags']!.$1, 'alice');
    });

    test('offline: shows the local copy and says so', () async {
      store.saved['tags'] = ('alice', tagListJson([tagJson(name: 'Old')]));
      server.handler = null;
      signIn();
      await pumpEventQueue();
      expect(tags.list.tags.single.name, 'Old');
      expect(tags.error, UserListError.offline);
    });

    test("never shows another user's copy", () async {
      store.saved['tags'] = ('bob', tagListJson([tagJson()]));
      server.handler = null;
      signIn();
      await pumpEventQueue();
      expect(tags.hasData, isFalse);
    });

    test('an older server answers with its web page', () async {
      server.handler = (_) => _html();
      signIn();
      await pumpEventQueue();
      expect(tags.error, UserListError.serverTooOld);
    });

    test('an expired session', () async {
      server.handler = (o) => redirectTo('/login?next=${o.path}');
      signIn();
      await pumpEventQueue();
      expect(tags.error, UserListError.sessionExpired);
    });

    test('signing out clears the list and its copy', () async {
      signIn();
      await pumpEventQueue();
      signIn(username: null);
      await pumpEventQueue();
      expect(tags.hasData, isFalse);
      expect(store.saved, isEmpty);
    });

    test('reads again once trips changed, not when they are first loaded',
        () async {
      signIn();
      await pumpEventQueue();
      signIn(tripsRevision: 1);
      await pumpEventQueue();
      expect(requests, hasLength(1));
      signIn(tripsRevision: 2);
      await pumpEventQueue();
      expect(requests, hasLength(2));
    });

    test('a refresh asked during another one runs after it', () async {
      signIn();
      await pumpEventQueue();
      final first = tags.refresh();
      await Future<void>.delayed(Duration.zero); // The first is on its way.
      final second = tags.refresh();
      await Future.wait([first, second]);
      expect(requests, hasLength(3));
    });

    test('a change is sent, then the list is read again', () async {
      signIn();
      await pumpEventQueue();
      server.handler = (o) {
        requests.add(o);
        return o.method == 'POST'
            ? _json({'success': true, 'message': null, 'uid': 7})
            : _json(tagListJson([tagJson(), tagJson(uid: 7)]));
      };
      final uid = await tags.create(
        name: 'Night trains',
        colour: '#123456',
        type: TagType.collection,
      );
      expect(uid, 7);
      expect(requests[1].path, '/u/alice/submit_tag');
      expect(requests[1].queryParameters, {'fromApp': 'true'});
      expect(requests[1].data, {
        'name': 'Night trains',
        'colour': '#123456',
        'type': 'collection',
      });
      expect(tags.list.byId(7), isNotNull);
    });

    test("a refused change throws with the server's reason", () async {
      signIn();
      await pumpEventQueue();
      server.handler = (o) =>
          _json({'success': false, 'message': 'tagInviteNotFriend'}, 400);
      await expectLater(
        tags.invite(1, ['mallory']),
        throwsA(
          isA<UserListActionException>().having(
            (e) => e.code,
            'code',
            'tagInviteNotFriend',
          ),
        ),
      );
    });

    test('a change done while the refresh fails is still done', () async {
      signIn();
      await pumpEventQueue();
      server.handler = (o) => o.method == 'POST'
          ? _json({'success': true, 'message': null})
          : _json({}, 500);
      await tags.delete(1);
      expect(tags.error, UserListError.failed);
    });
  });

  test('a ticket is sent as the website form does', () async {
    late RequestOptions sent;
    final tickets = TicketsProvider(store: FakeUserListsStore());
    addTearDown(tickets.dispose);
    tickets.updateDeps(
      api: TicketsApi(
        _client(
          FakeAdapter((o) {
            if (o.method != 'POST') return _json(ticketListJson([]));
            sent = o;
            return _json({'success': true, 'uid': 5});
          }),
        ),
      ),
      username: 'alice',
      tripsRevision: 0,
    );
    final uid = await tickets.save(
      TicketDraft(
        name: 'Interrail',
        price: 300.5,
        currency: 'EUR',
        purchasingDate: DateTime(2025, 3, 1, 23),
        validFrom: DateTime(2025, 4, 1),
        validUntil: DateTime(2025, 4, 30),
        autoRenew: true,
        secondaryOperators: ['SNCF', 'DB'],
        countryCodes: ['FR', 'DE'],
      ),
    );
    expect(uid, 5);
    expect(sent.path, '/u/alice/save_ticket');
    expect(sent.data, {
      'name': 'Interrail',
      'price': 300.5,
      'currency': 'EUR',
      'purchasing_date': '2025-03-01',
      'valid_from': '2025-04-01',
      'valid_until': '2025-04-30',
      'auto_renew': '1',
      'secondary_operators': 'SNCF, DB',
      'active_countries[]': ['FR', 'DE'],
    });
  });

  test('the local store, on the table of the migration', () async {
    sqfliteFfiInit();
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    await db.execute(
      File('assets/migrations/0004_user_lists.sql').readAsStringSync(),
    );
    final store = UserListsStore(database: () async => db);
    expect(await store.load('tags', 'alice'), isNull);
    await store.save('tags', 'alice', {'a': 1});
    await store.save('tags', 'alice', {'a': 2});
    expect(await store.load('tags', 'alice'), {'a': 2});
    expect(await store.load('tags', 'bob'), isNull);
    await store.clear('tags');
    expect(await store.load('tags', 'alice'), isNull);
  });
}
