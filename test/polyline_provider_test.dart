import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';

/// A [TripsProvider] whose derived year/type lists and polyline revision are
/// driven by the test. `repository` stays null so the provider never kicks off
/// a real (isolate + cache + DB) reload; the tests populate polylines through
/// the public upsert path and only exercise the re-filter-on-notify logic.
class _FakeTrips extends TripsProvider {
  TripsRepository? repo;
  int polylineRev = -1;
  List<int> yrs = [];
  List<VehicleType> vehicles = [];

  void bump() => notifyListeners();

  @override
  TripsRepository? get repository => repo;

  @override
  int get polylineRevision => polylineRev;

  @override
  List<int> get years => yrs;

  @override
  List<VehicleType> get vehicleTypes => vehicles;
}

/// A [TripsRepository] holding no paths. It is only made non-null right before
/// a notify so [PolylineProvider._syncWithTrips] proceeds past its
/// "repository == null" guard without ever kicking off a real reload.
class _EmptyRepo implements TripsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Trips _trip({
  required int id,
  required DateTime start,
  required VehicleType type,
}) =>
    Trips(
      uid: '$id',
      username: 'u',
      originStation: 'A',
      destinationStation: 'B',
      startDatetime: start,
      endDatetime: start.add(const Duration(hours: 1)),
      estimatedTripDuration: 3600,
      tripLength: 100,
      operatorName: 'op',
      countries: '{}',
      lineName: 'L',
      created: start,
      lastModified: start,
      type: type,
      path: '',
      pathPoints: const [
        LatLng(35.0, 135.0),
        LatLng(35.1, 135.1),
      ],
      visibility: TripVisibility.public,
    );

void main() {
  late SettingsProvider settings;
  late _FakeTrips trips;
  late PolylineProvider polylines;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsProvider();
    await settings.ready;
    trips = _FakeTrips();
    polylines = PolylineProvider()
      ..updateDependencies(trips: trips, settings: settings);
  });

  tearDown(() => polylines.dispose());

  test('paths loaded before the year/type lists appear are shown once they do',
      () async {
    // A 2026 train trip with a path is loaded while the trips provider has no
    // years/types yet (the derived lists finish loading after the polyline
    // load). Under the default "All" filter this drops every polyline.
    polylines.upsertPolylinesFromTrips([
      _trip(id: 1, start: DateTime(2026, 5, 1), type: VehicleType.train),
    ]);
    expect(polylines.polylines, hasLength(1));
    expect(polylines.renderedPolylines, isEmpty);

    // The derived lists finish; the trips provider notifies without bumping
    // the polyline revision. The map must now show the already-loaded path.
    trips
      ..repo = _EmptyRepo()
      ..yrs = [2026]
      ..vehicles = [VehicleType.train]
      ..bump();

    await pumpEventQueue();
    expect(polylines.renderedPolylines, hasLength(1));
  });

  test('no rebuild when the year/type universe is unchanged', () async {
    trips
      ..yrs = [2026]
      ..vehicles = [VehicleType.train];
    polylines.upsertPolylinesFromTrips([
      _trip(id: 1, start: DateTime(2026, 5, 1), type: VehicleType.train),
    ]);
    final before = polylines.renderRevision;

    trips
      ..repo = _EmptyRepo()
      ..bump();
    await pumpEventQueue();

    expect(polylines.renderRevision, before);
  });
}