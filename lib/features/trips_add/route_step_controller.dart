import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';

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
/// values are written to [model].
class RouteEndpointController extends ChangeNotifier {
  RouteEndpointController({required this.model, required this.isDeparture}) {
    reload();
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
}
