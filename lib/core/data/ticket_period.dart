/// The dates of passes, counted as the website does (`ticket_form.html`), so
/// that a pass renewed from the app is the one the site would have made.
class TicketPeriod {
  const TicketPeriod(this.from, this.until);

  /// A period of [months] from [from], its last day included.
  TicketPeriod.months(DateTime from, int months)
    : this(from, addDays(addMonths(from, months), -1));

  TicketPeriod.days(DateTime from, int days)
    : this(from, addDays(from, days - 1));

  final DateTime from;

  /// The last day it is valid.
  final DateTime until;

  int get days =>
      DateTime.utc(until.year, until.month, until.day)
          .difference(DateTime.utc(from.year, from.month, from.day))
          .inDays +
      1;

  /// How many months it lasts; null under [minRenewDays], when it is not
  /// renewed by months.
  int? monthsFor(int minRenewDays) {
    if (days < minRenewDays) return null;
    final months = (days / 30.44).round();
    return months < 1 ? 1 : months;
  }

  /// The period a renewal takes: following on, or from [today] once this one
  /// has ended.
  TicketPeriod next({required DateTime today, required int minRenewDays}) {
    final months = monthsFor(minRenewDays);
    if (until.isBefore(today)) {
      return months != null
          ? TicketPeriod.months(today, months)
          : TicketPeriod.days(today, days);
    }
    return months != null
        ? TicketPeriod(
            addMonths(from, months),
            addDays(addMonths(from, 2 * months), -1),
          )
        : TicketPeriod.days(addDays(until, 1), days);
  }

  static DateTime addDays(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  /// The same day [months] later, or the month's last day if it is shorter.
  static DateTime addMonths(DateTime day, int months) {
    final last = DateTime(day.year, day.month + months + 1, 0);
    return DateTime(
      last.year,
      last.month,
      day.day > last.day ? last.day : day.day,
    );
  }
}
