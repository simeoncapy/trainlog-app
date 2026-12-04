import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/time_moment.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/models/trips_filter.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';

/// The trips table: counts the trips matching a filter and Past / Future,
/// and reads them page by page as the table asks for its rows, sorted by
/// one of its columns.
class TripsTableController extends ChangeNotifier {
  TripsTableController({
    required TripsRepository repo,
    required this.filter,
    required this.timeMoment,
    this.pageSize = 50,
  }) : _repo = repo;

  final TripsRepository _repo;
  final TripsFilterResult? filter;
  final TimeMoment timeMoment;
  final int pageSize;

  final List<Trips?> _cache = [];
  int _rowCount = 0;
  String _sortKey = 'startTime';
  bool _sortAscending = true;

  /// Pages being read, so that each row of a page does not ask for it again.
  final Set<int> _fetching = {};

  /// Bumped when the rows are dropped: a page read before no longer counts.
  int _generation = 0;
  bool _disposed = false;

  /// Number of trips matching the filter, loaded or not.
  int get rowCount => _rowCount;

  bool get _future => timeMoment == TimeMoment.future;

  /// Counts the trips and drops the rows read so far: the first load, and
  /// when the trips changed while the query did not.
  Future<void> refresh() async {
    // No row is read until the count is known.
    _generation++;
    _fetching.clear();
    _cache.clear();
    try {
      final count = await _repo.countFilteredTrips(
        showFutureTrips: _future,
        filter: filter,
      );
      if (_disposed) return;
      _rowCount = count;
    } catch (e) {
      debugPrint('Trips table: count failed: $e');
      if (_disposed) return;
    }
    _dropRows();
    notifyListeners();
  }

  /// Sorts by the table column [key] (see [_columnOf]); the rows are read
  /// again.
  void sort(String key, {required bool ascending}) {
    _sortKey = key;
    _sortAscending = ascending;
    _dropRows();
    notifyListeners();
  }

  /// The trip of row [index], or null while its page is being read (the
  /// listeners are told when it is in).
  Trips? tripAt(int index) {
    if (index < 0 || index >= _cache.length) return null;
    final trip = _cache[index];
    if (trip == null) _fetchPage(index ~/ pageSize);
    return trip;
  }

  void _dropRows() {
    _generation++;
    _fetching.clear();
    _cache
      ..clear()
      ..addAll(List.filled(_rowCount, null));
  }

  Future<void> _fetchPage(int page) async {
    if (!_fetching.add(page)) return;
    final generation = _generation;
    try {
      final trips = await _repo.getTripsFiltered(
        showFutureTrips: _future,
        filter: filter,
        limit: pageSize,
        offset: page * pageSize,
        orderBy: '${_columnOf(_sortKey)} ${_sortAscending ? 'ASC' : 'DESC'}',
      );
      if (_disposed || generation != _generation) return;
      for (var i = 0; i < trips.length; i++) {
        final index = page * pageSize + i;
        if (index < _cache.length) _cache[index] = trips[i];
      }
      _fetching.remove(page);
      notifyListeners();
    } catch (e) {
      // The page stays in [_fetching]: its rows stay empty, instead of
      // being asked for again at each frame.
      debugPrint('Trips table: page $page failed: $e');
    }
  }

  /// The database column a table column sorts by. The columns without one
  /// of their own (origin / destination, arrival time) sort by start time.
  static String _columnOf(String key) {
    switch (key) {
      case 'type':
        return 'type';
      case 'origin':
        return 'origin_station';
      case 'destination':
        return 'destination_station';
      case 'startTime':
        return 'start_datetime';
      case 'endDatetime':
        return 'end_datetime';
      case 'operator':
        return 'operator';
      case 'lineName':
        return 'line_name';
      case 'tripLength':
        return 'trip_length';
      case 'visibility':
        return 'visibility';
      default:
        return 'start_datetime';
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
