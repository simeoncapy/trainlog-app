import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/dashboard.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/dashboard/dashboard_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';

/// How both views word and colour the dashboard's data: the controller and
/// the models only hold numbers and codes.
class DashboardFormat {
  DashboardFormat.of(BuildContext context)
      : loc = AppLocalizations.of(context)!,
        _locale = Localizations.localeOf(context).toString();

  final AppLocalizations loc;
  final String _locale;

  /// The colour of a vehicle type in the palette the user chose in the
  /// settings, as on the map, the trips and the ranking. Call it from a
  /// build method: the widget is rebuilt when the palette changes.
  static Color colorOf(BuildContext context, VehicleType type) {
    final palette = MapColorPaletteHelper.getPalette(
      Provider.of<SettingsProvider>(context).mapColorPalette,
    );
    return palette[type] ?? palette[VehicleType.unknown]!;
  }

  String number(num value) => NumberFormat('#,##0', _locale).format(value);

  String km(num value) => '${number(value)} km';

  String route(String origin, String destination) =>
      '${origin.isEmpty ? '—' : origin} → ${destination.isEmpty ? '—' : destination}';

  String sectionLabel(DashboardSection section) => switch (section) {
        DashboardSection.trips => loc.dashboardSectionTrips,
        DashboardSection.friends => loc.dashboardSectionFriends,
        DashboardSection.summary => loc.dashboardSectionSummary,
        DashboardSection.ranking => loc.dashboardSectionRanking,
        DashboardSection.highlights => loc.dashboardSectionHighlights,
        DashboardSection.records => loc.dashboardSectionRecords,
        DashboardSection.money => loc.dashboardSectionMoney,
        DashboardSection.modes => loc.dashboardSectionModes,
      };

  /// A choice of the year chooser (null: all time).
  String yearLabel(int? year) =>
      year == null ? loc.dashboardAllTime : year.toString();

  /// The title of the summary card: this year, a past year, or all time.
  String yearCardTitle(int? year, int currentYear) {
    if (year == null) return loc.dashboardYearTotal;
    if (year == currentYear) return loc.dashboardThisYear;
    return year.toString();
  }

  /// "Mon 29 Dec · 10:05", on the trip's own clock.
  String dateTime(DateTime? local) {
    if (local == null) return '';
    final date = DateFormat.MMMEd(_locale).format(local);
    final time = DateFormat.Hm(_locale).format(local);
    return '$date · $time';
  }

  /// The date and time, then the operator, of a trip row.
  String tripLine(DateTime? start, String? operator) => [
        dateTime(start),
        if (operator != null && operator.isNotEmpty) operator,
      ].where((s) => s.isNotEmpty).join(' · ');

  /// A UTC time on the phone's clock ("10:05").
  String time(DateTime? utc) =>
      utc == null ? '—' : DateFormat.Hm(_locale).format(utc.toLocal());

  String shortDate(DateTime? local) =>
      local == null ? '' : DateFormat.yMMMd(_locale).format(local);

  String month(int month) =>
      DateFormat.MMMM(_locale).format(DateTime(2024, month));

  String percent(double share) => loc.dashboardProgress((share * 100).round());

  /// "+12 %" or "−4 %"; null when there is nothing to compare with.
  String? change(int? change) {
    if (change == null) return null;
    final sign = change > 0 ? '+' : (change < 0 ? '−' : '±');
    return '$sign${change.abs()} %';
  }

  /// The delay of the trip in progress: the arrival's, or else the
  /// departure's; null when on time.
  ({String text, bool late})? delay(DashboardCurrentTrip trip) {
    final seconds =
        trip.arrivalDelaySec != 0 ? trip.arrivalDelaySec : trip.departureDelaySec;
    final minutes = (seconds / 60).round();
    if (minutes == 0) return null;
    return minutes > 0
        ? (text: loc.dashboardDelayMinutes(minutes), late: true)
        : (text: loc.dashboardEarlyMinutes(-minutes), late: false);
  }

  String operatorAndLine(DashboardCurrentTrip trip) => [
        if (trip.operator != null) trip.operator!,
        if (trip.lineName != null) trip.lineName!,
      ].join(' · ');

  String rank(int rank) => loc.dashboardRankValue(number(rank));
  String outOf(int total) => loc.dashboardRankOutOf(number(total));

  /// How far along the ranking the user is, for its bar: 1 for the first.
  static double rankShare(int rank, int total) {
    if (total <= 1 || rank <= 0) return 1;
    return (1 - (rank - 1) / (total - 1)).clamp(0.0, 1.0);
  }

  /// [amount] in [currency], with the currency's own decimals (none for the
  /// yen), and none from 1,000 up.
  String money(double amount, String currency) {
    try {
      final format = NumberFormat.simpleCurrency(locale: _locale, name: currency);
      if (amount < 1000) return format.format(amount);
      return NumberFormat.simpleCurrency(
        locale: _locale,
        name: currency,
        decimalDigits: 0,
      ).format(amount);
    } catch (_) {
      return '${number(amount)} $currency';
    }
  }

  String modeLine(DashboardModeStat mode) =>
      loc.dashboardModeLine(loc.dashboardTripCount(mode.trips), number(mode.km));

  String streakDates(DashboardStreak streak) {
    if (streak.start == null || streak.end == null) return '';
    return '${shortDate(streak.start)} – ${shortDate(streak.end)}';
  }
}
