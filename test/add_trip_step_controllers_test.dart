import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:latlong2/latlong.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart' show StationInfo;
import 'package:trainlog_app/features/trips_add/check_route_step_controller.dart';
import 'package:trainlog_app/features/trips_add/operator_step_controller.dart';
import 'package:trainlog_app/features/trips_add/route_step_controller.dart';
import 'package:trainlog_app/features/trips_add/when_step_controller.dart';
import 'package:trainlog_app/utils/date_utils.dart';

/// Paris Gare de Lyon and Lyon Part-Dieu: both in Europe/Paris.
void _parisToLyon(TripFormModel m) {
  m.setDeparture(
    name: 'Paris Gare de Lyon',
    baseName: 'Paris Gare de Lyon',
    lat: 48.8443,
    long: 2.3744,
    geoMode: false,
    address: '',
  );
  m.setArrival(
    name: 'Lyon Part-Dieu',
    baseName: 'Lyon Part-Dieu',
    lat: 45.7606,
    long: 4.8600,
    geoMode: false,
    address: '',
  );
}

void main() {
  group('OperatorStepController', () {
    late TripFormModel model;
    late OperatorStepController c;

    setUp(() {
      model = TripFormModel();
      c = OperatorStepController(
        model: model,
        repository: () => null,
        closestOperators: (q, limit) => const ['SNCF', 'SNCB']
            .where((o) => o.toLowerCase().startsWith(q.toLowerCase()))
            .take(limit)
            .toList(),
      );
    });

    tearDown(() => c.dispose());

    test('adds once, ignoring blanks', () {
      c.add('  ');
      c.add('SNCF');
      c.add('SNCF');
      expect(c.selected, ['SNCF']);
    });

    test('a typed name takes the known spelling', () {
      c.addTyped('sncf');
      c.addTyped('Trenitalia');
      expect(c.selected, ['SNCF', 'Trenitalia']);
    });

    test('search is empty for a blank query', () {
      expect(c.search(' '), isEmpty);
      expect(c.search('snc'), ['SNCF', 'SNCB']);
    });

    test('remove', () {
      c.add('SNCF');
      c.remove('SNCF');
      expect(c.selected, isEmpty);
    });
  });

  group('RouteEndpointController', () {
    test('a picked station is written to the model', () {
      final model = TripFormModel();
      final c = RouteEndpointController(model: model, isDeparture: true);
      c.pickStation(
        name: 'Paris Gare de Lyon',
        displayName: 'Paris Gare de Lyon (FR)',
        lat: 48.84,
        long: 2.37,
        address: 'Paris',
      );
      expect(model.departureStationName, 'Paris Gare de Lyon (FR)');
      expect(model.departureStationBaseName, 'Paris Gare de Lyon');
      expect(model.departureLat, 48.84);
      expect(model.departureGeoMode, isFalse);
    });

    test('a station picked after a point placed by hand replaces it', () {
      final model = TripFormModel();
      final c = RouteEndpointController(model: model, isDeparture: true);
      c.placeManually(name: 'Quai', lat: 45.0, long: 5.0);
      expect(model.departureGeoMode, isTrue);
      c.pickStation(
        name: 'Lyon Part-Dieu',
        displayName: 'Lyon Part-Dieu (FR)',
        lat: 45.76,
        long: 4.86,
        address: 'Lyon',
      );
      expect(c.manual, isFalse);
      expect(model.departureGeoMode, isFalse);
      expect(model.departureStationName, 'Lyon Part-Dieu (FR)');
      expect(model.departureLat, 45.76);
    });

    test('each mode keeps its values', () {
      final model = TripFormModel();
      final c = RouteEndpointController(model: model, isDeparture: false);
      c.pickStation(
        name: 'Lyon',
        displayName: 'Lyon',
        lat: 45.7,
        long: 4.8,
        address: '',
      );
      c.setManual(true);
      c.setManualName('Home');
      c.setManualCoordinates(lat: '1.5', long: 'x');
      expect(model.arrivalGeoMode, isTrue);
      expect(model.arrivalStationName, 'Home');
      expect(model.arrivalLat, 1.5);
      expect(model.arrivalLong, isNull);

      c.setManual(false);
      expect(model.arrivalStationName, 'Lyon');
      expect(model.arrivalLat, 45.7);
    });

    test('reload reads a swapped model', () {
      final model = TripFormModel();
      _parisToLyon(model);
      final c = RouteEndpointController(model: model, isDeparture: true);
      expect(c.current.name, 'Paris Gare de Lyon');
    });

    test('the marker moved by hand keeps the station found by name', () {
      final model = TripFormModel();
      _parisToLyon(model);
      final c = RouteEndpointController(model: model, isDeparture: true);
      c.setManual(true);
      c.moveMarker(10, 20);
      expect(model.departureLat, 10);
      expect(c.current.lat, 10);
      c.setManual(false);
      expect(model.departureStationName, 'Paris Gare de Lyon');
      expect(model.departureLat, 48.8443);
    });

    test('follows the trip when it is changed from elsewhere', () {
      final model = TripFormModel();
      _parisToLyon(model);
      final c = RouteEndpointController(model: model, isDeparture: true);
      var notified = 0;
      c.addListener(() => notified++);

      // Another vehicle type cleared the stations.
      model.setDeparture(
        name: null,
        lat: null,
        long: null,
        address: null,
        geoMode: false,
      );
      expect(c.current.name, '');
      expect(c.current.lat, isNull);
      expect(notified, 1);

      // Its own writes are not read back.
      c.setManual(true);
      c.setManualName('Halt');
      c.setManualCoordinates(lat: '', long: '2');
      expect(c.current.name, 'Halt');
      expect(c.current.lat, isNull);
      expect(c.current.long, 2);
      expect(notified, 4);

      c.dispose();
      model.setDepartureDisplayName('Elsewhere');
      expect(c.current.name, 'Halt');
    });
  });

  group('RouteStepController', () {
    const pause = Duration(milliseconds: 30);
    const timeout = Timeout(Duration(seconds: 5));
    const StationInfo lyon = (
      'Lyon Part-Dieu',
      'Lyon Part-Dieu (FR)',
      LatLng(45.76, 4.86),
      'Lyon',
      false,
    );

    late TripFormModel model;
    late List<String> queries;

    setUp(() {
      model = TripFormModel();
      _parisToLyon(model);
      queries = [];
    });

    RouteStepController make({bool fails = false}) => RouteStepController(
      model: model,
      searchPause: pause,
      fetchStations: (query, vehicle) async {
        queries.add(query);
        if (fails) throw StateError('offline');
        return [lyon];
      },
    );

    test('swap exchanges the two ends', () {
      final c = make();
      c.swap();
      expect(c.departure.current.name, 'Lyon Part-Dieu');
      expect(c.arrival.current.name, 'Paris Gare de Lyon');
      expect(c.end(isDeparture: true), same(c.departure));
      expect(model.departureStationName, 'Lyon Part-Dieu');
    });

    test('searches once the typing pauses; the spinner turns only while '
        'the request runs', () async {
      final c = make();
      final states = <bool>[];
      c.addListener(() => states.add(c.isSearchingStations));

      final first = c.searchStations('Ly', VehicleType.train);
      final second = c.searchStations('Lyo', VehicleType.train);
      expect(c.isSearchingStations, isFalse);
      expect(await first, isEmpty);
      expect(queries, isEmpty);
      expect(await second, [lyon]);
      expect(queries, ['Lyo']);
      expect(c.stationResults, [lyon]);
      expect(states, [true, false]);
    }, timeout: timeout);

    test('a blank query finds nothing at once and drops the search under '
        'way', () async {
      final c = make();
      final first = c.searchStations('Lyon', VehicleType.train);
      expect(await c.searchStations('  ', VehicleType.train), isEmpty);
      expect(await first, isEmpty);
      await Future<void>.delayed(pause * 2);
      expect(queries, isEmpty);
      expect(c.stationResults, isEmpty);
      expect(c.isSearchingStations, isFalse);
    }, timeout: timeout);

    test('a search that fails finds nothing and stops the spinner', () async {
      final c = make(fails: true);
      expect(await c.searchStations('Lyon', VehicleType.train), isEmpty);
      expect(c.isSearchingStations, isFalse);
    }, timeout: timeout);

    test('clearing forgets the results and the search under way', () async {
      final c = make();
      await c.searchStations('Lyon', VehicleType.train);
      expect(c.stationResults, isNotEmpty);
      final pending = c.searchStations('Paris', VehicleType.train);
      c.clearStationSearch();
      expect(await pending, isEmpty);
      expect(c.stationResults, isEmpty);
      expect(c.isSearchingStations, isFalse);
    }, timeout: timeout);

    test('nothing is told once disposed', () async {
      final c = make();
      final pending = c.searchStations('Lyon', VehicleType.train);
      c.dispose();
      expect(await pending, isEmpty);
    }, timeout: timeout);
  });

  group('WhenStepController', () {
    late TripFormModel model;

    setUp(() {
      model = TripFormModel();
      _parisToLyon(model);
    });

    WhenStepController make() => WhenStepController(
      model: model,
      now: () => DateTime(2026, 3, 10, 8, 5),
    );

    test('starts the departure at now, in the station timezone', () {
      final c = make();
      expect(c.departureDate, DateTime(2026, 3, 10));
      expect(c.departureTime, (hour: 8, minute: 5));
      expect(c.timezone(true), 'Europe/Paris');
      // 08:05 in Paris in March (UTC+1) is 07:05 UTC.
      expect(model.departureDate?.toUtc().hour, 7);
    });

    test('a refused Continue points at the arrival time', () {
      final c = make();
      expect(c.missing(false), isNull); // nothing shown before Continue
      expect(model.validateDate(), isFalse);
      expect(c.missing(true), isNull);
      expect(c.missing(false), WhenMissing.time);
      c.setScheduledTime(false, (hour: 12, minute: 0));
      expect(c.missing(false), isNull);
    });

    test('picking the departure date also dates the arrival', () {
      final c = make();
      c.setScheduledDate(true, DateTime(2026, 4, 1));
      expect(c.arrivalDate, DateTime(2026, 4, 1));
    });

    test('a picked arrival date survives a new departure date', () {
      final c = make();
      // Picked, its time not yet: still the user's choice.
      c.setScheduledDate(false, DateTime(2026, 3, 12));
      c.setScheduledDate(true, DateTime(2026, 3, 11));
      expect(c.arrivalDate, DateTime(2026, 3, 12));
      // And with its time.
      c.setScheduledTime(false, (hour: 9, minute: 0));
      c.setScheduledDate(true, DateTime(2026, 3, 9));
      expect(c.arrivalDate, DateTime(2026, 3, 12));
      expect(model.validateDate(), isTrue);
    });

    test('an arrival day only offered keeps following the departure', () {
      final c = make();
      c.setScheduledDate(true, DateTime(2026, 4, 1));
      c.setScheduledDate(true, DateTime(2026, 4, 2));
      expect(c.arrivalDate, DateTime(2026, 4, 2));
    });

    test('Android: the arrival day starts empty, takes the first departure '
        'day picked, then stays', () {
      final c = WhenStepController(
        model: model,
        now: () => DateTime(2026, 3, 10, 8, 5),
        offersArrivalDay: false,
      );
      expect(c.departureDate, DateTime(2026, 3, 10));
      expect(c.arrivalDate, isNull);
      c.setScheduledDate(true, DateTime(2026, 4, 1));
      expect(c.arrivalDate, DateTime(2026, 4, 1));
      expect(model.hasArrivalDateTime, (arrDate: true, arrTime: false));
      c.setScheduledDate(true, DateTime(2026, 4, 2));
      expect(c.arrivalDate, DateTime(2026, 4, 1));
    });

    test('the delay is counted from the scheduled minute', () {
      final c = make();
      expect(c.delayOrigin(false), isNull);
      expect(c.delayOrigin(true), DateTime(2026, 3, 10, 8, 5));
      c.setDelayMinutes(true, 20);
      expect(c.actualTime(true), DateTime(2026, 3, 10, 8, 25));
    });

    test('a departure shown again after leaving the step still counts', () {
      // First visit: the departure is filled from now, then the user goes
      // back to the route before picking anything.
      make();
      // Second visit: the departure comes from the model.
      final c = make();
      expect(c.departureTime, (hour: 8, minute: 5));
      c.setScheduledTime(false, (hour: 12, minute: 0));
      expect(model.validateDate(), isTrue);
      expect(c.missing(true), isNull);
      expect(c.missing(false), isNull);
    });

    test('the hint and the validation agree on a prefilled departure', () {
      final c = make();
      expect(model.validateDate(), isFalse);
      // Only the arrival time is asked for, and giving it is enough.
      expect(c.missing(true), isNull);
      expect(c.missing(false), WhenMissing.time);
      c.setScheduledTime(false, (hour: 12, minute: 0));
      expect(model.validateDate(), isTrue);
    });

    test('duration and departure after arrival', () {
      final c = make();
      c.setScheduledTime(true, (hour: 10, minute: 0));
      c.setScheduledTime(false, (hour: 12, minute: 0));
      expect(c.departureAfterArrival, isFalse);
      expect(c.durationSummary?.actual, const Duration(hours: 2));

      c.setDelayed(false, true);
      c.setDelayMinutes(false, 15);
      expect(c.durationSummary?.actual, const Duration(hours: 2, minutes: 15));
      expect(c.durationSummary?.scheduled, const Duration(hours: 2));

      c.setScheduledTime(false, (hour: 9, minute: 0));
      expect(c.departureAfterArrival, isTrue);
      expect(c.durationSummary, isNull);
    });

    test('the actual time gives the delay, past midnight too', () {
      final c = make();
      c.setScheduledTime(true, (hour: 23, minute: 50));
      c.setDelayed(true, true);
      expect(c.setActualTime(true, DateTime(2026, 3, 11, 0, 20)), isTrue);
      expect(c.departureDelay, 30);
      expect(c.dayShift(true), 1);
      expect(c.actualTime(true), DateTime(2026, 3, 11, 0, 20));

      c.setDelayed(true, false);
      expect(c.departureDelay, isNull);
      expect(c.dayShift(true), 0);
    });

    test('no actual time without a scheduled one', () {
      final c = make();
      expect(c.setActualTime(false, DateTime(2026, 3, 10, 9)), isFalse);
    });

    test('date mode dates the trip today until a day is picked', () {
      final c = make();
      c.setMode(DateType.date);
      expect(model.dateType, DateType.date);
      expect(model.departureDayDateOnly, DateTime(2026, 3, 10));
      c.setDateOnly(DateTime(2025, 12, 24));
      expect(model.departureDayDateOnly, DateTime(2025, 12, 24));
    });

    test('unknown mode: past or future, optional duration', () {
      final c = make();
      c.setMode(DateType.unknown);
      c.setPast(false);
      expect(model.isPast, isFalse);
      expect(c.duration(DateType.unknown), isNull);
      c.setDuration(DateType.unknown, 1, 30);
      expect(
        c.duration(DateType.unknown),
        const Duration(hours: 1, minutes: 30),
      );
      c.setDuration(DateType.unknown, null, null);
      expect(c.duration(DateType.unknown), isNull);
    });
  });

  group('CheckRouteStepController', () {
    test('switching router resets the metrics and the error', () {
      final errors = <bool>[];
      final c = CheckRouteStepController(
        model: TripFormModel(),
        onRoutingError: errors.add,
      );
      c.routeInfoChanged(distanceM: 1000, durationS: 60);
      c.routingErrorChanged(true);
      c.setNewRouter(true);
      expect(c.isNewRouter, isTrue);
      expect(c.hasRoutingError, isFalse);
      expect(c.distanceM, isNull);
      expect(errors, [true, false]);
    });

    test('router choice only for rail', () {
      expect(
        CheckRouteStepController.hasRouterChoice(VehicleType.train),
        isTrue,
      );
      expect(
        CheckRouteStepController.hasRouterChoice(VehicleType.bus),
        isFalse,
      );
    });

    test('theoretical duration from the entered duration', () {
      final model = TripFormModel()..dateType = DateType.date;
      model.setDuration(DateType.date, 2, 5);
      final c = CheckRouteStepController(model: model);
      expect(c.theoreticalDuration, const Duration(hours: 2, minutes: 5));
    });
  });
}
