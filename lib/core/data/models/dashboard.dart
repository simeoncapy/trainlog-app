import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/trips.dart';

// The models of the dashboard, read from the `/u/<username>/dashboard_*`
// routes of the Trainlog server (`src/api/dashboard.py`). Every parser is
// tolerant: a missing or null field gives a zero, an empty list or null,
// never an exception, so one odd row does not hide a whole block.

int _int(Object? v) {
  if (v is int) return v;
  if (v is num) return v.round();
  if (v is String) return num.tryParse(v)?.round() ?? 0;
  return 0;
}

int? _intOrNull(Object? v) {
  if (v == null) return null;
  if (v is num) return v.round();
  if (v is String) return num.tryParse(v)?.round();
  return null;
}

double _double(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

String _string(Object? v) => v == null ? '' : v.toString();

String? _stringOrNull(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty ? null : s;
}

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.map((k, v) => MapEntry(k.toString(), v)) : const {};

List<Map<String, dynamic>> _maps(Object? v) => v is List
    ? [
        for (final e in v)
          if (e is Map) _map(e),
      ]
    : const [];

/// A datetime as the trip's own wall clock ("2026-12-29T10:05:00"), kept as
/// written: no conversion to the phone's time zone.
DateTime? _localDateTime(Object? v) {
  final s = _stringOrNull(v);
  if (s == null) return null;
  final parsed = DateTime.tryParse(s.replaceFirst(' ', 'T'));
  if (parsed == null) return null;
  // A trailing Z or offset is dropped: the server writes the local time.
  return parsed.isUtc
      ? DateTime(parsed.year, parsed.month, parsed.day, parsed.hour,
          parsed.minute, parsed.second)
      : parsed;
}

/// A UTC datetime ("2026-12-29T09:05:00Z" or "2026-12-29 09:05:00").
DateTime? _utcDateTime(Object? v) {
  final s = _stringOrNull(v);
  if (s == null) return null;
  var iso = s.replaceFirst(' ', 'T');
  if (!RegExp(r'(Z|[+-]\d\d:?\d\d)$').hasMatch(iso)) iso = '${iso}Z';
  return DateTime.tryParse(iso)?.toUtc();
}

/// The all-time figures at the top of the page (`dashboard_totals`).
@immutable
class DashboardTotals {
  const DashboardTotals({
    required this.trips,
    required this.km,
    required this.durationSec,
    required this.countries,
  });

  final int trips;
  final int km;
  final int durationSec;
  final int countries;

  int get hours => durationSec ~/ 3600;

  factory DashboardTotals.fromJson(Map<String, dynamic> json) =>
      DashboardTotals(
        trips: _int(json['total_trips']),
        km: _int(json['total_km']),
        durationSec: _int(json['total_duration_sec']),
        countries: _int(json['country_count']),
      );
}

/// One of the user's trips in the upcoming and recent lists.
@immutable
class DashboardTrip {
  const DashboardTrip({
    required this.tripId,
    required this.origin,
    required this.destination,
    required this.type,
    this.start,
    this.utcStart,
    this.operator,
    this.lengthMeters,
  });

  final int? tripId;
  final String origin;
  final String destination;
  final VehicleType type;

  /// The departure on the trip's own clock.
  final DateTime? start;
  final DateTime? utcStart;
  final String? operator;
  final int? lengthMeters;

  /// The distance in whole kilometres, rounded as the website does
  /// (873,861 m is 874 km), or null when unknown.
  int? get km =>
      lengthMeters == null ? null : (lengthMeters! / 1000).round();

  factory DashboardTrip.fromJson(Map<String, dynamic> json) => DashboardTrip(
        tripId: _intOrNull(json['trip_id']),
        origin: _string(json['origin']),
        destination: _string(json['destination']),
        type: VehicleType.fromString(_stringOrNull(json['type'])),
        start: _localDateTime(json['start']),
        utcStart: _utcDateTime(json['utc_start']),
        operator: _stringOrNull(json['operator']),
        lengthMeters: _intOrNull(json['trip_length']),
      );
}

/// The upcoming and recent trips (`dashboard_trips`).
@immutable
class DashboardTrips {
  const DashboardTrips({
    required this.upcoming,
    required this.recent,
    this.shown = 5,
  });

  final List<DashboardTrip> upcoming;
  final List<DashboardTrip> recent;

  /// How many rows each list shows before "see more".
  final int shown;

  factory DashboardTrips.fromJson(Map<String, dynamic> json) => DashboardTrips(
        upcoming: [for (final t in _maps(json['upcoming'])) DashboardTrip.fromJson(t)],
        recent: [for (final t in _maps(json['recent'])) DashboardTrip.fromJson(t)],
        shown: _intOrNull(json['shown']) ?? 5,
      );
}

/// A named stop of the trip in progress, with its time (UTC) when known.
@immutable
class DashboardStop {
  const DashboardStop({required this.name, this.time, this.live = false});

  final String name;

  /// The arrival (or, without one, the departure), live when [live].
  final DateTime? time;
  final bool live;
}

/// The trip in progress (`dashboard_current_trip`).
@immutable
class DashboardCurrentTrip {
  const DashboardCurrentTrip({
    required this.origin,
    required this.destination,
    required this.type,
    this.operator,
    this.lineName,
    this.utcStart,
    this.utcEnd,
    this.departureDelaySec = 0,
    this.arrivalDelaySec = 0,
    this.stops = const [],
    this.liveRefresh = false,
  });

  final String origin;
  final String destination;
  final VehicleType type;
  final String? operator;
  final String? lineName;
  final DateTime? utcStart;
  final DateTime? utcEnd;
  final int departureDelaySec;
  final int arrivalDelaySec;

  /// The named stops between the two ends, in order.
  final List<DashboardStop> stops;

  /// The stops name their run: live delays can be asked for.
  final bool liveRefresh;

  /// The departure and the arrival, delays included.
  DateTime? get actualStart =>
      utcStart?.add(Duration(seconds: departureDelaySec));
  DateTime? get actualEnd => utcEnd?.add(Duration(seconds: arrivalDelaySec));

  /// How far along the trip is at [now], from 0 to 1 (by time).
  double progressAt(DateTime now) {
    final start = actualStart, end = actualEnd;
    if (start == null || end == null) return 0;
    final total = end.difference(start).inMilliseconds;
    if (total <= 0) return now.isBefore(start) ? 0 : 1;
    final elapsed = now.difference(start).inMilliseconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  /// The same trip with the delays and stops of a live refresh.
  DashboardCurrentTrip withLive({
    int? departureDelaySec,
    int? arrivalDelaySec,
    Object? waypoints,
  }) =>
      DashboardCurrentTrip(
        origin: origin,
        destination: destination,
        type: type,
        operator: operator,
        lineName: lineName,
        utcStart: utcStart,
        utcEnd: utcEnd,
        departureDelaySec: departureDelaySec ?? this.departureDelaySec,
        arrivalDelaySec: arrivalDelaySec ?? this.arrivalDelaySec,
        stops: waypoints == null ? stops : parseStops(waypoints),
        liveRefresh: liveRefresh,
      );

  factory DashboardCurrentTrip.fromJson(Map<String, dynamic> json) =>
      DashboardCurrentTrip(
        origin: _string(json['origin_station']),
        destination: _string(json['destination_station']),
        type: VehicleType.fromString(_stringOrNull(json['type'])),
        operator: _stringOrNull(json['operator']),
        lineName: _stringOrNull(json['line_name']),
        utcStart: _utcDateTime(json['utc_start_datetime'] ?? json['start_datetime']),
        utcEnd: _utcDateTime(json['utc_end_datetime'] ?? json['end_datetime']),
        departureDelaySec: _int(json['departure_delay']),
        arrivalDelaySec: _int(json['arrival_delay']),
        stops: parseStops(json['waypoints']),
        liveRefresh: json['live_refresh'] == true,
      );

  /// The named stops of a trip's `waypoints`: a JSON string (or the decoded
  /// list) of points, those picked from a timetable carrying a `stop`.
  static List<DashboardStop> parseStops(Object? waypoints) {
    Object? list = waypoints;
    if (list is String) {
      if (list.trim().isEmpty) return const [];
      try {
        list = jsonDecode(list);
      } on FormatException {
        return const [];
      }
    }
    if (list is! List) return const [];
    final stops = <DashboardStop>[];
    for (final w in list) {
      if (w is! Map) continue;
      final stop = w['stop'];
      if (stop is! Map) continue;
      final name = _stringOrNull(stop['name']);
      if (name == null) continue;
      final live = stop['arr_rt'] ?? stop['dep_rt'];
      final planned = stop['arr'] ?? stop['dep'];
      stops.add(DashboardStop(
        name: name,
        time: _utcDateTime(live ?? planned),
        live: live != null,
      ));
    }
    return stops;
  }
}

/// What the live refresh of the trip in progress gave (`current/live`).
@immutable
class DashboardLiveUpdate {
  const DashboardLiveUpdate({
    required this.available,
    this.departureDelaySec,
    this.arrivalDelaySec,
    this.waypoints,
  });

  final bool available;
  final int? departureDelaySec;
  final int? arrivalDelaySec;
  final Object? waypoints;

  factory DashboardLiveUpdate.fromJson(Map<String, dynamic> json) =>
      DashboardLiveUpdate(
        available: json['available'] == true,
        departureDelaySec: _intOrNull(json['departure_delay']),
        arrivalDelaySec: _intOrNull(json['arrival_delay']),
        waypoints: json['waypoints'],
      );
}

/// A friend's trip.
@immutable
class DashboardFriendTrip {
  const DashboardFriendTrip({
    required this.tripId,
    required this.username,
    required this.origin,
    required this.destination,
    required this.type,
    this.start,
    this.operator,
    this.km = 0,
  });

  final int? tripId;
  final String username;
  final String origin;
  final String destination;
  final VehicleType type;
  final DateTime? start;
  final String? operator;
  final int km;

  factory DashboardFriendTrip.fromJson(Map<String, dynamic> json) =>
      DashboardFriendTrip(
        tripId: _intOrNull(json['trip_id']),
        username: _string(json['username']),
        origin: _string(json['origin']),
        destination: _string(json['destination']),
        type: VehicleType.fromString(_stringOrNull(json['type'])),
        start: _localDateTime(json['start']),
        operator: _stringOrNull(json['operator']),
        km: _int(json['km']),
      );
}

/// The friends' trips (`dashboard_friends`).
@immutable
class DashboardFriends {
  const DashboardFriends({
    required this.current,
    required this.recent,
    required this.upcoming,
    required this.hasFriends,
  });

  final List<DashboardFriendTrip> current;
  final List<DashboardFriendTrip> recent;
  final List<DashboardFriendTrip> upcoming;
  final bool hasFriends;

  bool get isEmpty => current.isEmpty && recent.isEmpty && upcoming.isEmpty;

  factory DashboardFriends.fromJson(Map<String, dynamic> json) {
    List<DashboardFriendTrip> list(String key) =>
        [for (final t in _maps(json[key])) DashboardFriendTrip.fromJson(t)];
    return DashboardFriends(
      current: list('current'),
      recent: list('recent'),
      upcoming: list('upcoming'),
      hasFriends: json['has_friends'] == true,
    );
  }
}

/// The user's rank for one vehicle type, or all of them.
@immutable
class DashboardRank {
  const DashboardRank({
    required this.kmRank,
    required this.tripsRank,
    required this.total,
    required this.trips,
    required this.km,
  });

  final int kmRank;
  final int tripsRank;

  /// How many users are ranked.
  final int total;
  final int trips;
  final int km;

  factory DashboardRank.fromJson(Map<String, dynamic> json) => DashboardRank(
        kmRank: _int(json['km_rank']),
        tripsRank: _int(json['trips_rank']),
        total: _int(json['total']),
        trips: _int(json['trips']),
        km: _int(json['km']),
      );
}

/// The ranks per vehicle type (`dashboard_leaderboard`).
@immutable
class DashboardLeaderboard {
  const DashboardLeaderboard({this.all, this.byType = const {}});

  /// All types together.
  final DashboardRank? all;

  /// One rank per vehicle type, the most travelled (in km) first.
  final Map<VehicleType, DashboardRank> byType;

  bool get isEmpty => all == null && byType.isEmpty;

  /// The rank of [type], or of all types when null.
  DashboardRank? rankOf(VehicleType? type) => type == null ? all : byType[type];

  factory DashboardLeaderboard.fromJson(Map<String, dynamic> json) {
    DashboardRank? all;
    final byType = <VehicleType, DashboardRank>{};
    for (final e in json.entries) {
      if (e.value is! Map) continue;
      final rank = DashboardRank.fromJson(_map(e.value));
      if (e.key == 'all') {
        all = rank;
      } else {
        final type = VehicleType.fromString(e.key);
        if (type == VehicleType.unknown) continue;
        // "air" and "plane" both read as plane: keep the bigger one.
        final previous = byType[type];
        if (previous == null || previous.km < rank.km) byType[type] = rank;
      }
    }
    final sorted = byType.entries.toList()
      ..sort((a, b) => b.value.km.compareTo(a.value.km));
    return DashboardLeaderboard(all: all, byType: Map.fromEntries(sorted));
  }
}

/// A name with a number of trips (an operator, a route).
@immutable
class DashboardNamedCount {
  const DashboardNamedCount({required this.name, required this.count, this.logo});

  final String name;
  final int count;
  final String? logo;
}

/// A country with the kilometres travelled in it.
@immutable
class DashboardCountry {
  const DashboardCountry({required this.code, required this.km});

  final String code;
  final int km;
}

/// The longest trip.
@immutable
class DashboardLongestTrip {
  const DashboardLongestTrip({
    required this.origin,
    required this.destination,
    required this.km,
  });

  final String origin;
  final String destination;
  final int km;
}

/// The fastest trip, by average speed.
@immutable
class DashboardFastestTrip {
  const DashboardFastestTrip({
    required this.origin,
    required this.destination,
    required this.speedKmh,
  });

  final String origin;
  final String destination;
  final int speedKmh;
}

/// The longest run of days with a trip.
@immutable
class DashboardStreak {
  const DashboardStreak({required this.days, this.start, this.end});

  final int days;
  final DateTime? start;
  final DateTime? end;
}

/// The money spent, in the user's currency.
@immutable
class DashboardMoney {
  const DashboardMoney({
    required this.total,
    required this.currency,
    this.byType = const {},
  });

  final double total;
  final String currency;

  /// The biggest share first.
  final Map<VehicleType, double> byType;

  bool get isEmpty => total <= 0;
}

/// One vehicle type's figures.
@immutable
class DashboardModeStat {
  const DashboardModeStat({
    required this.type,
    required this.trips,
    required this.km,
    required this.durationSec,
  });

  final VehicleType type;
  final int trips;
  final double km;
  final int durationSec;
}

/// The part of `dashboard_year` that comes twice, for all time and for the
/// chosen year: highlights, records, money and modes.
@immutable
class DashboardScopeStats {
  const DashboardScopeStats({
    this.topOperators = const [],
    this.topRoutes = const [],
    this.topCountries = const [],
    this.longest,
    this.fastest,
    this.streak,
    this.money,
    this.modes = const [],
  });

  final List<DashboardNamedCount> topOperators;
  final List<DashboardNamedCount> topRoutes;

  /// The first three, by km on the ground.
  final List<DashboardCountry> topCountries;
  final DashboardLongestTrip? longest;
  final DashboardFastestTrip? fastest;
  final DashboardStreak? streak;
  final DashboardMoney? money;

  /// The most travelled (in km) first.
  final List<DashboardModeStat> modes;

  bool get hasHighlights =>
      topOperators.isNotEmpty || topRoutes.isNotEmpty || topCountries.isNotEmpty;
  bool get hasRecords => longest != null || fastest != null || streak != null;

  /// [suffix] is `alltime` or `ytd`.
  factory DashboardScopeStats.fromJson(Map<String, dynamic> json, String suffix) {
    final longest = _map(json['longest_trip_$suffix']);
    final fastest = _map(json['fastest_trip_$suffix']);
    final streak = _map(json['streak_$suffix']);
    final money = _map(json['money_$suffix']);

    final moneyByType = <VehicleType, double>{};
    for (final e in _map(money['by_type']).entries) {
      final type = VehicleType.fromString(e.key);
      moneyByType[type] = (moneyByType[type] ?? 0) + _double(e.value);
    }
    moneyByType.removeWhere((_, v) => v <= 0);
    final moneySorted = moneyByType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final modes = [
      for (final m in _maps(json['mode_$suffix']))
        DashboardModeStat(
          type: VehicleType.fromString(_stringOrNull(m['type'])),
          trips: _int(m['trips']),
          km: _double(m['km']),
          durationSec: _int(m['sec']),
        ),
    ]..sort((a, b) => b.km.compareTo(a.km));

    return DashboardScopeStats(
      topOperators: [
        for (final o in _maps(json['top_operators_$suffix']))
          if (_stringOrNull(o['name']) != null)
            DashboardNamedCount(
              name: _string(o['name']),
              count: _int(o['trips'] ?? o['count']),
              logo: _stringOrNull(o['logo']),
            ),
      ],
      topRoutes: [
        for (final r in _maps(json['top_routes_$suffix']))
          if (_stringOrNull(r['name']) != null)
            DashboardNamedCount(name: _string(r['name']), count: _int(r['count'])),
      ],
      topCountries: [
        for (final c in _maps(json['top_countries_$suffix']).take(3))
          if (_stringOrNull(c['code']) != null)
            DashboardCountry(code: _string(c['code']), km: _int(c['km'])),
      ],
      longest: longest.isEmpty
          ? null
          : DashboardLongestTrip(
              origin: _string(longest['origin']),
              destination: _string(longest['destination']),
              km: _int(longest['km']),
            ),
      fastest: fastest.isEmpty
          ? null
          : DashboardFastestTrip(
              origin: _string(fastest['origin']),
              destination: _string(fastest['destination']),
              speedKmh: _int(fastest['speed']),
            ),
      streak: streak.isEmpty
          ? null
          : DashboardStreak(
              days: _int(streak['days']),
              start: _localDateTime(streak['start']),
              end: _localDateTime(streak['end']),
            ),
      money: money.isEmpty
          ? null
          : DashboardMoney(
              total: _double(money['total']),
              currency: _stringOrNull(money['currency']) ?? 'EUR',
              byType: Map.fromEntries(moneySorted),
            ),
      modes: modes,
    );
  }
}

/// Where the user stands among all users for the year, as a percent rank.
@immutable
class DashboardPercentile {
  const DashboardPercentile({
    required this.km,
    required this.trips,
    required this.totalUsers,
  });

  /// The share of users the user travelled more than, 0 to 100.
  final double km;
  final double trips;
  final int totalUsers;

  /// "Top N %" by distance.
  int get topKmPercent => (100 - km).round().clamp(1, 100);
}

/// The busiest month of the year.
@immutable
class DashboardBusiestMonth {
  const DashboardBusiestMonth({required this.month, required this.trips});

  /// 1 to 12.
  final int month;
  final int trips;
}

/// A year's summary (`dashboard_year?year=`): its own figures, and the
/// highlights for all time and for that year.
@immutable
class DashboardYear {
  const DashboardYear({
    required this.year,
    required this.totalTrips,
    required this.totalKm,
    required this.durationSec,
    required this.allTime,
    required this.ytd,
    this.tripsChange,
    this.kmChange,
    this.busiestMonth,
    this.percentile,
  });

  final int year;
  final int totalTrips;
  final int totalKm;
  final int durationSec;

  /// The change against the same part of the year before, in %.
  final int? tripsChange;
  final int? kmChange;
  final DashboardBusiestMonth? busiestMonth;
  final DashboardPercentile? percentile;
  final DashboardScopeStats allTime;
  final DashboardScopeStats ytd;

  int get hours => (durationSec / 3600).round();

  factory DashboardYear.fromJson(Map<String, dynamic> json) {
    final busiest = _map(json['busiest_month']);
    final percentile = _map(json['percentile']);
    final month = _int(busiest['month']);
    return DashboardYear(
      year: _int(json['year']),
      totalTrips: _int(json['total_trips']),
      totalKm: _int(json['total_km']),
      durationSec: _int(json['total_duration']),
      tripsChange: _intOrNull(json['trips_change']),
      kmChange: _intOrNull(json['km_change']),
      busiestMonth: month >= 1 && month <= 12
          ? DashboardBusiestMonth(month: month, trips: _int(busiest['trips']))
          : null,
      percentile: percentile.isEmpty
          ? null
          : DashboardPercentile(
              km: _double(percentile['km']),
              trips: _double(percentile['trips']),
              totalUsers: _int(percentile['total_users']),
            ),
      allTime: DashboardScopeStats.fromJson(json, 'alltime'),
      ytd: DashboardScopeStats.fromJson(json, 'ytd'),
    );
  }
}
