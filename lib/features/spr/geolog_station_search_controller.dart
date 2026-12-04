import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';

/// Looks up the stations within [distanceLimitMeters] of a position
/// (`TrainlogProvider.findStationsFromCoordinate`).
typedef StationLookup =
    Future<List<StationCandidate>> Function(
      double lat,
      double long, {
      required int distanceLimitMeters,
    });

/// The station search of a Geolog's note, shared by its Material page and
/// its iOS glass search: the stations around the Geolog's position, nearest
/// first, and their filtering by name or address.
class GeologStationSearchController extends ChangeNotifier {
  GeologStationSearchController({
    required this.lat,
    required this.long,
    required StationLookup lookup,
    required int Function() radiusSetting,
  }) : _lookup = lookup,
       _radiusSetting = radiusSetting;

  /// The search reaches at least this far, whatever the Geolog radius
  /// setting, so a station the recording missed can still be found.
  static const int minimumRadiusMeters = 1000;

  final double lat;
  final double long;
  final StationLookup _lookup;

  /// The Geolog radius setting, in metres, read when the stations are
  /// looked up.
  final int Function() _radiusSetting;

  List<StationCandidate>? _stations;
  Future<void>? _loading;
  bool _failed = false;
  String _query = '';
  bool _disposed = false;

  /// The stations are being looked up: there is nothing to list yet.
  bool get isLoading => _stations == null && !_failed;

  /// The last lookup failed. It is not kept: [load] tries again.
  bool get failed => _failed;

  /// What the stations are filtered by.
  String get query => _query;

  set query(String value) {
    if (value == _query) return;
    _query = value;
    _notify();
  }

  /// The stations matching [query], nearest first; empty until loaded.
  List<StationCandidate> get results => matching(_query);

  /// The loaded stations whose name or address contains [query], nearest
  /// first; all of them for an empty query.
  List<StationCandidate> matching(String query) {
    final stations = _stations ?? const <StationCandidate>[];
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return stations;
    return stations
        .where(
          (s) =>
              (s.$1 ?? '').toLowerCase().contains(q) ||
              (s.$2 ?? '').toLowerCase().contains(q),
        )
        .toList();
  }

  /// Looks the stations up, once: a second call waits for the first, and
  /// does nothing once they are known. After a failure it looks them up
  /// again.
  Future<void> load() {
    if (_stations != null) return Future.value();
    return _loading ??= _load();
  }

  Future<void> _load() async {
    if (_failed) {
      _failed = false;
      _notify();
    }
    try {
      final stations = await _lookup(
        lat,
        long,
        distanceLimitMeters: math.max(_radiusSetting(), minimumRadiusMeters),
      );
      _stations = stations..sort((a, b) => a.$4.compareTo(b.$4));
    } catch (e) {
      debugPrint('Geolog station search failed: $e');
      _failed = true;
    } finally {
      _loading = null;
      _notify();
    }
  }

  /// The stations matching [query], looked up first if they are not known
  /// (or if the last lookup failed).
  Future<List<StationCandidate>> search(String query) async {
    await load();
    return matching(query);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
