import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/features/tickets/ticket_actions.dart';
import 'package:trainlog_app/features/tickets/ticket_form.dart';
import 'package:trainlog_app/features/tickets/ticket_form_controller.dart';
import 'package:trainlog_app/features/tickets/ticket_page_controller.dart';
import 'package:trainlog_app/features/trips/detail_sheet/show_trip_details_sheet.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_bare_page.dart';
import 'package:trainlog_app/ui/cupertino/glass_menu_parts.dart';
import 'package:trainlog_app/ui/cupertino/lazy_grouped_sliver.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/models/country_view.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/ui/models/user_list_view.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/ticket_logo.dart';
import 'package:trainlog_app/widgets/user_lists/linked_trip_text.dart';

/// A ticket on iOS: what it cost, its renewals and its trips, as inset
/// grouped lists under its logo and name.
class TicketCupertinoView extends StatelessWidget {
  const TicketCupertinoView({super.key});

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
    if (group == null || latest == null) {
      return GlassBarePage(title: '', slivers: [GlassPageMessage(loc.noData)]);
    }
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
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

    return GlassBarePage(
      title: group.name,
      titleLeading: TicketLogo(ticket: latest, size: 36),
      subtitle: '${latest.kind.label(loc)} · ${latest.summary(context)}',
      trailing: GlassButtonGroup(
        children: [
          GlassGroupItem(
            icon: AdaptiveIcons.edit,
            semanticLabel: several
                ? loc.ticketEditAll
                : loc.tripsDetailsEditButton,
            onPressed: edit,
          ),
          GlassMenuGroupItem(
            icon: AdaptiveIcons.other,
            semanticLabel: MaterialLocalizations.of(context).showMenuTooltip,
            sections: [
              AppMenuSection(
                entries: [
                  AppMenuEntry(
                    label: loc.ticketRenew,
                    onTap: () => showTicketForm(
                      context,
                      mode: TicketFormMode.renew,
                      ticket: latest,
                    ),
                  ),
                  if (latest.hasManualSwitch)
                    AppMenuEntry(
                      label: latest.state == TicketState.active
                          ? loc.ticketSwitchOff
                          : loc.ticketSwitchOn,
                      onTap: () => _toggle(context, latest),
                    ),
                  if (!several)
                    AppMenuEntry(
                      label: loc.deleteButton,
                      onTap: () => _delete(context, latest),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
      slivers: [
        GlassPageSection(
          child: AppGroupedSection(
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
        ),
        if (several)
          GlassPageSection(
            title: loc.ticketHistoryTitle,
            child: SwipeActionsScope(
              child: AppGroupedSection(
                children: [
                  for (final ticket in page.tickets)
                    _renewal(context, loc, ticket),
                ],
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: page.trips.isEmpty
                ? Text(loc.ticketNoTrips, style: TextStyle(color: secondary))
                : GlassPageSectionTitle(loc.menuTripsTitle),
          ),
        ),
        LazyGroupedSliver(
          itemCount: page.trips.length,
          dividerIndent: 52,
          itemBuilder: (context, i) {
            final trip = page.trips[i];
            final day = trip.dayText(context);
            final share = page.shareOf(trip);
            return AppListTile(
              key: ValueKey('trip-${trip.uid}'),
              leading: Icon(trip.type.icon().icon, size: 24, color: secondary),
              title: Text(
                trip.routeText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: day == null ? null : Text(day),
              trailing: share == null
                  ? AppListTile.chevron
                  : Text(
                      formatMoney(context, share.amount, share.currency),
                      style: TextStyle(color: secondary),
                    ),
              onTap: () => showAdaptiveTripBottomSheet(context, trip: trip),
            );
          },
        ),
      ],
    );
  }

  Widget _value(BuildContext context, String title, String value) =>
      AppListTile.form(
        title: title,
        trailing: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.5,
          ),
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ),
      );

  Widget _renewal(BuildContext context, AppLocalizations loc, Ticket ticket) {
    void edit() =>
        showTicketForm(context, mode: TicketFormMode.edit, ticket: ticket);
    void delete() => _delete(context, ticket);
    return AppListTile(
      key: ValueKey('renewal-${ticket.uid}'),
      title: Text(ticket.validity(context) ?? ticket.name),
      subtitle: Text(
        '${ticket.state.label(loc)} · '
        '${loc.addTripOperatorTripCount(ticket.tripCount)}',
      ),
      trailing: Text(formatMoney(context, ticket.price, ticket.currency)),
      onTap: edit,
      swipeActions: [
        SwipeAction(
          icon: AdaptiveIcons.delete,
          label: loc.deleteButton,
          isDestructive: true,
          onPressed: delete,
        ),
      ],
      contextMenuActions: [
        AppContextMenuAction(
          icon: AdaptiveIcons.edit,
          label: loc.tripsDetailsEditButton,
          onPressed: edit,
        ),
        AppContextMenuAction(
          icon: AdaptiveIcons.delete,
          label: loc.deleteButton,
          isDestructive: true,
          onPressed: delete,
        ),
      ],
    );
  }
}
