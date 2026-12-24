import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/ticket_period.dart';
import 'package:trainlog_app/features/tickets/ticket_form.dart';
import 'package:trainlog_app/features/tickets/ticket_form_controller.dart';
import 'package:trainlog_app/features/tickets/ticket_page.dart';
import 'package:trainlog_app/features/tickets/ticket_page_controller.dart';
import 'package:trainlog_app/features/tickets/tickets_page.dart';
import 'package:trainlog_app/features/tickets/tickets_page_controller.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_user_lists.dart';
import 'user_list_harness.dart';

Map<String, dynamic> _pass(int uid, int month, String state) => ticketJson(
  uid: uid,
  name: 'Deutschlandticket',
  state: state,
  more: {
    'price': 63.0,
    'user_price': 63.0,
    'valid_from': '2025-0$month-01',
    'valid_until': '2025-0$month-${month == 4 ? 30 : 31}',
    'operator': 'DB',
    'auto_renew': true,
  },
);

Map<String, dynamic> _tickets() => ticketListJson(
  [
    _pass(2, 5, 'valid'),
    _pass(1, 4, 'expired'),
    ticketJson(
      uid: 3,
      name: 'Old card',
      state: 'used',
      more: {'uses': 5, 'used': 5},
    ),
  ],
  groups: [
    {
      'name': 'Deutschlandticket',
      'live': true,
      'spent': 126.0,
      'trips': 9,
      'km': 1200000,
      'per_trip': 14.0,
      'per_km': 0.105,
      'countries': 'DE',
      'secondary_operators': const <String>[],
      'operators': ['DB'],
      'ticket_ids': [2, 1],
      'mixed': const <String>[],
      'mixed_names': false,
    },
    {
      'name': 'Old card',
      'live': false,
      'spent': 300.0,
      'trips': 5,
      'km': 0,
      'per_trip': null,
      'per_km': null,
      'countries': null,
      'secondary_operators': const <String>[],
      'operators': const <String>[],
      'ticket_ids': [3],
      'mixed': const <String>[],
      'mixed_names': false,
    },
  ],
);

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  group('TicketPeriod', () {
    test('a month from the 31st ends on the last day it can', () {
      final p = TicketPeriod.months(DateTime(2025, 1, 31), 1);
      expect(p.from, DateTime(2025, 1, 31));
      expect(p.until, DateTime(2025, 2, 27));
    });

    test('days cross the change to summer time', () {
      final p = TicketPeriod.days(DateTime(2025, 3, 29), 7);
      expect(p.until, DateTime(2025, 4, 4));
      expect(p.days, 7);
    });
  });

  group('controllers', () {
    late UserListHarness h;
    setUp(() async {
      h = UserListHarness(tickets: _tickets());
      await pumpEventQueue();
    });

    TicketFormController form({
      TicketFormMode mode = TicketFormMode.create,
      Ticket? ticket,
      TicketGroup? group,
    }) {
      final c = TicketFormController(
        h.tickets,
        mode: mode,
        ticket: ticket,
        group: group,
        today: DateTime(2025, 5, 20),
      );
      addTearDown(c.dispose);
      return c;
    }

    test('current and past groups', () {
      final c = TicketsPageController(h.tickets);
      addTearDown(c.dispose);
      expect(c.currentGroups.single.name, 'Deutschlandticket');
      expect(c.pastGroups.single.name, 'Old card');
      expect(c.latestOf(c.currentGroups.single)?.uid, 2);
    });

    test('a new ticket says what it lacks', () async {
      final c = form();
      expect(c.error, TicketFormError.name);
      c.name = 'Day pass';
      expect(c.error, TicketFormError.price);
      c.priceText = '12,50';
      expect(c.error, isNull);
      c.kind = TicketKind.pass;
      expect(c.error, TicketFormError.period);
      c.setLength(PassLength.sevenDays);
      expect(c.isTooShortToRenew, isTrue);
      c.validUntil = DateTime(2025, 5, 1);
      expect(c.error, TicketFormError.period);
      c.kind = TicketKind.clippingCard;
      expect(c.error, TicketFormError.uses);
      c.usesText = '10';
      expect(await c.save(), isTrue);
      final sent = h.sent.single.data as Map;
      expect(sent['price'], 12.5);
      expect(sent['uses'], 10);
      expect(sent.containsKey('valid_until'), isFalse);
    });

    test('a renewal takes the next month and is a new ticket', () async {
      final c = form(
        mode: TicketFormMode.renew,
        ticket: h.tickets.list.byId(2),
      );
      expect(c.validFrom, DateTime(2025, 6, 1));
      expect(c.validUntil, DateTime(2025, 6, 30));
      expect(await c.save(), isTrue);
      expect(h.sent.single.path, '/u/alice/save_ticket');
      expect((h.sent.single.data as Map).containsKey('ticket_id'), isFalse);
    });

    test('"edit all" sends only what was changed', () async {
      final c = form(
        mode: TicketFormMode.editGroup,
        ticket: h.tickets.list.byId(2),
        group: h.tickets.list.groups.first,
      );
      c.product = 'D-Ticket';
      expect(await c.save(), isTrue);
      expect(h.sent.single.path, contains('/edit_group'));
      expect((h.sent.single.data as Map)['changed[]'], ['product']);
    });

    test('the brands of the server and of the tickets', () async {
      expect(await form().loadBrands(), ['Deutschlandticket']);
    });

    test('the page follows its group when the ticket opened goes', () async {
      final c = TicketPageController(
        h.tickets,
        2,
        loadTrips: (_) async => const <Trips>[],
      );
      addTearDown(c.dispose);
      h.ticketsJson = ticketListJson([_pass(1, 4, 'expired')]);
      expect(await c.delete(c.latest!), isTrue);
      expect(c.group?.ticketIds, [1]);
    });
  });

  for (final design in DesignLanguage.values) {
    final isIos = design == DesignLanguage.cupertino;

    group(design.name, () {
      testWidgets('the list: a row per group, current then past', (t) async {
        final h = UserListHarness(tickets: _tickets());
        List<AppPrimaryAction>? actions;
        await h.pump(
          t,
          design,
          Scaffold(
            body: TicketsPage(onPrimaryActionsReady: (a) => actions = a),
          ),
        );
        expect(find.text('Deutschlandticket'), findsOneWidget);
        expect(
          t.getTopLeft(find.text('Deutschlandticket')).dy,
          lessThan(t.getTopLeft(find.text('Old card')).dy),
        );
        expect(actions?.length, isIos ? null : 1);
        await t.tap(find.text('Deutschlandticket'));
        await UserListHarness.settle(t);
        expect(find.byType(TicketPage), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      Future<void> openTicket(WidgetTester t) async {
        final h = UserListHarness(tickets: _tickets());
        await h.pump(t, design, const TicketPage(ticketId: 2));
      }

      testWidgets('a ticket: the pencil edits it', (t) async {
        await openTicket(t);
        await t.tap(find.byIcon(AdaptiveIcons.edit).first);
        await t.pumpAndSettle();
        expect(find.text('Edit All'), findsWidgets);
      });

      testWidgets('a ticket: its menu renews it', (t) async {
        await openTicket(t);
        await t.tap(
          isIos
              ? find.byIcon(AdaptiveIcons.other).first
              // The first ones are those of the renewals.
              : find.byTooltip('Show menu').last,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Renew'));
        await t.pumpAndSettle();
        expect(find.text('Renew Ticket'), findsOneWidget);
      });

      testWidgets('the form: each kind has its own fields', (t) async {
        final h = UserListHarness(tickets: _tickets());
        int? saved;
        await h.pump(
          t,
          design,
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => saved = await showTicketForm(context),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        Finder field(String key) => find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(EditableText),
        );
        await t.enterText(field('ticket-name'), 'Ten rides');
        await t.enterText(field('ticket-price'), '20');
        final kinds = TicketKind.values.length;
        expect(kinds, 3);
        expect(find.byKey(const ValueKey('ticket-uses')), findsNothing);
        await t.ensureVisible(find.text('Clipping card'));
        await t.pumpAndSettle();
        await t.tap(find.text('Clipping card'));
        await t.pumpAndSettle();
        await t.ensureVisible(field('ticket-uses'));
        await t.enterText(field('ticket-uses'), '10');
        await t.pumpAndSettle();
        await t.tap(isIos ? find.byTooltip('Save') : find.text('Save'));
        await UserListHarness.settle(t);
        expect(saved, 7);
        expect((h.sent.single.data as Map)['uses'], 10);
      });
    });
  }
}
