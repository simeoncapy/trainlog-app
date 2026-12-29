import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/dashboard.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/services/api/dashboard_api.dart';

/// The sections of the dashboard, in page order, each with its pill in the
/// bar at the top.
enum DashboardSection {
  trips,
  friends,
  summary,
  ranking,
  highlights,
  records,
  money,
  modes,
}

/// The blocks of the page loaded on their own, each retried on its own.
enum DashboardBlockId { totals, trips, currentTrip, friends, year, leaderboard }

enum DashboardBlockStatus { loading, ready, failed }

/// The state of one block: loading, ready or failed. A reload (pull to
/// refresh) keeps the data it had while loading, so the page does not blink.
@immutable
class DashboardBlock<T> {
  const DashboardBlock._(this.status, this.data);

  const DashboardBlock.loading([T? previous])
      : this._(DashboardBlockStatus.loading, previous);
  const DashboardBlock.ready(T data) : this._(DashboardBlockStatus.ready, data);
  const DashboardBlock.failed([T? previous])
      : this._(DashboardBlockStatus.failed, previous);

  final DashboardBlockStatus status;
  final T? data;

  bool get isLoading => status == DashboardBlockStatus.loading;
  bool get hasFailed => status == DashboardBlockStatus.failed;
  bool get isReady => status == DashboardBlockStatus.ready;

  /// Nothing to show yet: the skeleton.
  bool get isFirstLoad => isLoading && data == null;
}

/// State and actions of the native dashboard: the blocks read from the
/// server's dashboard routes (all loaded at once, each with its own state),
/// the period chosen for the summary (a year, or all time when null), the
/// ranking's vehicle type, the folded lists, the live delays of the trip in
/// progress and the section the page is scrolled to.
class DashboardController extends ChangeNotifier {
  DashboardController({
    required DashboardApi api,
    required String username,
    String? currency,
    Future<Trips?> Function(int tripId)? findLocalTrip,
    DateTime Function()? clock,
    bool tick = true,
  })  : _api = api,
        _username = username,
        _currency = currency,
        _findLocalTrip = findLocalTrip,
        _clock = clock ?? DateTime.now,
        _tick = tick {
    _selectedYear = _clock().year;
    load();
  }

  final DashboardApi _api;
  final String _username;
  String? _currency;
  final Future<Trips?> Function(int tripId)? _findLocalTrip;
  final DateTime Function() _clock;
  final bool _tick;

  bool _disposed = false;
  Timer? _ticker;

  DashboardBlock<DashboardTotals> _totals = const DashboardBlock.loading();
  DashboardBlock<DashboardTrips> _trips = const DashboardBlock.loading();
  DashboardBlock<DashboardCurrentTrip?> _currentTrip =
      const DashboardBlock.loading();
  DashboardBlock<DashboardFriends> _friends = const DashboardBlock.loading();
  List<int> _years = const [];

  /// One summary per year asked for (all time reads the current year's).
  final Map<int, DashboardBlock<DashboardYear>> _yearBlocks = {};

  /// One leaderboard per period (null: all time).
  final Map<int?, DashboardBlock<DashboardLeaderboard>> _leaderboards = {};

  int? _selectedYear;
  VehicleType? _rankType;
  bool _upcomingExpanded = false;
  bool _recentExpanded = false;
  bool _stopsExpanded = false;
  DashboardSection _activeSection = DashboardSection.trips;

  bool _liveAvailable = false;
  bool _liveRefreshing = false;
  int _liveFailures = 0;

  // ─── State ──────────────────────────────────────────────────────────

  String get username => _username;

  /// The currency the money is asked in (the app's setting), or null for the
  /// account's. The summary's money says which one the server used.
  String? get currency => _currency;

  DateTime get now => _clock();

  int get currentYear => _clock().year;

  DashboardBlock<DashboardTotals> get totals => _totals;
  DashboardBlock<DashboardTrips> get trips => _trips;

  /// Ready with null data when no trip is in progress.
  DashboardBlock<DashboardCurrentTrip?> get currentTrip => _currentTrip;
  DashboardBlock<DashboardFriends> get friends => _friends;

  /// The summary of the chosen period. All time is the all-time half of the
  /// current year's summary.
  DashboardBlock<DashboardYear> get year =>
      _yearBlocks[_yearKey] ?? const DashboardBlock.loading();

  DashboardBlock<DashboardLeaderboard> get leaderboard =>
      _leaderboards[_selectedYear] ?? const DashboardBlock.loading();

  int get _yearKey => _selectedYear ?? currentYear;

  /// The highlights, records, money and modes of the chosen period.
  DashboardScopeStats? get scopeStats {
    final data = year.data;
    if (data == null) return null;
    return _selectedYear == null ? data.allTime : data.ytd;
  }

  /// The chosen year, or null for all time.
  int? get selectedYear => _selectedYear;
  bool get isAllTime => _selectedYear == null;

  /// The periods offered, the latest year first, then all time (null). The
  /// current year is always there, even without a trip yet.
  List<int?> get yearChoices {
    final years = {currentYear, ..._years}.toList()
      ..sort((a, b) => b.compareTo(a));
    return [...years, null];
  }

  /// The ranking's vehicle type, or null for all types.
  VehicleType? get rankType => _rankType;

  /// The types the user is ranked in: all (null), then the most travelled.
  List<VehicleType?> get rankTypes => [
        null,
        ...?leaderboard.data?.byType.keys,
      ];

  DashboardRank? get rank => leaderboard.data?.rankOf(_rankType);

  bool get upcomingExpanded => _upcomingExpanded;
  bool get recentExpanded => _recentExpanded;
  bool get stopsExpanded => _stopsExpanded;

  DashboardSection get activeSection => _activeSection;

  /// The trip in progress has live data on the server.
  bool get liveAvailable => _liveAvailable;
  bool get liveRefreshing => _liveRefreshing;

  /// How many live refreshes failed so far: a view says so when it grows.
  int get liveFailures => _liveFailures;

  // ─── Loading ────────────────────────────────────────────────────────

  /// Loads every block at once; each one changes on its own as it arrives.
  Future<void> load() => Future.wait([
        _loadTotals(),
        _loadTrips(),
        _loadCurrentTrip(),
        _loadFriends(),
        _loadYears(),
        _loadYear(_yearKey),
        _loadLeaderboard(_selectedYear),
      ]);

  /// Pull to refresh: everything again, the data shown kept until then.
  Future<void> refresh() {
    _yearBlocks.removeWhere((key, _) => key != _yearKey);
    _leaderboards.removeWhere((key, _) => key != _selectedYear);
    return load();
  }

  /// Loads [block] again, after it failed.
  Future<void> retry(DashboardBlockId block) => switch (block) {
        DashboardBlockId.totals => _loadTotals(),
        DashboardBlockId.trips => _loadTrips(),
        DashboardBlockId.currentTrip => _loadCurrentTrip(),
        DashboardBlockId.friends => _loadFriends(),
        DashboardBlockId.year => _loadYear(_yearKey),
        DashboardBlockId.leaderboard => _loadLeaderboard(_selectedYear),
      };

  Future<void> _loadTotals() async {
    _totals = DashboardBlock.loading(_totals.data);
    _notify();
    try {
      _totals = DashboardBlock.ready(await _api.fetchTotals(_username));
    } catch (e) {
      debugPrint('Dashboard totals failed: $e');
      _totals = DashboardBlock.failed(_totals.data);
    }
    _notify();
  }

  Future<void> _loadTrips() async {
    _trips = DashboardBlock.loading(_trips.data);
    _notify();
    try {
      _trips = DashboardBlock.ready(await _api.fetchTrips(_username));
    } catch (e) {
      debugPrint('Dashboard trips failed: $e');
      _trips = DashboardBlock.failed(_trips.data);
    }
    _notify();
  }

  Future<void> _loadCurrentTrip() async {
    _currentTrip = DashboardBlock.loading(_currentTrip.data);
    _notify();
    try {
      final trip = await _api.fetchCurrentTrip(_username);
      _currentTrip = DashboardBlock.ready(trip);
      _syncTicker();
      if (trip == null) {
        _liveAvailable = false;
        _stopsExpanded = false;
      } else if (trip.liveRefresh) {
        unawaited(_checkLive());
      }
    } catch (e) {
      debugPrint('Dashboard current trip failed: $e');
      _currentTrip = DashboardBlock.failed(_currentTrip.data);
    }
    _notify();
  }

  Future<void> _loadFriends() async {
    _friends = DashboardBlock.loading(_friends.data);
    _notify();
    try {
      _friends = DashboardBlock.ready(await _api.fetchFriends(_username));
    } catch (e) {
      debugPrint('Dashboard friends failed: $e');
      _friends = DashboardBlock.failed(_friends.data);
    }
    _notify();
  }

  Future<void> _loadYears() async {
    try {
      _years = await _api.fetchYears(_username);
      _notify();
    } catch (e) {
      // The chooser still offers the current year and all time.
      debugPrint('Dashboard years failed: $e');
    }
  }

  Future<void> _loadYear(int key) async {
    final currency = _currency;
    final previous = _yearBlocks[key]?.data;
    _yearBlocks[key] = DashboardBlock.loading(previous);
    _notify();
    DashboardBlock<DashboardYear> block;
    try {
      block = DashboardBlock.ready(
        await _api.fetchYear(_username, key, currency: currency),
      );
    } catch (e) {
      debugPrint('Dashboard year $key failed: $e');
      block = DashboardBlock.failed(previous);
    }
    // The currency changed meanwhile: the load it started will answer.
    if (currency != _currency) return;
    _yearBlocks[key] = block;
    _notify();
  }

  Future<void> _loadLeaderboard(int? key) async {
    final previous = _leaderboards[key]?.data;
    _leaderboards[key] = DashboardBlock.loading(previous);
    _notify();
    try {
      _leaderboards[key] = DashboardBlock.ready(
        await _api.fetchLeaderboard(_username, year: key),
      );
      _keepRankType();
    } catch (e) {
      debugPrint('Dashboard leaderboard $key failed: $e');
      _leaderboards[key] = DashboardBlock.failed(previous);
    }
    _notify();
  }

  // ─── Actions ────────────────────────────────────────────────────────

  /// Asks the money in [currency] from now on: the summary shown is loaded
  /// again (it keeps its figures until the new ones come), the other years
  /// are forgotten. The other blocks have no money and stay as they are.
  void setCurrency(String? currency) {
    if (currency == _currency) return;
    _currency = currency;
    _yearBlocks.removeWhere((key, _) => key != _yearKey);
    unawaited(_loadYear(_yearKey));
  }

  /// Shows the summary of [year], or of all time when null. Each period is
  /// loaded once; the totals at the top stay all time.
  void selectYear(int? year) {
    if (year == _selectedYear) return;
    _selectedYear = year;
    if (_yearBlocks[_yearKey]?.data == null) unawaited(_loadYear(_yearKey));
    if (_leaderboards[year]?.data == null) {
      unawaited(_loadLeaderboard(year));
    } else {
      _keepRankType();
    }
    _notify();
  }

  void selectRankType(VehicleType? type) {
    if (type == _rankType) return;
    _rankType = type;
    _notify();
  }

  /// A type the user has no rank in for this period falls back to all.
  void _keepRankType() {
    if (_rankType != null && leaderboard.data?.byType[_rankType] == null) {
      _rankType = null;
    }
  }

  void toggleUpcoming() {
    _upcomingExpanded = !_upcomingExpanded;
    _notify();
  }

  void toggleRecent() {
    _recentExpanded = !_recentExpanded;
    _notify();
  }

  void toggleStops() {
    _stopsExpanded = !_stopsExpanded;
    _notify();
  }

  /// The page was scrolled to [section] (or a pill was tapped).
  set activeSection(DashboardSection section) {
    if (section == _activeSection) return;
    _activeSection = section;
    _notify();
  }

  /// The trip as saved on the phone, for its details sheet; null when it is
  /// not there (not synced yet).
  Future<Trips?> localTrip(int tripId) async {
    final find = _findLocalTrip;
    if (find == null) return null;
    try {
      return await find(tripId);
    } catch (e) {
      debugPrint('Dashboard local trip $tripId failed: $e');
      return null;
    }
  }

  Future<void> _checkLive() async {
    try {
      final live = await _api.checkLive(_username);
      _liveAvailable = live.available;
    } catch (e) {
      debugPrint('Dashboard live check failed: $e');
      _liveAvailable = false;
    }
    _notify();
  }

  /// Loads the live delays of the trip in progress into it.
  Future<void> refreshLive() async {
    final trip = _currentTrip.data;
    if (trip == null || _liveRefreshing) return;
    _liveRefreshing = true;
    _notify();
    try {
      final live = await _api.refreshLive(_username);
      if (!live.available) {
        _liveAvailable = false;
      } else if (_currentTrip.data case final current?) {
        _currentTrip = DashboardBlock.ready(
          current.withLive(
            departureDelaySec: live.departureDelaySec,
            arrivalDelaySec: live.arrivalDelaySec,
            waypoints: live.waypoints,
          ),
        );
      }
    } catch (e) {
      debugPrint('Dashboard live refresh failed: $e');
      _liveFailures++;
    }
    _liveRefreshing = false;
    _notify();
  }

  /// While a trip is in progress, its progress moves on: the page is
  /// rebuilt every 30 seconds.
  void _syncTicker() {
    final running = _currentTrip.data != null;
    if (!_tick || !running) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }
    _ticker ??= Timer.periodic(const Duration(seconds: 30), (_) => _notify());
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    super.dispose();
  }
}
