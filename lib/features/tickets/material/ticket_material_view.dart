import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/features/tickets/ticket_actions.dart';
import 'package:trainlog_app/features/tickets/ticket_form.dart';
import 'package:trainlog_app/features/tickets/ticket_form_controller.dart';
import 'package:trainlog_app/features/tickets/ticket_page_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_app_bar.dart';
import 'package:trainlog_app/ui/models/country_view.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/ticket_logo.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/user_lists/material/form_save_page.dart';
import 'package:trainlog_app/widgets/user_lists/material/linked_trips_material.dart';
import 'package:trainlog_app/widgets/user_lists/material/tile_card.dart';

/// A ticket on Android: what it cost, its renewals, then its trips.
class TicketMaterialView extends StatelessWidget {
  const TicketMaterialView({super.key});

  Future<void> _delete(BuildContext context, Ticket ticket) async {
    final page = context.read<TicketPageController>();
    if (!await confirmDeleteTicket(context, ticket)) return;
    final done = await page.delete(ticket);
    if (!context.mounted) return;
    if (!done) return showUserListFailure(context, page);
    if (page.group == null) unawaited(Navigator.of(context).maybePop());
  }

  Future<void> _toggle(BuildContext context, Ticket ticket) async {
    final page = context.read<TicketPageController>();
    final done = await page.toggleActive(ticket);
    if (!done && context.mounted) showUserListFailure(context, page);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final page = context.watch<TicketPageController>();
    final group = page.group;
    final latest = page.latest;
    void back() => Navigator.of(context).pop();

    if (group == null || latest == null) {
      return Scaffold(
        appBar: AdaptiveAppBar(title: '', onBack: back),
        body: PageMessage(loc.noData),
      );
    }

    final several = page.tickets.length > 1;
    final perTrip = group.pricePerTrip, perKm = group.pricePerKm;
    final operators = [...group.operators, ...group.secondaryOperators];
    final notes = latest.notes;
    void edit() => several
        ? showTicketForm(
            context,
            mode: TicketFormMode.editGroup,
            ticket: latest,
            group: group,
          )
        : showTicketForm(context, mode: TicketFormMode.edit, ticket: latest);

    final header = [
      Row(
        children: [
          TicketLogo(ticket: latest, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${latest.kind.label(loc)} · ${latest.summary(context)}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      TripFormCard(
        children: [
          _value(
            context,
            loc.ticketSpent,
            formatMoney(context, group.spent, page.userCurrency),
          ),
          if (perTrip != null)
            _value(
              context,
              loc.ticketPerTrip,
              formatMoney(context, perTrip, page.userCurrency),
            ),
          if (perKm != null)
            _value(
              context,
              loc.ticketPerKm,
              formatMoney(context, perKm, page.userCurrency),
            ),
          if (group.length > 0)
            _value(
              context,
              loc.distance,
              '${formatNumber(context, (group.length / 1000).round())} km',
            ),
          if (operators.isNotEmpty)
            _value(context, loc.operator, operators.join(', ')),
          if (group.countryCodes.isNotEmpty)
            _value(
              context,
              loc.tripsSearchFilterCountries,
              [
                for (final code in group.countryCodes)
                  countryDetailOf(code, context).name,
              ].join(', '),
            ),
          if (notes != null) _value(context, loc.addTripNotes, notes),
        ],
      ),
      const SizedBox(height: 20),
      if (several) ...[
        TripFormSectionLabel(loc.ticketHistoryTitle),
        const SizedBox(height: 8),
        TileCard(
          children: [
            for (final ticket in page.tickets) _renewal(context, loc, ticket),
          ],
        ),
        const SizedBox(height: 20),
      ],
      page.trips.isEmpty
          ? Text(loc.ticketNoTrips)
          : TripFormSectionLabel(loc.menuTripsTitle),
    ];

    return Scaffold(
      appBar: AdaptiveAppBar(
        title: group.name,
        onBack: back,
        materialActions: [
          IconButton(
            icon: Icon(AdaptiveIcons.edit),
            tooltip: several ? loc.ticketEditAll : loc.tripsDetailsEditButton,
            onPressed: edit,
          ),
          PopupMenuButton<VoidCallback>(
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => showTicketForm(
                  context,
                  mode: TicketFormMode.renew,
                  ticket: latest,
                ),
                child: Text(loc.ticketRenew),
              ),
              if (latest.hasManualSwitch)
                PopupMenuItem(
                  value: () => _toggle(context, latest),
                  child: Text(
                    latest.state == TicketState.active
                        ? loc.ticketSwitchOff
                        : loc.ticketSwitchOn,
                  ),
                ),
              if (!several)
                PopupMenuItem(
                  value: () => _delete(context, latest),
                  child: Text(loc.deleteButton),
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverList.list(children: header),
            ),
            SliverList.builder(
              itemCount: page.trips.length,
              itemBuilder: (context, i) {
                final trip = page.trips[i];
                final share = page.shareOf(trip);
                return LinkedTripTile(
                  key: ValueKey('trip-${trip.uid}'),
                  trip: trip,
                  amount: share == null
                      ? null
                      : formatMoney(context, share.amount, share.currency),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _value(BuildContext context, String title, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _renewal(BuildContext context, AppLocalizations loc, Ticket ticket) =>
      ListTile(
        key: ValueKey('renewal-${ticket.uid}'),
        contentPadding: const EdgeInsets.only(left: 16),
        title: Text(ticket.validity(context) ?? ticket.name),
        subtitle: Text(
          '${ticket.state.label(loc)} · '
          '${formatMoney(context, ticket.price, ticket.currency)} · '
          '${loc.addTripOperatorTripCount(ticket.tripCount)}',
        ),
        onTap: () =>
            showTicketForm(context, mode: TicketFormMode.edit, ticket: ticket),
        trailing: PopupMenuButton<VoidCallback>(
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: () => showTicketForm(
                context,
                mode: TicketFormMode.edit,
                ticket: ticket,
              ),
              child: Text(loc.tripsDetailsEditButton),
            ),
            PopupMenuItem(
              value: () => _delete(context, ticket),
              child: Text(loc.deleteButton),
            ),
          ],
        ),
      );
}
