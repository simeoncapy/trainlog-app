import 'package:duration/duration.dart';
import 'package:duration/locale.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/statistics_provider.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/utils/text_utils.dart'; // for countryCodeToName(...)

// How the statistics views name, draw and format what `StatisticsProvider`
// (lib/core) computes: the provider holds the numbers, not the translations
// or the icons.

extension GraphTypeView on GraphType {
  /// [vehicleType] is `null` when all modes are merged.
  String label(BuildContext context, VehicleType? vehicleType) {
    final loc = AppLocalizations.of(context)!;
    switch (this) {
      case GraphType.operator:  return loc.operator;
      case GraphType.country:   return loc.graphTypeCountry;
      case GraphType.years:     return loc.graphTypeYears;
      case GraphType.material:  return loc.material;
      case GraphType.itinerary: return loc.graphTypeItinerary;
      case GraphType.stations:  return loc.typeStations(vehicleType?.name.toLowerCase() ?? 'other');
    }
  }

  Icon icon() {
    switch (this) {
      case GraphType.operator:  return const Icon(Icons.business);
      case GraphType.country:   return const Icon(Icons.flag);
      case GraphType.years:     return const Icon(Icons.calendar_today);
      case GraphType.material:  return const Icon(Symbols.car_tag, fill: 1);
      case GraphType.itinerary: return const Icon(Icons.route);
      case GraphType.stations:  return const Icon(Icons.villa);
    }
  }
}

extension GraphUnitView on GraphUnit {
  /// Localized label for UI pickers
  String label(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    switch (this) {
      case GraphUnit.trip:     return loc.statisticsGraphUnitTrips;
      case GraphUnit.distance: return loc.statisticsGraphUnitDistance;
      case GraphUnit.duration: return loc.duration;
      case GraphUnit.co2:      return loc.statisticsGraphUnitCo2;
    }
  }

  Icon icon() {
    switch (this) {
      case GraphUnit.trip:     return const Icon(Icons.confirmation_num);
      case GraphUnit.distance: return const Icon(Icons.straighten);
      case GraphUnit.duration: return const Icon(Symbols.timer, fill: 1);
      case GraphUnit.co2:      return const Icon(Icons.co2);
    }
  }
}

extension DurationBaseView on DurationBase {
  /// Short, localized label (axis): e.g., "min", "h", "d", "mo", "y"
  String localizedTimeUnit(BuildContext context, {short = false}) {
    final localeCode = Localizations.localeOf(context).languageCode;
    final durLoc = DurationLocale.fromLanguageCode(localeCode) ?? const EnglishDurationLocale();

    switch (this) {
      case DurationBase.minutes: return durLoc.minute(0, short);
      case DurationBase.hours:   return durLoc.hour(0, short);
      case DurationBase.days:    return durLoc.day(0, short);
      case DurationBase.months:  return durLoc.month(0, short);
      case DurationBase.years:   return durLoc.year(0, short);
    }
  }
}

extension StatisticsFormatting on StatisticsProvider {
  String totalFormatted(
    BuildContext context, {
    bool baseUnit = false,
    bool splitPastFuture = false,
  }) {
    String formatValue(double value) {
      // Duration is special
      if (unit == GraphUnit.duration) {
        if (baseUnit) {
          return '${formatNumber(context, value)} '
              '${durationBase.localizedTimeUnit(context, short: true)}';
        }

        final seconds = value * durationBase.secondsPerUnit;
        return humanizeSeconds(context, seconds);
      }

      final baseFor = baseUnitFor(context);
      if (baseUnit) {
        final label = baseFor?.call(value) ?? baseUnitLabel(context);
        return '${formatNumber(context, value)} $label';
      }

      final factor = StatisticsProvider.factorForValue(value);
      final scaled = factor.apply(value);

      final unitLabel = factor == UnitFactor.base && baseFor != null
          ? baseFor(scaled)
          : unitsByFactor(context)?[factor] ?? baseUnitLabel(context);

      return '${formatNumber(context, scaled)} $unitLabel';
    }

    if (splitPastFuture) {
      final (past, future) = totalPastFuture;
      return '${formatValue(past)} + ${formatValue(future)}';
    }

    return formatValue(total);
  }

  // -------------------------------------------------------------------
  // Units the chart should display on the axis
  // - For trips/distance/CO2: we provide UnitFactor map (k/M/G…), like your page.
  // - For duration: we provide a single readable base label; no k/M suffixes.
  // -------------------------------------------------------------------
  // axis base label (right axis in LogoBarChart)
  String baseUnitLabel(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    switch (unit) {
      case GraphUnit.trip:     return loc.statisticsTripsUnitBase; // e.g., "trips"
      case GraphUnit.distance: return "km";
      case GraphUnit.co2:      return "kg";
      case GraphUnit.duration: return durationBase.localizedTimeUnit(context, short: true);
    }
  }

  /// The base unit's singular or plural form for a value ("1 trip",
  /// "2 trips"), or null when the unit has a single form (km, kg).
  String Function(double value)? baseUnitFor(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return switch (unit) {
      GraphUnit.trip => (v) => loc.statisticsTripsUnitFor(v),
      _ => null,
    };
  }

  // per-factor labels (k/M/G) for scalable units only
  Map<UnitFactor, String>? unitsByFactor(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    switch (unit) {
      case GraphUnit.trip:
        return {
          UnitFactor.base:     loc.statisticsTripsUnitBase,
          UnitFactor.thousand: loc.statisticsTripsUnitKilo,
          UnitFactor.million:  loc.statisticsTripsUnitMega,
          UnitFactor.billion:  loc.statisticsTripsUnitGiga,
        };

      case GraphUnit.distance:
        return {
          UnitFactor.base:     "km",
          UnitFactor.thousand: "Mm",
          UnitFactor.million:  "Gm",
          UnitFactor.billion:  "Tm",
        };

      case GraphUnit.co2:
        return {
          UnitFactor.base:     "kg",
          UnitFactor.thousand: "t",
          UnitFactor.million:  "Gg",
          UnitFactor.billion:  "Tg",
        };

      case GraphUnit.duration:
        // duration is handled with readable base (no k/M/G). return null.
        return null;
    }
  }

  // -------------------------------------------------------------------
  // Label builder (used by charts/tables): localize country codes
  // -------------------------------------------------------------------
  String Function(String key)? labelBuilder(BuildContext context) {
    if (graph == GraphType.country) {
      return (String code) => countryCodeToName(code, context);
    }
    return null;
  }

  /// Pretty-print seconds as: "1 year 2 months 15 days 3 h 15 min"
  /// Localize tokens as needed (placeholders provided).
  String humanizeSeconds(BuildContext context, num seconds) {
    final localeCode = Localizations.localeOf(context).languageCode;

    // Create a Duration object
    final duration = Duration(seconds: seconds.round());

    // Pick the correct localized DurationLocale
    final locale = DurationLocale.fromLanguageCode(localeCode) ?? const EnglishDurationLocale();

    // Format it nicely
    return prettyDuration(
      duration,
      locale: locale,
      abbreviated: true, // set to true for shorter format (e.g. 3h 15m)
      spacer: ' ',
      delimiter: ' ',
      conjunction: ' ',
    );
  }
}
