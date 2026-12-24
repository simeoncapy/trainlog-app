import 'package:flutter/material.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/features/tickets/ticket_page.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_common.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/models/ticket_view.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/ticket_logo.dart';

/// A ticket the trip was made with: its logo, validity and what this trip
/// took of its price ([share], in its currency). Opens the ticket.
class TripDetailsLinkedTicket extends StatelessWidget {
  const TripDetailsLinkedTicket({
    super.key,
    required this.ticket,
    required this.share,
  });

  final Ticket ticket;
  final double? share;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = this.share;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: detailMutedColor(context),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => TicketPage.open(context, ticket.uid),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: detailFillDecoration(context, radius: 14),
        child: Row(
          children: [
            TicketLogo(ticket: ticket, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (ticket.validity(context) case final validity?)
                    Text(validity, style: muted),
                  if (share != null)
                    Text(
                      AppLocalizations.of(context)!.tripTicketShare(
                        formatMoney(context, share, ticket.currency),
                      ),
                      style: muted,
                    ),
                ],
              ),
            ),
            Icon(
              AdaptiveIcons.chevronForward,
              size: 18,
              color: detailMutedColor(context),
            ),
          ],
        ),
      ),
    );
  }
}
