import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/tags/tag_page.dart';
import 'package:trainlog_app/features/tags/tag_picker_controller.dart';
import 'package:trainlog_app/features/tags/trip_tags_field.dart';
import 'package:trainlog_app/features/tickets/ticket_page.dart';
import 'package:trainlog_app/features/tickets/ticket_picker_controller.dart';
import 'package:trainlog_app/features/tickets/trip_tickets_field.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_sections.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/utils/date_utils.dart';

import 'fake_user_lists.dart';
import 'user_list_harness.dart';

Map<String, dynamic> _pass(int uid, int month, String state) => ticketJson(
  uid: uid,
  name: 'Pass $month',
  state: state,
  more: {
    'valid_from': '2025-0$month-01',
    'valid_until': '2025-0$month-28',
    'operator': 'DB',
  },
);

UserListHarness _harness() => UserListHarness(
  tags: tagListJson([
    tagJson(),
    tagJson(uid: 2, name: 'Night trains', tripIds: [99]),
  ]),
  tickets: ticketListJson(
    [
      _pass(1, 4, 'expired'),
      _pass(2, 5, 'valid'),
      ticketJson(
        uid: 3,
        name: 'Single',
        state: 'used',
        more: {'valid_on': '2025-02-02'},
      ),
      ticketJson(uid: 4, name: 'Voucher', state: 'active'),
    ],
    trips: {
      '10': [
        {'ticket_id': 1, 'share': 12.5},
      ],
    },
  ),
);

Trips _trip() => Trips(
  uid: '10',
  username: 'alice',
  originStation: 'Lyon',
  destinationStation: 'Paris',
  startDatetime: DateTime(2025, 4, 3, 8),
  endDatetime: DateTime(2025, 4, 3, 10),
  estimatedTripDuration: 7200,
  tripLength: 427000,
  operatorName: 'DB',
  countries: '{"FR": 427000}',
  lineName: 'TGV',
  created: DateTime(2025),
  lastModified: DateTime(2025),
  type: VehicleType.train,
  path: '',
  visibility: TripVisibility.private,
);

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  group('ticket', () {
    Ticket of(Map<String, dynamic> more) =>
        Ticket.fromJson(ticketJson(more: more));
    test('a pass covers its first and last day', () {
      final pass = Ticket.fromJson(_pass(1, 4, 'expired'));
      expect(pass.covers(DateTime(2025, 4, 1, 6)), isTrue);
      expect(pass.covers(DateTime(2025, 4, 28, 23, 59)), isTrue);
      expect(pass.covers(DateTime(2025, 4, 29)), isFalse);
      expect(pass.covers(DateTime(2025, 3, 31)), isFalse);
    });
    test('a spent card covers nothing', () {
      expect(of({'uses': 5, 'used': 4}).covers(DateTime(2025)), isTrue);
      expect(of({'uses': 5, 'used': 5}).covers(DateTime(2025)), isFalse);
    });
    test('one is suggested only when no other fits', () {
      TicketList list(List<Map<String, dynamic>> t) =>
          TicketList.fromJson(ticketListJson(t));
      final day = DateTime(2025, 4, 3);
      final one = list([_pass(1, 4, 'expired'), _pass(2, 5, 'valid')]);
      expect(one.suggestedFor(day, ['db'])?.uid, 1);
      expect(one.suggestedFor(day, ['SNCF']), isNull);
      expect(one.suggestedFor(day, []), isNull);
      expect(one.suggestedFor(null, ['DB']), isNull);
      final two = list([_pass(1, 4, 'expired'), _pass(2, 4, 'expired')]);
      expect(two.suggestedFor(day, ['DB']), isNull);
    });
  });

  group('form', () {
    test('a saved trip sends its lists only once changed', () {
      final form = TripFormModel()
        ..initTicketsAndTags(ticketIds: [1], tagIds: [2]);
      expect(form.toTripColumns().containsKey('ticket_ids'), isFalse);
      form.setTicketIds([1]);
      expect(form.toTripColumns().containsKey('ticket_ids'), isFalse);
      form
        ..setTicketIds([3, 1])
        ..setTagIds([]);
      expect(form.toTripColumns()['ticket_ids'], [3, 1]);
      expect(form.toTripColumns()['tag_ids'], isEmpty);
      expect(form.hasBeenChanged, isTrue);
    });

    test('a copy sends those of its original', () {
      final form = TripFormModel()
        ..initTicketsAndTags(ticketIds: [1], tagIds: null, asEdited: true);
      expect(form.toTripColumns()['ticket_ids'], [1]);
      expect(form.toTripColumns().containsKey('tag_ids'), isFalse);
    });

    test('the next leg keeps the tags and the passes still valid', () {
      final tickets = TicketList.fromJson(
        ticketListJson([
          _pass(1, 4, 'expired'),
          _pass(2, 5, 'valid'),
          ticketJson(uid: 3, more: {'valid_on': '2025-04-03'}),
        ]),
      );
      final model = TripFormModel()
        ..dateType = DateType.date
        ..departureDayDateOnly = DateTime(2025, 4, 3)
        ..setTicketIds([3, 2, 1])
        ..setTagIds([5]);
      final routing = TrainlogWebPageController();
      addTearDown(routing.dispose);
      final wizard = AddTripWizardController(
        model: model,
        routingController: routing,
        insertTrip: (_) async {},
        deletePreRecords: (_) async {},
      );
      addTearDown(wizard.dispose);
      final next = wizard.continuationModel(tickets: tickets);
      expect(next.ticketIds, [1]);
      expect(next.tagIds, [5]);
      expect(next.hasBeenChanged, isFalse);
    });
  });

  group('pickers', () {
    test('tickets: by day, then current, then past when asked for', () async {
      final h = _harness();
      await pumpEventQueue();
      final c = TicketPickerController(
        h.tickets,
        selected: const [],
        day: DateTime(2025, 4, 3),
      );
      addTearDown(c.dispose);
      List<int> ids(List<Ticket> t) => [for (final x in t) x.uid];
      // The voucher has no date: it can be used that day too.
      expect(ids(c.ofTheDay), [1, 4]);
      expect(ids(c.current), [2]);
      expect(c.others, isEmpty);
      expect(c.canShowPast, isTrue);
      c.showPast();
      expect(ids(c.others), [3]);
      c.query = 'voucher';
      expect(ids(c.ofTheDay), [4]);
      // Whatever the case and the accents.
      c.query = ' VOUCHÉR ';
      expect(ids(c.ofTheDay), [4]);
      c.query = 'voucher';
      c.toggle(c.ofTheDay.single);
      c.query = 'pass 4';
      c.toggle(c.ofTheDay.single);
      expect(c.selected, [4, 1]);
    });

    test('tags: creates one from the text, and selects it', () async {
      final h = _harness();
      await pumpEventQueue();
      final c = TagPickerController(h.tags, selected: const [1]);
      addTearDown(c.dispose);
      c.query = ' night TRAINS ';
      expect(c.tags.single.uid, 2);
      expect(c.canCreate, isFalse);
      c.query = 'Alps';
      expect(c.canCreate, isTrue);
      expect(await c.create(), isTrue);
      expect(h.sent.single.path, endsWith('/submit_tag'));
      expect(c.selected, [1, 7]);
    });
  });

  for (final design in DesignLanguage.values) {
    group(design.name, () {
      Future<void> close(WidgetTester t) async {
        await t.tap(
          design == DesignLanguage.material
              ? find.text('Done')
              : find.byTooltip('Close'),
        );
        await t.pumpAndSettle();
      }

      Future<TripFormModel> pumpForm(
        WidgetTester t, {
        TripFormModel? form,
      }) async {
        final model =
            form ??
            (TripFormModel()
              ..dateType = DateType.date
              ..departureDayDateOnly = DateTime(2025, 4, 3)
              ..selectedOperators = ['DB']);
        await _harness().pump(
          t,
          design,
          Scaffold(
            body: ListView(
              children: const [TripTagsField(), TripTicketsField()],
            ),
          ),
          providers: [ChangeNotifierProvider.value(value: model)],
        );
        return model;
      }

      testWidgets('form: picks tags and tickets, takes a suggestion', (
        t,
      ) async {
        final model = await pumpForm(t);
        await t.tap(find.byKey(const ValueKey('suggested-ticket')));
        await t.pumpAndSettle();
        expect(model.ticketIds, [1]);
        expect(find.byKey(const ValueKey('suggested-ticket')), findsNothing);

        await t.tap(find.byKey(const ValueKey('add-trip-tag')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('pick-tag-2')));
        await t.pumpAndSettle();
        await close(t);
        expect(model.tagIds, [2]);

        await t.tap(find.byKey(const ValueKey('add-trip-ticket')));
        await t.pumpAndSettle();
        await t.ensureVisible(find.byKey(const ValueKey('pick-ticket-2')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('pick-ticket-2')));
        await t.pumpAndSettle();
        await close(t);
        expect(model.ticketIds, [1, 2]);
      });

      testWidgets('form: not offered while those of the trip are unknown', (
        t,
      ) async {
        await pumpForm(
          t,
          form: TripFormModel()
            ..initTicketsAndTags(ticketIds: null, tagIds: null),
        );
        expect(find.byKey(const ValueKey('add-trip-tag')), findsNothing);
        expect(find.byKey(const ValueKey('add-trip-ticket')), findsNothing);
      });

      testWidgets('trip sheet: shows them, and changes the tags', (t) async {
        final h = _harness();
        await h.pump(
          t,
          design,
          Scaffold(
            body: SingleChildScrollView(
              child: TripDetailsSections(trip: _trip()),
            ),
          ),
        );
        expect(find.byKey(const ValueKey('trip-tag-1')), findsOneWidget);
        expect(find.byKey(const ValueKey('trip-tag-2')), findsNothing);
        expect(find.textContaining(RegExp(r'12\.5.* for this trip')), findsOneWidget);

        await t.ensureVisible(find.byKey(const ValueKey('add-trip-tag')));
        await t.tap(find.byKey(const ValueKey('add-trip-tag')));
        await t.pumpAndSettle();
        for (final id in [1, 2]) {
          await t.tap(find.byKey(ValueKey('pick-tag-$id')));
          await t.pumpAndSettle();
        }
        await close(t);
        await UserListHarness.settle(t);
        expect(
          [for (final r in h.sent) r.path.split('/').last],
          ['attach_tag', 'detach_tag'],
        );
        // A tag gone meanwhile then answers 403, not an expired session.
        expect(
          [for (final r in h.sent) r.queryParameters['fromApp']],
          ['true', 'true'],
        );
        expect(
          [for (final r in h.sent) r.data],
          [
            for (final id in [2, 1])
              {
                'tag_id': id,
                'trip_ids': [10],
              },
          ],
        );

        await t.ensureVisible(find.byKey(const ValueKey('trip-ticket-1')));
        await t.tap(find.byKey(const ValueKey('trip-ticket-1')));
        await t.pumpAndSettle();
        expect(find.byType(TicketPage), findsOneWidget);
        expect(find.byType(TagPage), findsNothing);
      });
    });
  }
}
