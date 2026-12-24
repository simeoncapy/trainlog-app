import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:trainlog_app/features/tickets/trip_tickets_field.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/widgets/ticket_logo.dart';

/// The tickets of a trip form on iOS: a titled inset group, above the price.
class TripTicketsFieldCupertino extends StatelessWidget {
  const TripTicketsFieldCupertino({super.key, required this.data});

  final TripTicketsFieldData data;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final accent = CupertinoTheme.of(context).primaryColor;
    final suggested = data.suggested;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddTripSectionTitle(loc.tripTicketsTitle),
        AppGroupedSection(
          children: [
            for (final ticket in data.tickets)
              AppListTile(
                key: ValueKey('trip-ticket-${ticket.uid}'),
                leading: TicketLogo(ticket: ticket, size: 32),
                title: Text(ticket.name),
                subtitle: Text(ticket.summary(context)),
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(36, 36),
                  onPressed: () => data.onRemove(ticket),
                  child: Icon(
                    CupertinoIcons.xmark_circle_fill,
                    size: 22,
                    color: CupertinoColors.tertiaryLabel.resolveFrom(context),
                    semanticLabel: MaterialLocalizations.of(
                      context,
                    ).deleteButtonTooltip,
                  ),
                ),
              ),
            if (suggested != null)
              AppListTile(
                key: const ValueKey('suggested-ticket'),
                leading: TicketLogo(ticket: suggested, size: 32),
                title: Text(suggested.name),
                subtitle: Text(loc.ticketPickerSuggested),
                trailing: Icon(CupertinoIcons.add_circled, color: accent),
                onTap: () => data.onAdd(suggested),
              ),
            AppListTile.form(
              key: const ValueKey('add-trip-ticket'),
              leading: Icon(CupertinoIcons.add_circled, color: accent),
              title: loc.tripAddTicket,
              onTap: data.onPick,
            ),
          ],
        ),
      ],
    );
  }
}
