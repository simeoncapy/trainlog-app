import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/number_formatter.dart';

extension TicketKindView on TicketKind {
  String label(AppLocalizations loc) => switch (this) {
    TicketKind.single => loc.ticketKindSingle,
    TicketKind.pass => loc.ticketKindPass,
    TicketKind.clippingCard => loc.ticketKindCard,
  };
}

extension TicketStateView on TicketState {
  String label(AppLocalizations loc) => switch (this) {
    TicketState.valid || TicketState.active => loc.ticketStateValid,
    TicketState.upcoming => loc.ticketStateUpcoming,
    TicketState.inactive => loc.ticketStateInactive,
    TicketState.expired => loc.ticketStateExpired,
    TicketState.used => loc.ticketStateUsed,
  };
}

/// "63 EUR": an amount as the app writes it, without needless decimals.
String formatMoney(BuildContext context, double amount, String? currency) {
  final rounded = (amount * 100).round() / 100;
  final text = formatCurrency(context, rounded, rounded % 1 != 0);
  return currency == null || currency.isEmpty ? text : '$text $currency';
}

extension TicketView on Ticket {
  /// Its dates and, for a clipping card, its uses; null when it has neither.
  String? validity(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final from = validFrom, until = validUntil, on = validOn;
    final uses = this.uses;
    final dates = on != null
        ? formatDateShort(context, on)
        : from != null && until != null
        ? formatDateRange(context, from, until)
        : until != null
        ? loc.ticketUntilDate(formatDateShort(context, until))
        : from != null
        ? loc.ticketFromDate(formatDateShort(context, from))
        : null;
    final parts = [
      if (uses != null) loc.ticketUsesCount(used, uses),
      ?dates,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// Its state and its validity, for a line under its name.
  String summary(BuildContext context) =>
      [state.label(AppLocalizations.of(context)!), ?validity(context)]
          .join(' · ');
}
