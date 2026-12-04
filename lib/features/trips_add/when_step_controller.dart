import 'package:flutter/foundation.dart';
import 'package:lat_lng_to_timezone/lat_lng_to_timezone.dart' as tzmap;
import 'package:timezone/timezone.dart' as tz;
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/timezone_utils.dart';

/// A time of day, without Material's TimeOfDay.
typedef ClockTime = ({int hour, int minute});

/// The trip's duration from its times, and as scheduled when a delay
/// changes it.
typedef DurationSummary = ({Duration actual, Duration scheduled});

/// What an end of a precise trip lacks.
enum WhenMissing { date, time, dateAndTime }

/// State and actions of the "When" step, shared by its views: the mode
/// (precise / date / unknown), the scheduled date and time of each end in
/// its own timezone, the delays (minutes and actual time kept in step), the
/// day of a date-only trip, past or future, and the optional duration.
class WhenStepController extends ChangeNotifier {
  WhenStepController({
    required this.model,
    DateTime Function()? now,
    this.offersArrivalDay = true,
  }) : _now = now ?? DateTime.now {
    mode = model.dateType;
    isPast = model.isPast;
    dateOnly = model.departureDayDateOnly;
    _initPrecise();
    _initDelays();
    if (mode == DateType.date) _ensureDateOnly();
  }

  final TripFormModel model;
  final DateTime Function() _now;

  /// How the arrival day gets its first value, the one difference between
  /// the two designs. True (iOS): the departure's day is shown as the
  /// arrival's from the start, and follows the departure until an arrival
  /// day is picked. False (Android): the arrival day starts empty, takes
  /// the first departure day picked, and then stays.
  final bool offersArrivalDay;

  /// Order of the mode selector.
  static const modes = [DateType.precise, DateType.date, DateType.unknown];

  late DateType mode;
  late bool isPast;
  DateTime? dateOnly;

  DateTime? departureDate;
  ClockTime? departureTime;
  DateTime? arrivalDate;
  ClockTime? arrivalTime;
  bool _departureFromNow = false;

  /// The arrival day was picked (or came with the trip), not just offered
  /// from the departure's.
  bool _arrivalDatePicked = false;

  bool departureDelayed = false;
  int? departureDelay;
  bool arrivalDelayed = false;
  int? arrivalDelay;

  DateTime? date(bool departure) => departure ? departureDate : arrivalDate;
  ClockTime? time(bool departure) => departure ? departureTime : arrivalTime;
  bool delayed(bool departure) => departure ? departureDelayed : arrivalDelayed;
  int? delay(bool departure) => departure ? departureDelay : arrivalDelay;

  /// What an end lacks, once Continue was refused (null otherwise, or when
  /// nothing is missing).
  WhenMissing? missing(bool departure) {
    if (!model.dateHasError || mode != DateType.precise) return null;
    // What the step shows is what validation reads: a departure filled
    // from now or from the previous leg is held by the model as set, and
    // an arrival day only offered comes with a missing time.
    final hasDate = date(departure) != null;
    final hasTime = time(departure) != null;
    return switch ((hasDate, hasTime)) {
      (true, true) => null,
      (false, false) => WhenMissing.dateAndTime,
      (false, true) => WhenMissing.date,
      (true, false) => WhenMissing.time,
    };
  }

  /// The day of a date-only trip is missing, once Continue was refused.
  bool get dateOnlyMissing =>
      model.dateHasError && mode == DateType.date && dateOnly == null;

  /// Timezone of an end. Both ends have a position by now; UTC only guards
  /// against an unreadable one.
  String timezone(bool departure) {
    final lat = departure ? model.departureLat : model.arrivalLat;
    final long = departure ? model.departureLong : model.arrivalLong;
    return (lat == null || long == null)
        ? 'UTC'
        : tzmap.latLngToTimezoneString(lat, long);
  }

  void _initPrecise() {
    if (model.departureLat != null && model.departureLong != null) {
      final zone = timezone(true);
      if (model.departureDate == null) {
        final now = _now();
        departureDate = DateTime(now.year, now.month, now.day);
        departureTime = (hour: now.hour, minute: now.minute);
        _departureFromNow = true;
        model.initDepartureDateTimeAt(departureDate!, departureTime!, zone);
      } else {
        final local = _inZone(model.departureDate!, zone);
        departureDate = DateTime(local.year, local.month, local.day);
        departureTime = (hour: local.hour, minute: local.minute);
      }
    }
    if (model.arrivalDate != null &&
        model.arrivalLat != null &&
        model.arrivalLong != null) {
      final local = _inZone(model.arrivalDate!, timezone(false));
      arrivalDate = DateTime(local.year, local.month, local.day);
      arrivalTime = (hour: local.hour, minute: local.minute);
      _arrivalDatePicked = true;
    }
    // The arrival is usually the same day: offered until one is picked.
    if (offersArrivalDay) arrivalDate ??= departureDate;
  }

  void _initDelays() {
    departureDelay =
        model.delayDepartureMinute ??
        _minutesBetween(model.departureDateLocal, model.delayDepartureTime);
    departureDelayed =
        departureDelay != null || model.delayDepartureTime != null;
    arrivalDelay =
        model.delayArrivalMinute ??
        _minutesBetween(model.arrivalDateLocal, model.delayArrivalTime);
    arrivalDelayed = arrivalDelay != null || model.delayArrivalTime != null;
  }

  static DateTime _inZone(DateTime utc, String zone) =>
      tz.TZDateTime.from(utc, timeZoneLocation(zone));

  static DateTime _minute(DateTime d) =>
      DateTime(d.year, d.month, d.day, d.hour, d.minute);

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static int? _minutesBetween(DateTime? origin, DateTime? actual) {
    if (origin == null || actual == null) return null;
    return actual.difference(_minute(origin)).inMinutes;
  }

  /// The date shown by a date-only trip is today until one is picked: the
  /// model must hold it too, or validation would reject it.
  void _ensureDateOnly() {
    if (dateOnly != null) return;
    final now = _now();
    dateOnly = DateTime(now.year, now.month, now.day);
    model.departureDayDateOnly = dateOnly;
  }

  void setMode(DateType value) {
    mode = value;
    model.dateType = value;
    if (value == DateType.date) _ensureDateOnly();
    notifyListeners();
  }

  void _writeDeparture() => model.setDepartureDateTimeAt(
    departureDate,
    departureTime,
    timezone(true),
  );

  void _writeArrival() =>
      model.setArrivalDateTimeAt(arrivalDate, arrivalTime, timezone(false));

  /// Picking the arrival confirms a departure filled from "now".
  void _confirmDepartureFromNow() {
    if (!_departureFromNow) return;
    _writeDeparture();
    _departureFromNow = false;
  }

  void setScheduledDate(bool departure, DateTime value) {
    if (departure) {
      departureDate = value;
      _writeDeparture();
      // An arrival day not picked yet follows the departure's; a picked
      // one is kept, with or without its time (as on Android).
      if (arrivalDate == null || (offersArrivalDay && !_arrivalDatePicked)) {
        arrivalDate = value;
        _writeArrival();
      }
    } else {
      arrivalDate = value;
      _arrivalDatePicked = true;
      _writeArrival();
      _confirmDepartureFromNow();
    }
    notifyListeners();
  }

  void setScheduledTime(bool departure, ClockTime value) {
    if (departure) {
      departureTime = value;
      _writeDeparture();
    } else {
      arrivalTime = value;
      _writeArrival();
      _confirmDepartureFromNow();
    }
    notifyListeners();
  }

  /// Scheduled local date and time of an end, once both are known.
  DateTime? scheduled(bool departure) =>
      departure ? model.departureDateLocal : model.arrivalDateLocal;

  void setDelayed(bool departure, bool value) {
    if (departure) {
      departureDelayed = value;
      if (!value) {
        departureDelay = null;
        model.setDepartureDelay(false, null, null);
      }
    } else {
      arrivalDelayed = value;
      if (!value) {
        arrivalDelay = null;
        model.setArrivalDelay(false, null, null);
      }
    }
    notifyListeners();
  }

  /// The signed delay in minutes (negative: early).
  void setDelayMinutes(bool departure, int? minutes) {
    if (departure) {
      departureDelay = minutes;
      model.setDepartureDelay(true, null, minutes);
    } else {
      arrivalDelay = minutes;
      model.setArrivalDelay(true, null, minutes);
    }
    notifyListeners();
  }

  /// The actual time picked; the delay follows. False when the scheduled
  /// time is not known yet.
  bool setActualTime(bool departure, DateTime actual) {
    final origin = scheduled(departure);
    if (origin == null) return false;
    final minutes = actual.difference(_minute(origin)).inMinutes;
    if (departure) {
      departureDelay = minutes;
      model.setDepartureDelay(false, actual, minutes);
    } else {
      arrivalDelay = minutes;
      model.setArrivalDelay(false, actual, minutes);
    }
    notifyListeners();
    return true;
  }

  /// The scheduled time to the minute, which the delay is counted from.
  DateTime? delayOrigin(bool departure) {
    final origin = scheduled(departure);
    return origin == null ? null : _minute(origin);
  }

  /// Scheduled time plus the delay; the scheduled time itself before any
  /// delay is entered.
  DateTime? actualTime(bool departure) =>
      delayOrigin(departure)?.add(Duration(minutes: delay(departure) ?? 0));

  /// Days between the scheduled and the actual day (a delay past midnight).
  int dayShift(bool departure) {
    final origin = scheduled(departure);
    final actual = actualTime(departure);
    if (origin == null || actual == null) return 0;
    return _day(actual).difference(_day(origin)).inDays;
  }

  /// Both ends dated and the arrival before the departure.
  bool get departureAfterArrival =>
      model.hasDepartureAndArrivalDates() && !model.arrivalIsAfterDeparture();

  DurationSummary? get durationSummary {
    if (!model.hasDepartureAndArrivalDates() ||
        model.departureDate == null ||
        model.arrivalDate == null ||
        !model.arrivalIsAfterDeparture()) {
      return null;
    }
    final scheduled = model.arrivalDate!.difference(model.departureDate!);
    var actual =
        scheduled +
        Duration(minutes: (arrivalDelay ?? 0) - (departureDelay ?? 0));
    if (actual.isNegative) actual = Duration.zero;
    return (actual: actual, scheduled: scheduled);
  }

  void setDateOnly(DateTime value) {
    dateOnly = value;
    model.departureDayDateOnly = value;
    notifyListeners();
  }

  void setPast(bool value) {
    isPast = value;
    model.isPast = value;
    notifyListeners();
  }

  /// The optional duration of a date-only or unknown trip; null when unset.
  Duration? duration(DateType type) {
    final hour = model.durationHourByType(type);
    final minute = model.durationMinuteByType(type);
    if (hour == null && minute == null) return null;
    return Duration(hours: hour ?? 0, minutes: minute ?? 0);
  }

  void setDuration(DateType type, int? hour, int? minute) {
    model.setDuration(type, hour, minute);
    notifyListeners();
  }
}
