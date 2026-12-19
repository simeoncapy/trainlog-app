import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';
import 'package:trainlog_app/core/data/models/edited_route.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';

/// The two views of the path editor: the routing map, and what the website
/// shows in the map's side menu.
enum EditPathTab { map, details }

/// What [EditTripPathController.save] did. The view turns a refusal into a
/// message, and closes the page once the route is kept.
enum EditPathSaveResult {
  /// The route is in the form.
  saved,

  /// A save is already running: nothing was done.
  busy,

  /// The server's routing page cannot hand the route back to the app.
  unsupported,

  /// The route is still being computed.
  notReady,

  /// The page gave no usable route.
  routingError,
}

/// State and actions of the path editor of the edit / duplicate form,
/// shared by its Material and iOS views: the tab shown, the state of the
/// routing page (loading, error, drawing mode, router), the route read from
/// it, and whether it differs from the one the page opened with.
///
/// Nothing is sent from here. [save] reads the route back from the page
/// (`getRouteForApp()`, never `saveTrip()`, which would create a new trip)
/// and keeps it in [form]; the route is saved with the rest of the edit.
class EditTripPathController extends ChangeNotifier {
  EditTripPathController({required this.form, TrainlogWebPageController? web})
    : web = web ?? TrainlogWebPageController(),
      vehicleType = form.vehicleType ?? VehicleType.train,
      tripData = form.toJson();

  final TripFormModel form;

  /// Drives the routing web view; disposed with this controller.
  final TrainlogWebPageController web;

  final VehicleType vehicleType;

  /// The routing page's input, built once: the page is only loaded once.
  final String tripData;

  /// The types the routing page lets the user pick the router for (its
  /// NEW_ROUTER_TYPES).
  static const _routerChoiceTypes = {
    VehicleType.train,
    VehicleType.tram,
    VehicleType.metro,
    VehicleType.funicular,
    VehicleType.rail,
  };

  bool _disposed = false;

  EditPathTab _tab = EditPathTab.map;
  bool _loading = true;
  bool _routingError = false;
  bool _unsupported = false;
  bool _freehand = false;
  bool? _isNewRouter;
  bool _saving = false;

  /// The latest route read from the page, and the one it opened with, as
  /// comparable text: the route is modified when they differ.
  Map<String, dynamic>? _route;
  String? _initialSignature;
  String? _signature;

  EditPathTab get tab => _tab;
  bool get loading => _loading;
  bool get routingError => _routingError;

  /// The server's routing page cannot hand the route back to the app.
  bool get unsupported => _unsupported;

  bool get freehand => _freehand;

  /// The router in use; null until the page has said, and for the vehicle
  /// types without a choice.
  bool? get isNewRouter => _isNewRouter;

  bool get saving => _saving;

  /// Save only shows once the route differs from the one the page opened
  /// with, and leaving with such a change asks first.
  bool get modified =>
      _freehand || (_signature != null && _signature != _initialSignature);

  bool get supportsFreehand =>
      !vehicleType.isAir() && vehicleType != VehicleType.poi;

  bool get supportsRouterChoice => _routerChoiceTypes.contains(vehicleType);

  /// Length of the route read from the page, in metres.
  double? get distanceM => (_route?['trip_length'] as num?)?.toDouble();

  /// Estimated duration of the route read from the page, in seconds.
  double? get durationS =>
      (_route?['estimated_trip_duration'] as num?)?.toDouble();

  /// The named intermediate points: of the drawn route once it was read, of
  /// the trip as saved before that.
  List<String> get viaNames {
    final waypoints = _route?['waypoints'];
    final points = waypoints is List
        ? waypoints.whereType<Map>()
        : form.routeWaypoints;
    return points
        .map((w) => w['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  /// Reads the route drawn on the page, keeping the first one read as the
  /// route the page opened with.
  Future<void> refreshRoute() async {
    final route = await web.readRoute();
    if (_disposed || route == null) return;

    if (route['error'] == 'unsupported') {
      _unsupported = true;
      notifyListeners();
      return;
    }
    if (route['ok'] != true) return;

    final signature = jsonEncode([route['path'], route['waypoints']]);
    _isNewRouter ??= supportsRouterChoice ? await web.readNewRouter() : null;
    if (_disposed) return;

    _route = route;
    _signature = signature;
    _initialSignature ??= signature;
    notifyListeners();
  }

  Future<void> setFreehand(bool value) async {
    if (value == _freehand) return;
    final done = await web.setFreehand(value);
    if (_disposed || !done) return;
    _freehand = value;
    notifyListeners();
    await refreshRoute();
  }

  Future<void> setNewRouter(bool value) async {
    final done = await web.setNewRouter(value);
    if (_disposed || !done) return;
    _isNewRouter = value;
    _routingError = false;
    notifyListeners();
  }

  void selectTab(EditPathTab tab) {
    _tab = tab;
    notifyListeners();
    // A freehand path changes without telling the app: catch up on it.
    if (tab == EditPathTab.details) refreshRoute();
  }

  /// The routing page started or finished loading.
  void loadingChanged(bool value) {
    if (_disposed) return;
    _loading = value;
    notifyListeners();
  }

  /// The routing page reported, or cleared, a routing error.
  void routingErrorChanged(bool value) {
    if (_disposed) return;
    _routingError = value;
    notifyListeners();
  }

  /// Keeps the drawn route in [form].
  Future<EditPathSaveResult> save() async {
    if (_saving) return EditPathSaveResult.busy;
    _saving = true;
    notifyListeners();
    final route = await web.readRoute();
    if (_disposed) return EditPathSaveResult.busy;

    if (route == null || route['ok'] != true) {
      _saving = false;
      notifyListeners();
      return switch (route?['error']) {
        'unsupported' => EditPathSaveResult.unsupported,
        'loading' => EditPathSaveResult.notReady,
        _ => EditPathSaveResult.routingError,
      };
    }

    form.setEditedRoute(EditedRoute.fromJson(route));
    return EditPathSaveResult.saved;
  }

  @override
  void dispose() {
    _disposed = true;
    web.dispose();
    super.dispose();
  }
}
