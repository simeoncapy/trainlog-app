import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_path_controller.dart';

import 'fake_routing_page.dart';

void main() {
  late TripFormModel form;
  late FakeRoutingPage page;

  setUp(() {
    form = TripFormModel()
      ..vehicleType = VehicleType.train
      ..setDeparture(name: 'Paris', lat: 48.8, long: 2.3, geoMode: false)
      ..setArrival(name: 'Lyon', lat: 45.7, long: 4.8, geoMode: false);
    page = FakeRoutingPage();
  });

  EditTripPathController make() =>
      EditTripPathController(form: form, web: page);

  test('starts on the map, loading, with nothing to save', () {
    final c = make();
    expect(c.tab, EditPathTab.map);
    expect(c.loading, isTrue);
    expect(c.modified, isFalse);
    expect(c.isNewRouter, isNull);
    expect(c.distanceM, isNull);
    expect(c.vehicleType, VehicleType.train);
    expect(c.tripData, form.toJson());
  });

  test('what the vehicle allows', () {
    expect(make().supportsFreehand, isTrue);
    expect(make().supportsRouterChoice, isTrue);
    form.vehicleType = VehicleType.plane;
    expect(make().supportsFreehand, isFalse);
    expect(make().supportsRouterChoice, isFalse);
    form.vehicleType = VehicleType.bus;
    expect(make().supportsFreehand, isTrue);
    expect(make().supportsRouterChoice, isFalse);
  });

  test('the first route read is the one the page opened with', () async {
    final c = make();
    page.route = routeVia('Dijon');
    await c.refreshRoute();
    expect(c.modified, isFalse);
    expect(c.distanceM, 1000);
    expect(c.durationS, 7200);
    expect(c.viaNames, ['Dijon']);
    expect(c.isNewRouter, isTrue);

    // Read again unchanged: still not modified.
    await c.refreshRoute();
    expect(c.modified, isFalse);

    page.route = routeVia('Mâcon');
    await c.refreshRoute();
    expect(c.modified, isTrue);
    expect(c.viaNames, ['Mâcon']);

    // Drawn back as it was.
    page.route = routeVia('Dijon');
    await c.refreshRoute();
    expect(c.modified, isFalse);
  });

  test('a page that cannot hand the route back is unsupported', () async {
    final c = make();
    page.route = {'ok': false, 'error': 'unsupported'};
    await c.refreshRoute();
    expect(c.unsupported, isTrue);
    expect(c.modified, isFalse);
  });

  test('a route not ready yet changes nothing', () async {
    final c = make();
    var notified = 0;
    c.addListener(() => notified++);
    page.route = {'ok': false, 'error': 'loading'};
    await c.refreshRoute();
    page.route = null;
    await c.refreshRoute();
    expect(notified, 0);
  });

  test('the router is not asked for a vehicle without a choice', () async {
    form.vehicleType = VehicleType.bus;
    final c = make();
    page.route = routeVia('Dijon');
    await c.refreshRoute();
    expect(c.isNewRouter, isNull);
  });

  test('freehand counts as a change, and reads the route again', () async {
    final c = make();
    page.route = routeVia('Dijon');
    await c.refreshRoute();

    await c.setFreehand(true);
    expect(page.calls, ['freehand:true']);
    expect(c.freehand, isTrue);
    expect(c.modified, isTrue);

    // Already in that mode: the page is not asked again.
    await c.setFreehand(true);
    expect(page.calls, ['freehand:true']);

    // A page that refuses leaves the mode as it is.
    page.accepts = false;
    await c.setFreehand(false);
    expect(c.freehand, isTrue);
  });

  test('another router clears the routing error', () async {
    final c = make();
    c.routingErrorChanged(true);
    expect(c.routingError, isTrue);
    await c.setNewRouter(false);
    expect(c.isNewRouter, isFalse);
    expect(c.routingError, isFalse);

    page.accepts = false;
    await c.setNewRouter(true);
    expect(c.isNewRouter, isFalse);
  });

  test('the details tab catches up on the route', () async {
    final c = make();
    page.route = routeVia('Dijon');
    c.selectTab(EditPathTab.details);
    expect(c.tab, EditPathTab.details);
    await Future<void>.delayed(Duration.zero);
    expect(c.viaNames, ['Dijon']);
  });

  test('before a route is read, the via points are the saved ones', () {
    form.routeWaypoints = [
      {'name': 'Dijon'},
      {'name': ''},
    ];
    expect(make().viaNames, ['Dijon']);
  });

  test('save keeps the route in the form', () async {
    final c = make();
    page.route = routeVia('Dijon');
    expect(await c.save(), EditPathSaveResult.saved);
    expect(form.editedRoute, isNotNull);
    // The page closes: the save is not offered again.
    expect(c.saving, isTrue);
    expect(await c.save(), EditPathSaveResult.busy);
  });

  test('save says why the route cannot be kept, and can be tried again', () async {
    final c = make();
    page.route = {'ok': false, 'error': 'loading'};
    expect(await c.save(), EditPathSaveResult.notReady);
    page.route = {'ok': false, 'error': 'unsupported'};
    expect(await c.save(), EditPathSaveResult.unsupported);
    page.route = null;
    expect(await c.save(), EditPathSaveResult.routingError);
    expect(c.saving, isFalse);
    expect(form.editedRoute, isNull);
  });

  test('nothing is told once disposed', () async {
    final c = make();
    page.route = routeVia('Dijon');
    final reading = c.refreshRoute();
    c.dispose();
    await reading;
    c.loadingChanged(false);
    c.routingErrorChanged(true);
  });
}
