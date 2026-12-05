import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:trainlog_app/core/data/models/ranking_model.dart';
import 'package:trainlog_app/core/data/models/ranking.dart';
import 'package:trainlog_app/core/providers/session_recovery_reload.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';

/// Drives the native Ranking feature: which leaderboard is shown, how it is
/// sorted, and the loaded/normalized rows.
///
/// Data is fetched through [TrainlogProvider.rankingApi]. The competitive
/// [RankingDisplayEntry.rank] is computed from the active [sortUnit] (highest
/// first) and is independent of the display-only [alphabetical] / [descending]
/// toggles.
class RankingProvider extends ChangeNotifier with SessionRecoveryReload {
  final TrainlogProvider _trainlog;

  RankingProvider(this._trainlog) {
    initSessionRecovery(_trainlog, load);
  }

  // ── UI state ───────────────────────────────────────────────────────────────

  RankingSelection _selection = const RankingSelection.all();
  RankingSortUnit _sortUnit = RankingSortUnit.distance;
  bool _alphabetical = false;
  bool _descending = true;

  RankingSelection get selection => _selection;
  RankingSortUnit get sortUnit => _sortUnit;
  bool get alphabetical => _alphabetical;
  bool get descending => _descending;

  /// World-squares has a single (percentage) unit, so the unit dropdown is
  /// hidden for it.
  bool get showsUnitDropdown => availableUnits.isNotEmpty;

  /// The sort units offered for the current selection.
  ///
  /// Carbon exposes three (CO2e/km, total CO2e, distance); world-squares and
  /// country none (single metric); everything else distance/trips.
  List<RankingSortUnit> get availableUnits {
    switch (_selection.type) {
      case RankingType.carbon:
        return const [
          RankingSortUnit.carbonPerKm,
          RankingSortUnit.totalCarbon,
          RankingSortUnit.distance,
        ];
      case RankingType.worldSquares:
      case RankingType.country:
        return const [];
      default:
        return const [RankingSortUnit.distance, RankingSortUnit.trips];
    }
  }

  /// The current user's login name, used to highlight their row.
  String? get currentUsername => _trainlog.username;

  // ── Data state ───────────────────────────────────────────────────────────────

  bool _loading = false;
  String? _error;
  List<RankingDisplayEntry> _ranked = const [];

  bool get isLoading => _loading;
  String? get error => _error;

  /// All rows with their competitive rank assigned.
  List<RankingDisplayEntry> get entries => _ranked;

  /// The number of users on the current leaderboard.
  int get participantCount => _ranked.length;

  /// The highest rank number on the current leaderboard. With competition
  /// ("1224") ranking, tied rows share a rank, so this can be lower than the
  /// number of ranked users.
  int get maxRank {
    var max = 0;
    for (final e in _ranked) {
      if (e.rank > max) max = e.rank;
    }
    return max;
  }

  /// The current user's row, if they appear in the leaderboard.
  RankingDisplayEntry? get currentUserEntry {
    final me = _trainlog.username;
    if (me == null) return null;
    for (final e in _ranked) {
      if (e.username.toLowerCase() == me.toLowerCase()) return e;
    }
    return null;
  }

  /// Rows in the order they should be displayed (applies the alphabetical and
  /// direction toggles without touching the competitive rank).
  List<RankingDisplayEntry> get displayEntries {
    final list = List<RankingDisplayEntry>.of(_ranked);
    if (_alphabetical) {
      // Natural order: A→Z.
      list.sort(
        (a, b) => a.username.toLowerCase().compareTo(b.username.toLowerCase()),
      );
    } else {
      // Natural order: best metric first (lowest for CO2e/km, highest else).
      list.sort(_compareBest);
    }
    if (!_descending) {
      return list.reversed.toList();
    }
    return list;
  }

  // ── Mutations ────────────────────────────────────────────────────────────────

  void select(RankingSelection selection) {
    if (selection == _selection || !selection.type.isImplemented) return;
    _selection = selection;
    // Carbon defaults to CO2e/km; otherwise keep the current unit when it is
    // still valid, else fall back to the first available one.
    if (selection.type == RankingType.carbon) {
      _sortUnit = RankingSortUnit.carbonPerKm;
    } else {
      final units = availableUnits;
      if (units.isNotEmpty && !units.contains(_sortUnit)) {
        _sortUnit = units.first;
      }
    }
    unawaited(load());
  }

  set sortUnit(RankingSortUnit unit) {
    if (unit == _sortUnit) return;
    _sortUnit = unit;
    _assignRanks(); // ranking metric changed
    notifyListeners();
  }

  void toggleAlphabetical() {
    _alphabetical = !_alphabetical;
    notifyListeners();
  }

  void toggleDirection() {
    _descending = !_descending;
    notifyListeners();
  }

  // ── Loading ──────────────────────────────────────────────────────────────────

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Safe [notifyListeners] that does nothing once the provider is disposed —
  /// async loads may still resolve after the user has left the page.
  void _safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    _ranked = const [];
    _safeNotify();

    try {
      final entries = await _fetch(_selection);
      if (_disposed) return;
      _ranked = entries;
      _assignRanks();
    } catch (e) {
      if (_disposed) return;
      _error = e.toString();
      _ranked = const [];
    }

    _loading = false;
    _safeNotify();
  }

  Future<List<RankingDisplayEntry>> _fetch(RankingSelection selection) async {
    switch (selection.type) {
      case RankingType.all:
        final res = await _trainlog.fetchRankingAll();
        return _fromLeaderboard(res);
      case RankingType.vehicles:
        final res =
            await _trainlog.fetchRankingForVehicle(selection.vehicle!);
        return _fromLeaderboard(res);
      case RankingType.worldSquares:
        final res = await _trainlog.fetchRankingForWorldSquares();
        return _fromWorldSquares(res);
      case RankingType.carbon:
        final res = await _trainlog.fetchRankingForCarbonFootprint();
        return _fromCarbon(res);
      case RankingType.country:
        final res = await _trainlog.fetchRankingForCountry();
        return _fromCountry(res);
      case RankingType.railwayCoverage:
        // Railway Coverage has its own view and provider.
        return const [];
    }
  }

  List<RankingDisplayEntry> _fromCountry(
    RankingResult<CountryLeaderboardEntry> res,
  ) {
    return res.entries
        .map(
          (e) => RankingDisplayEntry(
            rank: 0,
            username: e.username,
            isNonPublic: e.isNonPublic,
            countryCount: e.countryCount,
            countriesVisited: e.countriesVisited,
          ),
        )
        .toList();
  }

  List<RankingDisplayEntry> _fromCarbon(
    RankingResult<CarbonLeaderboardEntry> res,
  ) {
    return res.entries
        .where((e) => e.trips > 0)
        .map(
          (e) => RankingDisplayEntry(
            rank: 0,
            username: e.username,
            isNonPublic: e.isNonPublic,
            distanceKm: e.totalDistance / 1000.0,
            trips: e.trips,
            totalCarbonKg: e.totalCarbon,
            // Backend sends kg/km; the UI works in g/km.
            carbonPerKmG: e.carbonPerKm * 1000.0,
            lastModified: e.lastModified,
          ),
        )
        .toList();
  }

  List<RankingDisplayEntry> _fromLeaderboard(
    RankingResult<LeaderboardEntry> res,
  ) {
    return res.entries
        .map(
          (e) => RankingDisplayEntry(
            rank: 0,
            username: e.username,
            isNonPublic: e.isNonPublic,
            distanceKm: e.length / 1000.0,
            trips: e.trips,
            lastModified: e.lastModified,
          ),
        )
        .toList();
  }

  List<RankingDisplayEntry> _fromWorldSquares(WorldSquaresResult res) {
    // Each coverage tier lists the users who reached that percentage. Flatten
    // to one row per user.
    final rows = <RankingDisplayEntry>[];
    for (final tier in res.coverages) {
      for (final user in tier.users) {
        rows.add(
          RankingDisplayEntry(
            rank: 0,
            username: user.username,
            isNonPublic: user.isNonPublic,
            percent: tier.percent,
          ),
        );
      }
    }
    return rows;
  }

  /// The raw value used for ranking under the active selection/unit. Two rows
  /// are tied only when this is exactly equal (regardless of how it is rounded
  /// for display).
  double metricOf(RankingDisplayEntry e) => _metric(e);

  /// The value used both for ranking and for the natural (value) display order.
  double _metric(RankingDisplayEntry e) {
    if (_selection.isWorldSquares) return e.percent ?? 0;
    if (_selection.isCountry) return e.countryCount.toDouble();
    switch (_sortUnit) {
      case RankingSortUnit.distance:
        return e.distanceKm;
      case RankingSortUnit.trips:
        return e.trips.toDouble();
      case RankingSortUnit.totalCarbon:
        return e.totalCarbonKg;
      case RankingSortUnit.carbonPerKm:
        return e.carbonPerKmG;
    }
  }

  /// Orders entries "best first": lowest value when the active unit favours low
  /// values (CO2e/km), highest otherwise. Ties break deterministically by
  /// username so the competitive rank and the displayed order stay in sync
  /// (otherwise equal values — e.g. many 0 g/km rows — would sort arbitrarily).
  int _compareBest(RankingDisplayEntry a, RankingDisplayEntry b) {
    final lowerBetter = _sortUnit.lowerIsBetter &&
        !_selection.isWorldSquares &&
        !_selection.isCountry;
    final cmp = _metric(a).compareTo(_metric(b));
    if (cmp != 0) return lowerBetter ? cmp : -cmp;
    return a.username.toLowerCase().compareTo(b.username.toLowerCase());
  }

  /// (Re)assigns competitive ranks by the active metric, best first, using
  /// standard competition ranking ("1224"): rows with the exact same metric
  /// value share one rank, and the next distinct value resumes at its absolute
  /// position. This keeps the rank stable across the alphabetical and direction
  /// toggles — tied users always carry the same number wherever they appear.
  void _assignRanks() {
    final sorted = List<RankingDisplayEntry>.of(_ranked)..sort(_compareBest);
    var rank = 0;
    double? previous;
    for (var i = 0; i < sorted.length; i++) {
      final value = _metric(sorted[i]);
      if (i == 0 || value != previous) {
        rank = i + 1;
        previous = value;
      }
      sorted[i] = sorted[i].copyWithRank(rank);
    }
    _ranked = sorted;
  }
}
