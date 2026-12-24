import 'package:flutter/material.dart';
import 'package:trainlog_app/features/tickets/trip_tickets_field.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/widgets/ticket_logo.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/user_lists/material/tile_card.dart';

/// The tickets of a trip form on Android: a labelled card, above the price.
class TripTicketsFieldMaterial extends StatelessWidget {
  const TripTicketsFieldMaterial({super.key, required this.data});

  final TripTicketsFieldData data;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final accent = Theme.of(context).colorScheme.primary;
    final suggested = data.suggested;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TripFormSectionLabel(loc.tripTicketsTitle),
        const SizedBox(height: 8),
        TileCard(
          children: [
            for (final ticket in data.tickets)
              ListTile(
                key: ValueKey('trip-ticket-${ticket.uid}'),
                contentPadding: const EdgeInsets.only(left: 16, right: 4),
                leading: TicketLogo(ticket: ticket, size: 32),
                title: Text(ticket.name),
                subtitle: Text(ticket.summary(context)),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).deleteButtonTooltip,
                  onPressed: () => data.onRemove(ticket),
                ),
              ),
            if (suggested != null)
              ListTile(
                key: const ValueKey('suggested-ticket'),
                leading: TicketLogo(ticket: suggested, size: 32),
                title: Text(suggested.name),
                subtitle: Text(loc.ticketPickerSuggested),
                trailing: Icon(Icons.add_circle_outline, color: accent),
                onTap: () => data.onAdd(suggested),
              ),
            ListTile(
              key: const ValueKey('add-trip-ticket'),
              leading: Icon(Icons.add, color: accent),
              title: Text(loc.tripAddTicket, style: TextStyle(color: accent)),
              onTap: data.onPick,
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
