import 'package:country_picker/country_picker.dart' show CountryService;
import 'package:diacritic/diacritic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/country_detail.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/tickets/ticket_form_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_search_pick.dart';
import 'package:trainlog_app/ui/models/country_view.dart';
import 'package:trainlog_app/widgets/trip_form/operator_tiles.dart';

// Questions and pickers both designs of the ticket screens open.

Future<bool> confirmDeleteTicket(BuildContext context, Ticket ticket) {
  final loc = AppLocalizations.of(context)!;
  return AdaptiveDialog.confirmDelete(
    context: context,
    title: loc.ticketDeleteTitle(ticket.name),
    message: loc.ticketDeleteMessage(ticket.tripCount),
    confirmLabel: loc.deleteButton,
  );
}

/// An operator the app knows, or a name typed.
Future<String?> pickOperator(BuildContext context) {
  final loc = AppLocalizations.of(context)!;
  final trainlog = context.read<TrainlogProvider>();
  if (trainlog.getClosestOperators('a').isEmpty) trainlog.reloadOperatorList();
  return showAdaptiveSearchPick<String>(
    context,
    placeholder: loc.addTripOperatorHint,
    search: (q) => trainlog.getClosestOperators(q.trim()),
    title: (name) => name,
    leading: (name) => OperatorLogo(name: name),
    ownLabel: loc.addTripAddCustomOperator,
    ownValue: (text) => text,
  );
}

/// A brand the server knows or one of the user's, or a name typed.
Future<String?> pickBrand(
  BuildContext context,
  TicketFormController form,
) async {
  final loc = AppLocalizations.of(context)!;
  final brands = await form.loadBrands();
  if (!context.mounted) return null;
  return showAdaptiveSearchPick<String>(
    context,
    placeholder: loc.ticketBrand,
    search: (q) => [
      for (final brand in brands)
        if (_matches(brand, q)) brand,
    ],
    title: (name) => name,
    ownLabel: loc.tripsSearchFilterAdd,
    ownValue: (text) => text,
  );
}

/// The code of a country.
Future<String?> pickCountry(BuildContext context) async {
  final loc = AppLocalizations.of(context)!;
  final countries = [
    for (final c in CountryService().getAll())
      if (!c.countryCode.startsWith('WW'))
        countryDetailOf(c.countryCode, context),
  ]..sort((a, b) => _plain(a.name).compareTo(_plain(b.name)));
  final picked = await showAdaptiveSearchPick<CountryDetail>(
    context,
    placeholder: loc.tripsSearchFilterSearchCountries,
    search: (q) => [
      for (final c in countries)
        if (_matches(c.name, q)) c,
    ],
    title: (c) => c.name,
    leading: (c) => Text(
      c.emoji,
      style: Theme.of(context).textTheme.headlineSmall,
    ),
  );
  return picked?.code;
}

String _plain(String text) => removeDiacritics(text.toLowerCase());

bool _matches(String name, String query) =>
    _plain(name).contains(_plain(query.trim()));
