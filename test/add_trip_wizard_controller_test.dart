import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/when_step_controller.dart';
import 'package:trainlog_app/utils/date_utils.dart';

class _FakeRouting extends TrainlogWebPageController {
  _FakeRouting(this.result);
  TrainlogSubmitResult result;
  int calls = 0;

  @override
  Future<TrainlogSubmitResult> submitTrip({
    Duration timeout = const Duration(seconds: 20),
  }) async {
    calls++;
    return result;
  }
}

void main() {
  late TripFormModel model;
  late _FakeRouting routing;
  late List<Trips> inserted;
  late List<List<int>> deleted;

  AddTripWizardController make({List<int>? geologs}) => AddTripWizardController(
    model: model,
    routingController: routing,
    insertTrip: (t) async => inserted.add(t),
    deletePreRecords: (ids) async => deleted.add(ids),
    preRecorderIdsToDelete: geologs,
  );

  setUp(() {
    model = TripFormModel();
    routing = _FakeRouting(const TrainlogSubmitResult(ok: false));
    inserted = [];
    deleted = [];
  });

  group('steps', () {
    test('starts on the vehicle type, or on the route from Geologs', () {
      expect(make().step, AddTripStep.vehicleType);
      expect(make(geologs: [1, 2]).step, AddTripStep.route);
      expect(make(geologs: []).step, AddTripStep.vehicleType);
    });

    test('next is refused while the step is not valid', () {
      model.vehicleType = null;
      final c = make();
      expect(c.next(), AddTripNextResult.invalid);
      expect(c.currentStep, 0);

      model.vehicleType = VehicleType.train;
      expect(c.next(), AddTripNextResult.moved);
      expect(c.step, AddTripStep.route);
    });

    test('skip moves on without validating; only optional steps skip', () {
      final c = make();
      expect(c.canSkip, isFalse);
      c.skip();
      c.skip();
      expect(c.step, AddTripStep.operator);
      expect(c.canSkip, isTrue);
    });

    test('back returns false on the first step and resets the router', () {
      final c = make();
      expect(c.back(), isFalse);

      for (var i = 0; i < c.totalSteps - 1; i++) {
        c.skip();
      }
      expect(c.isLastStep, isTrue);
      expect(c.next(), AddTripNextResult.isLastStep);

      c.isRouterLoading = true;
      c.hasRoutingError = true;
      expect(c.saveActionsEnabled, isFalse);
      expect(c.back(), isTrue);
      expect(c.isRouterLoading, isFalse);
      expect(c.hasRoutingError, isFalse);
    });

    test('notifies on every move', () {
      final c = make();
      var n = 0;
      c.addListener(() => n++);
      c.skip();
      c.back();
      expect(n, 2);
    });
  });

  group('submit', () {
    test('a failure gives the HTTP status', () async {
      routing.result = const TrainlogSubmitResult(
        ok: false,
        error: 'Error { status: 502, body: x }',
      );
      final c = make(geologs: [3]);
      final r = await c.submit();
      expect(r, isA<AddTripFailed>());
      expect((r as AddTripFailed).errorCode, '502');
      expect(c.isSubmitting, isFalse);
      expect(inserted, isEmpty);
      expect(deleted, isEmpty);
    });

    test('an unreadable failure is "unknown"', () async {
      final r = await make().submit();
      expect((r as AddTripFailed).errorCode, 'unknown');
    });

    test('saved without feedback still deletes the Geologs', () async {
      routing.result = const TrainlogSubmitResult(
        ok: true,
        payload: <String, dynamic>{},
      );
      final r = await make(geologs: [4, 5]).submit();
      expect(r, isA<AddTripSavedWithoutFeedback>());
      expect(inserted, isEmpty);
      expect(deleted, [
        [4, 5],
      ]);
    });

    test('saved: inserts the trip, past unknown date as -1', () async {
      model.dateType = DateType.unknown;
      model.isPast = true;
      routing.result = TrainlogSubmitResult(
        ok: true,
        payload: {
          'newTrip': <String, dynamic>{
            'trip_id': 42,
            'origin_station': 'Paris',
            'destination_station': 'Lyon',
            'type': 'train',
            'path': [
              [48.84, 2.37],
              [45.76, 4.86],
            ],
          },
        },
      );
      final c = make(geologs: [7]);
      expect(await c.submit(), isA<AddTripSaved>());
      expect(inserted.single.uid, '42');
      expect(inserted.single.originStation, 'Paris');
      expect(deleted, [
        [7],
      ]);
    });

    Map<String, dynamic> newTrip() => {
      'trip_id': 42,
      'origin_station': 'Paris',
      'destination_station': 'Lyon',
      'type': 'train',
      'path': [
        [48.84, 2.37],
        [45.76, 4.86],
      ],
    };

    test('saved even when the local trips cannot take it', () async {
      model.dateType = DateType.unknown;
      routing.result = TrainlogSubmitResult(
        ok: true,
        payload: {'newTrip': newTrip()},
      );
      final c = AddTripWizardController(
        model: model,
        routingController: routing,
        insertTrip: (_) async => throw StateError('database is locked'),
        deletePreRecords: (ids) async => deleted.add(ids),
        preRecorderIdsToDelete: [7],
      );
      expect(await c.submit(), isA<AddTripSavedWithoutFeedback>());
      expect(c.isSubmitting, isFalse);
      expect(deleted, [
        [7],
      ]);
    });

    test('saved even when the answer cannot be read', () async {
      for (final payload in <dynamic>[
        null,
        'ok',
        {'newTrip': 'not a trip'},
        {
          'newTrip': {...newTrip(), 'path': 'not a path'},
        },
      ]) {
        deleted.clear();
        routing.result = TrainlogSubmitResult(ok: true, payload: payload);
        final r = await make(geologs: [7]).submit();
        expect(r, isA<AddTripSavedWithoutFeedback>(), reason: '$payload');
        expect(inserted, isEmpty, reason: '$payload');
        expect(deleted, [
          [7],
        ], reason: '$payload');
      }
    });

    test('saved even when the Geologs cannot be deleted', () async {
      model.dateType = DateType.unknown;
      routing.result = TrainlogSubmitResult(
        ok: true,
        payload: {'newTrip': newTrip()},
      );
      final c = AddTripWizardController(
        model: model,
        routingController: routing,
        insertTrip: (t) async => inserted.add(t),
        deletePreRecords: (_) async => throw StateError('no database'),
        preRecorderIdsToDelete: [7],
      );
      expect(await c.submit(), isA<AddTripSaved>());
      expect(inserted.single.uid, '42');
    });

    test('a second submit while one runs does nothing', () async {
      final c = make();
      final first = c.submit();
      expect(c.isSubmitting, isTrue);
      expect(await c.submit(), isA<AddTripBusy>());
      await first;
      expect(routing.calls, 1);
    });
  });

  group('skip or continue', () {
    test('an optional step reads Skip until the user changes it', () {
      final c = make();
      expect(c.showsSkip, isFalse); // vehicle type cannot be skipped
      c.skip(); // route
      c.skip(); // operator
      expect(c.step, AddTripStep.operator);
      expect(c.showsSkip, isTrue);
      model.setOperators(['SNCF']);
      expect(c.showsSkip, isFalse);
      model.setOperators([]);
      expect(c.showsSkip, isTrue);

      c.skip(); // when
      expect(c.showsSkip, isFalse);
      c.skip(); // details
      expect(c.showsSkip, isTrue);
      model.line = 'TGV';
      c.stepEdited();
      expect(c.showsSkip, isFalse);
      model.line = '';
      c.stepEdited();
      expect(c.showsSkip, isTrue);
    });

    test('a step already filled reads Continue', () {
      final c = make();
      for (var i = 0; i < 4; i++) {
        c.skip();
      }
      model.line = 'TGV';
      c.skip(); // ticket
      c.back(); // details, filled
      expect(c.showsSkip, isFalse);
    });
  });

  group('vehicle type', () {
    test('a picked vehicle moves on; no Continue on that step', () {
      final c = make();
      expect(c.showsContinue, isFalse);
      c.pickVehicleType(VehicleType.bus);
      expect(model.vehicleType, VehicleType.bus);
      expect(c.step, AddTripStep.route);
      expect(c.showsContinue, isTrue);
      // Picking again from a later step does not skip ahead.
      c.pickVehicleType(VehicleType.tram);
      expect(c.step, AddTripStep.route);
    });

    void setStations() {
      model.setDeparture(name: 'Paris', lat: 48.8, long: 2.3, geoMode: false);
      model.setArrival(name: 'Lyon', lat: 45.7, long: 4.8, geoMode: false);
    }

    test('a similar type keeps the stations', () {
      model.vehicleType = VehicleType.train;
      setStations();
      make().selectVehicleType(VehicleType.metro);
      expect(model.vehicleType, VehicleType.metro);
      expect(model.departureStationName, 'Paris');
    });

    test('another kind of station clears them', () {
      model.vehicleType = VehicleType.train;
      setStations();
      make().selectVehicleType(VehicleType.bus);
      expect(model.vehicleType, VehicleType.bus);
      expect(model.departureStationName, isNull);
      expect(model.arrivalLat, isNull);
    });
  });

  group('ticket defaults', () {
    test('currency and visibility from the settings', () async {
      await make().prepareTicketDefaults(
        defaultCurrency: 'CHF',
        fetchAccountSettings: () async => {'share_level': '1'},
        visibilitySettingKey: 'share_level',
      );
      expect(model.currencyCode, 'CHF');
      expect(model.tripVisibility, TripVisibility.friends);
      expect(model.hasBeenChanged, isFalse);
    });

    test('a visibility the trip has is kept; unknown is private', () async {
      model.setVisibility(TripVisibility.public);
      var asked = 0;
      await make().prepareTicketDefaults(
        defaultCurrency: 'EUR',
        fetchAccountSettings: () async {
          asked++;
          return {};
        },
        visibilitySettingKey: 'share_level',
      );
      expect(model.tripVisibility, TripVisibility.public);
      expect(asked, 0);

      final other = TripFormModel();
      await AddTripWizardController(
        model: other,
        routingController: routing,
        insertTrip: (_) async {},
      ).prepareTicketDefaults(
        defaultCurrency: 'EUR',
        fetchAccountSettings: () async => {},
        visibilitySettingKey: 'share_level',
      );
      expect(other.tripVisibility, TripVisibility.private);
    });
  });

  test('the next leg starts from the arrival', () {
    model.vehicleType = VehicleType.bus;
    model.arrivalStationName = 'Lyon';
    model.arrivalLat = 45.76;
    model.arrivalLong = 4.86;
    model.dateType = DateType.unknown;
    model.isPast = false;

    final next = make().continuationModel();
    expect(next.vehicleType, VehicleType.bus);
    expect(next.departureStationName, 'Lyon');
    expect(next.departureLat, 45.76);
    expect(next.arrivalStationName, isNull);
    expect(next.dateType, DateType.unknown);
    expect(next.isPast, isFalse);
  });

  test('the next leg can continue from the departure it was given', () {
    tzdata.initializeTimeZones();
    model.vehicleType = VehicleType.train;
    model.arrivalStationName = 'Lyon';
    model.arrivalLat = 45.76;
    model.arrivalLong = 4.86;
    model.dateType = DateType.precise;
    model.setArrivalDateTimeAt(DateTime(2026, 3, 10), (
      hour: 10,
      minute: 0,
    ), 'Europe/Paris');

    final next = make().continuationModel();
    expect(next.departureDate, model.arrivalDate);
    expect(next.hasBeenChanged, isFalse);
    next.arrivalLat = 43.3;
    next.arrivalLong = 5.38;

    // The When step shows the departure; only the arrival is picked.
    final when = WhenStepController(model: next);
    expect(when.departureTime, (hour: 10, minute: 0));
    when.setScheduledTime(false, (hour: 12, minute: 0));
    expect(next.validateDate(), isTrue);
    expect(when.missing(true), isNull);
  });
}
