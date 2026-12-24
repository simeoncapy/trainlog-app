import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/features/tickets/cupertino/trip_tickets_field_cupertino.dart';
import 'package:trainlog_app/features/tickets/material/trip_tickets_field_material.dart';
import 'package:trainlog_app/features/tickets/ticket_picker.dart';
import 'package:trainlog_app/ui/design.dart';

/// What both designs draw of the tickets of a trip form.
class TripTicketsFieldData {
  const TripTicketsFieldData({
    required this.tickets,
    required this.suggested,
    required this.onRemove,
    required this.onAdd,
    required this.onPick,
  });

  final List<Ticket> tickets;

  /// The one ticket that fits the trip, offered while it has none.
  final Ticket? suggested;
  final ValueChanged<Ticket> onRemove;
  final ValueChanged<Ticket> onAdd;
  final VoidCallback onPick;
}

/// The tickets of the trip form above, with a row to add one. Draws nothing
/// while the app does not have the user's tickets (offline since the start,
/// or an older server) or those of the trip.
class TripTicketsField extends StatelessWidget {
  const TripTicketsField({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TicketsProvider?>();
    if (provider == null || !provider.hasData) return const SizedBox.shrink();
    final model = context.watch<TripFormModel>();
    final ids = model.ticketIds;
    if (ids == null) return const SizedBox.shrink();
    final data = TripTicketsFieldData(
      tickets: [for (final id in ids) ?provider.list.byId(id)],
      suggested: ids.isEmpty
          ? provider.list.suggestedFor(
              model.departureDay,
              model.selectedOperators,
            )
          : null,
      onRemove: (ticket) => model.setTicketIds([
        for (final id in ids)
          if (id != ticket.uid) id,
      ]),
      onAdd: (ticket) => model.setTicketIds([...ids, ticket.uid]),
      onPick: () async => model.setTicketIds(
        await showTicketPicker(context, selected: ids, day: model.departureDay),
      ),
    );
    return PlatformView(
      material: (_) => TripTicketsFieldMaterial(data: data),
      cupertino: (_) => TripTicketsFieldCupertino(data: data),
    );
  }
}
