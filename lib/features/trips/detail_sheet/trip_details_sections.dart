import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_common.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_linked_ticket.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_metadata.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_metrics.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_notes.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_tags.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_ticket.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_timeline.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';

/// The sections of the sheet between its header and its actions, the same
/// on both designs: timeline, metrics, details, tags, tickets and price, notes (those
/// without data are left out).
class TripDetailsSections extends StatelessWidget {
  const TripDetailsSections({super.key, required this.trip});

  final Trips trip;

  @override
  Widget build(BuildContext context) {
    final hasMetrics = trip.tripLength > 0;
    final tripId = int.tryParse(trip.uid);
    final tickets = context.watch<TicketsProvider?>()?.list;
    final shares = tickets?.shares[tripId] ?? const <TicketShare>[];
    final hasPrice = trip.price != null;
    final hasNotes = (trip.notes?.trim().isNotEmpty ?? false);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TripDetailsTimeline(trip: trip),
        if (hasMetrics) ...[
          const SizedBox(height: 20),
          TripDetailsMetrics(trip: trip),
        ],
        const SizedBox(height: 20),
        TripDetailsMetadata(trip: trip),
        if (tripId != null && context.watch<TagsProvider?>() != null)
          TripDetailsTags(tripId: tripId),
        if (shares.isNotEmpty || hasPrice) ...[
          const SizedBox(height: 20),
          TripDetailsSectionHeader(
            AppLocalizations.of(context)!.tripsDetailsSectionTicket,
          ),
          for (final share in shares)
            if (tickets?.byId(share.ticketId) case final ticket?) ...[
              const SizedBox(height: 10),
              TripDetailsLinkedTicket(
                key: ValueKey('trip-ticket-${ticket.uid}'),
                ticket: ticket,
                share: share.amount,
              ),
            ],
          if (hasPrice) ...[
            const SizedBox(height: 10),
            TripDetailsTicket(trip: trip),
          ],
        ],
        if (hasNotes) ...[
          const SizedBox(height: 20),
          TripDetailsNotes(trip: trip),
        ],
      ],
    );
  }
}
