import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/data/models/country_detail.dart';
import 'package:trainlog_app/core/data/models/ranking_model.dart';
import 'package:trainlog_app/core/providers/railway_coverage_provider.dart';
import 'package:trainlog_app/ui/models/country_view.dart';
import 'package:trainlog_app/utils/text_utils.dart';

// The country names of the railway coverage, in the user's language: the
// model and the provider (lib/core) sort and list by a name the views give.

extension RailPercentageEntryView on RailPercentageEntry {
  /// The country resolved to a [CountryDetail] (code, localized name, emoji).
  CountryDetail country(BuildContext context) =>
      countryDetailOf(countryCode, context);
}

extension RailwayCoverageView on RailwayCoverageProvider {
  /// The country-level entries in display order.
  List<RailPercentageEntry> countries(BuildContext context) =>
      countriesNamed((code) => countryCodeToName(code, context));

  /// Countries that have subdivision data, for the Regions-tab dropdown,
  /// sorted alphabetically by localized name.
  List<RailCountryOption> regionCountryOptions(BuildContext context) =>
      regionCountryOptionsNamed((code) => countryCodeToName(code, context));
}
