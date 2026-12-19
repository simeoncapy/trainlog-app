import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/data/models/country_detail.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/utils/text_utils.dart';

/// The country of ISO [code] as the views show it: its name in the user's
/// language (resolved through the active `CountryLocalizations`) and its
/// flag emoji. The models in `lib/core` only know the code.
CountryDetail countryDetailOf(String code, BuildContext context) =>
    CountryDetail.named(code, countryCodeToName(code, context));

extension TripCountriesView on Trips {
  /// The trip's countries as [CountryDetail]s (code, flag emoji and
  /// localized name). Empty when the trip carries no country data.
  List<CountryDetail> countryDetails(BuildContext context) =>
      countryList.map((code) => countryDetailOf(code, context)).toList();
}
