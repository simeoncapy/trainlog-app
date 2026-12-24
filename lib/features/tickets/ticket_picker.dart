import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/features/tickets/ticket_form.dart';
import 'package:trainlog_app/features/tickets/ticket_picker_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_choice_sheet.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/widgets/ticket_logo.dart';

/// Chooses the tickets of a trip on [day], and gives the choice once the
/// sheet is closed.
Future<List<int>> showTicketPicker(
  BuildContext context, {
  required List<int> selected,
  DateTime? day,
}) async {
  final loc = AppLocalizations.of(context)!;
  final picker = TicketPickerController(
    context.read<TicketsProvider>(),
    selected: selected,
    day: day,
  );
  await showAdaptiveChoiceSheet(
    context,
    title: loc.tripTicketsTitle,
    searchHint: loc.ticketSearchHint,
    listenable: picker,
    onQuery: (q) => picker.query = q,
    sections: (context) {
      ChoiceSection section(String title, List<Ticket> tickets) =>
          ChoiceSection(
            title: title,
            items: [
              for (final ticket in tickets)
                ChoiceItem(
                  id: 'pick-ticket-${ticket.uid}',
                  title: ticket.name,
                  subtitle: ticket.summary(context),
                  leading: TicketLogo(ticket: ticket, size: 32),
                  selected: picker.isSelected(ticket),
                  onTap: () => picker.toggle(ticket),
                ),
            ],
          );
      final accent = Theme.of(context).colorScheme.primary;
      return [
        ChoiceSection(
          items: [
            ChoiceItem(
              id: 'new-ticket',
              title: loc.addTicketPageTitle,
              leading: Icon(Icons.add_circle_outline, color: accent),
              onTap: () async {
                final id = await showTicketForm(context);
                if (id != null) picker.add(id);
              },
            ),
          ],
        ),
        for (final (title, tickets) in [
          (loc.ticketPickerThatDay, picker.ofTheDay),
          (loc.ticketsCurrentTitle, picker.current),
          (loc.ticketPickerOthers, picker.others),
        ])
          if (tickets.isNotEmpty) section(title, tickets),
        if (picker.canShowPast)
          ChoiceSection(
            items: [
              ChoiceItem(
                id: 'show-past-tickets',
                title: loc.ticketPickerShowPast,
                leading: Icon(Icons.history, color: accent),
                onTap: picker.showPast,
              ),
            ],
          ),
      ];
    },
  );
  final chosen = picker.selected;
  // The sheet may still be drawn while it slides away.
  WidgetsBinding.instance.addPostFrameCallback((_) => picker.dispose());
  return chosen;
}
