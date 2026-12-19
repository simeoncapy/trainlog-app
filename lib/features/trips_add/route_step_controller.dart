import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart'
    show StationInfo;
import 'package:trainlog_app/utils/debounced_search.dart';

/// State and actions of the route step, shared by its views: the two ends
/// of the trip, their swap, and the station search, which waits for a
/// pause in the typing before asking the server.
class RouteStepController extends ChangeNotifier {
  RouteStepController({
    required this.model,
    required Future<List<StationInfo>> Function(
      String query,
      VehicleType vehicle,
    )
    fetchStations,
    Duration searchPause = const Duration(milliseconds: 400),
  }) : _fetchStations = fetchStations,
       _stationSearch = DebouncedSearch<StationInfo>(delay: searchPause);

  final TripFormModel model;
  final Future<List<StationInfo>> Function(String query, VehicleType vehicle)
  _fetchStations;
  final DebouncedSearch<StationInfo> _stationSearch;

  late final RouteEndpointController departure = RouteEndpointController(
    model: model,
    isDeparture: true,
  );
  late final RouteEndpointController arrival = RouteEndpointController(
    model: model,
    isDeparture: false,
  );

  RouteEndpointController end({required bool isDeparture}) =>
      isDeparture ? departure : arrival;

  int _searchId = 0;
  bool _disposed = false;

  /// What the last station search found.
  List<StationInfo> stationResults = const [];

  /// A request is on its way (not while waiting for the typing to pause).
  bool isSearchingStations = false;

  /// The departure becomes the arrival, and the other way round.
  void swap() {
    model.switchDepartureArrival();
    departure.reload();
    arrival.reload();
  }

  /// Searches the stations once [query] has stopped changing. The result is
  /// also kept in [stationResults]. A blank query, a search replaced by a
  /// newer one and a search that fails all find nothing.
  Future<List<StationInfo>> searchStations(
    String query,
    VehicleType vehicle,
  ) async {
    final id = ++_searchId;
    if (query.trim().isEmpty) {
      _stationSearch.cancel();
      _setSearch(results: const [], searching: false);
      return const [];
    }
    final found = await _stationSearch.run(() {
      if (id == _searchId) _setSearch(searching: true);
      return _fetchStations(query, vehicle);
    });
    // Replaced meanwhile: the newer search will say when it is done.
    if (id != _searchId) return found;
    _setSearch(results: found, searching: false);
    return found;
  }

  /// Forgets the results and drops the search under way.
  void clearStationSearch() {
    _searchId++;
    _stationSearch.cancel();
    _setSearch(results: const [], searching: false);
  }

  void _setSearch({List<StationInfo>? results, required bool searching}) {
    if (_disposed) return;
    if (results != null) stationResults = results;
    isSearchingStations = searching;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stationSearch.dispose();
    departure.dispose();
    arrival.dispose();
    super.dispose();
  }
}

/// What one end of the trip holds in one entry mode.
class EndpointDraft {
  EndpointDraft({
    this.name = '',
    this.baseName,
    this.lat,
    this.long,
    this.address = '',
  });

  String name;
  String? baseName;
  double? lat;
  double? long;
  String address;
}

/// One end of the trip (departure or arrival) in the route step: found by
/// name (a station picked in the search) or entered by hand (a name and
/// coordinates, or a marker moved on the map). Each mode keeps its own
/// values, so switching back and forth loses nothing; the active mode's
/// values are written to [model]. When [model] is changed from elsewhere (a
/// swap, stations cleared by another vehicle type), the end is read again.
class RouteEndpointController extends ChangeNotifier {
  RouteEndpointController({required this.model, required this.isDeparture}) {
    reload();
    model.addListener(_followModel);
  }

  final TripFormModel model;
  final bool isDeparture;

  bool _manual = false;
  EndpointDraft _byName = EndpointDraft();
  EndpointDraft _byHand = EndpointDraft(lat: 0, long: 0);

  bool get manual => _manual;
  EndpointDraft get current => _manual ? _byHand : _byName;

  bool get hasError => isDeparture
      ? model.departureHasError && model.highlightDepartureErrors
      : model.arrivalHasError && model.highlightArrivalErrors;

  /// Whether [model] holds what this end last read or wrote.
  bool get _matchesModel {
    final m = model;
    final d = current;
    final geo = isDeparture ? m.departureGeoMode : m.arrivalGeoMode;
    final name = isDeparture ? m.departureStationName : m.arrivalStationName;
    final lat = isDeparture ? m.departureLat : m.arrivalLat;
    final long = isDeparture ? m.departureLong : m.arrivalLong;
    if (geo != _manual || (name ?? '') != d.name) return false;
    // A point placed by hand without coordinates is read as 0, 0.
    return _manual
        ? (lat ?? 0) == (d.lat ?? 0) && (long ?? 0) == (d.long ?? 0)
        : lat == d.lat && long == d.long;
  }

  void _followModel() {
    if (!_matchesModel) reload();
  }

  /// Reads the end from [model] (on start, and after a swap).
  void reload() {
    final m = model;
    final geo = isDeparture ? m.departureGeoMode : m.arrivalGeoMode;
    final draft = EndpointDraft(
      name: (isDeparture ? m.departureStationName : m.arrivalStationName) ?? '',
      baseName: isDeparture
          ? m.departureStationBaseName
          : m.arrivalStationBaseName,
      lat: isDeparture ? m.departureLat : m.arrivalLat,
      long: isDeparture ? m.departureLong : m.arrivalLong,
      address: (isDeparture ? m.departureAddress : m.arrivalAddress) ?? '',
    );
    _manual = geo;
    if (geo) {
      _byHand = draft
        ..lat ??= 0
        ..long ??= 0;
      _byName = EndpointDraft();
    } else {
      _byName = draft;
      _byHand = EndpointDraft(lat: 0, long: 0);
    }
    notifyListeners();
  }

  void setManual(bool manual) {
    if (manual == _manual) return;
    _manual = manual;
    _write();
  }

  /// A station picked in the search; it replaces a point placed by hand.
  void pickStation({
    required String name,
    required String displayName,
    required double lat,
    required double long,
    required String address,
  }) {
    _manual = false;
    _byName = EndpointDraft(
      name: displayName,
      baseName: name,
      lat: lat,
      long: long,
      address: address,
    );
    _write();
  }

  /// A point placed by hand on the map, with its name.
  void placeManually({
    required String name,
    required double lat,
    required double long,
  }) {
    _manual = true;
    _byHand = EndpointDraft(name: name, lat: lat, long: long);
    _write();
  }

  void setManualName(String name) {
    _byHand.name = name;
    _write();
  }

  /// Coordinates typed by hand; text that is not a number clears them.
  void setManualCoordinates({String? lat, String? long}) {
    if (lat != null) _byHand.lat = double.tryParse(lat);
    if (long != null) _byHand.long = double.tryParse(long);
    _write();
  }

  /// The marker moved on the map (manual mode).
  void moveMarker(double lat, double long) {
    _byHand
      ..lat = lat
      ..long = long;
    if (isDeparture) {
      model.updateDepartureCoords(lat, long);
    } else {
      model.updateArrivalCoords(lat, long);
    }
    notifyListeners();
  }

  void _write() {
    final d = current;
    final name = d.name;
    final baseName = _manual ? d.name : (d.baseName ?? d.name);
    final address = _manual ? '' : d.address;
    if (isDeparture) {
      model.setDeparture(
        name: name,
        baseName: baseName,
        lat: d.lat,
        long: d.long,
        geoMode: _manual,
        address: address,
      );
      model.clearDepartureError();
    } else {
      model.setArrival(
        name: name,
        baseName: baseName,
        lat: d.lat,
        long: d.long,
        geoMode: _manual,
        address: address,
      );
      model.clearArrivalError();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    model.removeListener(_followModel);
    super.dispose();
  }
}
