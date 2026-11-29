import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/utils/date_utils.dart';

/// State of the "Check the route" step, shared by its views: the routing
/// engine (old or new, for the rail vehicles), the router's loading and
/// error flags, the distance and duration it computed, and the duration
/// the user entered (the "theoretical" one).
class CheckRouteStepController extends ChangeNotifier {
  CheckRouteStepController({
    required this.model,
    this.onLoading,
    this.onRoutingError,
  });

  final TripFormModel model;

  /// Told to the wizard, which disables saving meanwhile.
  final ValueChanged<bool>? onLoading;
  final ValueChanged<bool>? onRoutingError;

  bool _disposed = false;

  bool isNewRouter = false;
  bool isLoading = false;
  bool hasRoutingError = false;
  double? distanceM;
  double? durationS;

  /// Only train, metro and tram have a choice of routing engine.
  static bool hasRouterChoice(VehicleType type) =>
      type == VehicleType.train ||
      type == VehicleType.metro ||
      type == VehicleType.tram;

  void setNewRouter(bool value) {
    isNewRouter = value;
    // A new route computation starts.
    hasRoutingError = false;
    distanceM = null;
    durationS = null;
    onRoutingError?.call(false);
    notifyListeners();
  }

  void routeInfoChanged({double? distanceM, double? durationS}) {
    if (_disposed) return;
    this.distanceM = distanceM;
    this.durationS = durationS;
    notifyListeners();
  }

  void loadingChanged(bool value) {
    if (_disposed) return;
    isLoading = value;
    onLoading?.call(value);
    notifyListeners();
  }

  void routingErrorChanged(bool value) {
    if (_disposed) return;
    hasRoutingError = value;
    onRoutingError?.call(value);
    notifyListeners();
  }

  /// Duration from the user's inputs: the precise times (delays included)
  /// or the duration entered for the other date modes.
  Duration? get theoreticalDuration {
    final m = model;
    switch (m.dateType) {
      case DateType.precise:
        if (m.departureDate == null ||
            m.arrivalDate == null ||
            !m.arrivalIsAfterDeparture()) {
          return null;
        }
        var actual =
            m.arrivalDate!.difference(m.departureDate!) +
            Duration(
              minutes:
                  (m.delayArrivalMinute ?? 0) - (m.delayDepartureMinute ?? 0),
            );
        if (actual.isNegative) actual = Duration.zero;
        return actual;
      case DateType.date:
      case DateType.unknown:
        final (hour, minute) = m.durationByType(m.dateType);
        if (hour == null && minute == null) return null;
        return Duration(hours: hour ?? 0, minutes: minute ?? 0);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
