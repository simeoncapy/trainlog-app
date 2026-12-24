import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/utils/style_utils.dart';

/// The logo of a ticket (its brand's, or its operator's), or a ticket icon.
class TicketLogo extends StatelessWidget {
  const TicketLogo({super.key, required this.ticket, this.size = 40});

  final Ticket? ticket;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      AdaptiveIcons.tickets,
      size: size * 0.6,
      color: Theme.of(context).colorScheme.primary,
    );
    final logo = ticket?.logo;
    return SizedBox.square(
      dimension: size,
      child: logo == null
          ? Center(child: fallback)
          : withOperatorLogoBg(
              context,
              Image.network(
                context.read<TrainlogProvider>().staticUrl(logo),
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Center(child: fallback),
              ),
              radius: 8,
            ),
    );
  }
}
