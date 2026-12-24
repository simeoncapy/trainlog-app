import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/features/tickets/cupertino/ticket_form_cupertino.dart';
import 'package:trainlog_app/features/tickets/material/ticket_form_material.dart';
import 'package:trainlog_app/features/tickets/ticket_form_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet.dart';
import 'package:trainlog_app/ui/design.dart';

/// Opens the ticket form: a page on Android, a form sheet on iOS. Resolves to
/// the id of the ticket saved, or null.
Future<int?> showTicketForm(
  BuildContext context, {
  TicketFormMode mode = TicketFormMode.create,
  Ticket? ticket,
  TicketGroup? group,
}) {
  Widget provide(BuildContext context, Widget child) => ChangeNotifierProvider(
    create: (context) => TicketFormController(
      context.read<TicketsProvider>(),
      mode: mode,
      ticket: ticket,
      group: group,
      defaultCurrency: context.read<SettingsProvider>().currency,
    ),
    child: child,
  );
  return byDesign(
    context,
    material: () => Navigator.of(context).push(
      AdaptivePageRoute.route<int>(
        (c) => provide(c, const TicketFormMaterial()),
      ),
    ),
    cupertino: () => showAppleFormSheet<int>(
      context: context,
      builder: (c) => provide(c, const TicketFormCupertino()),
    ),
  );
}

extension TicketFormText on TicketFormController {
  String title(AppLocalizations loc) => switch (mode) {
    TicketFormMode.create => loc.addTicketPageTitle,
    TicketFormMode.edit => loc.ticketEditTitle,
    TicketFormMode.renew => loc.ticketRenewTitle,
    TicketFormMode.editGroup => loc.ticketEditAll,
  };

  String? errorText(AppLocalizations loc) => switch (error) {
    TicketFormError.name => loc.ticketErrorName,
    TicketFormError.price || TicketFormError.currency => loc.ticketErrorPrice,
    TicketFormError.period => loc.ticketErrorPeriod,
    TicketFormError.uses => loc.ticketErrorUses,
    null => null,
  };
}

extension PassLengthText on PassLength {
  String label(AppLocalizations loc) => switch (this) {
    PassLength.oneDay => loc.ticketLength1Day,
    PassLength.sevenDays => loc.ticketLength7Days,
    PassLength.oneMonth => loc.ticketLength1Month,
    PassLength.oneYear => loc.ticketLength1Year,
  };
}
