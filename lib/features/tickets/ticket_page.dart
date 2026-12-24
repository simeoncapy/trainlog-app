import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/features/tickets/cupertino/ticket_cupertino_view.dart';
import 'package:trainlog_app/features/tickets/material/ticket_material_view.dart';
import 'package:trainlog_app/features/tickets/ticket_page_controller.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/ui/design.dart';

/// One ticket with its renewals: what it cost, and its trips.
class TicketPage extends StatelessWidget {
  const TicketPage({super.key, required this.ticketId});

  final int ticketId;

  static void open(BuildContext context, int ticketId) =>
      AdaptivePageRoute.push(context, (_) => TicketPage(ticketId: ticketId));

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) {
      final trips = context.read<TripsProvider>();
      return TicketPageController(
        context.read<TicketsProvider>(),
        ticketId,
        loadTrips: (ids) async =>
            await trips.repository?.getTripsByIds(ids) ?? const <Trips>[],
      );
    },
    child: PlatformView(
      material: (_) => const TicketMaterialView(),
      cupertino: (_) => const Material(
        type: MaterialType.transparency,
        child: TicketCupertinoView(),
      ),
    ),
  );
}
