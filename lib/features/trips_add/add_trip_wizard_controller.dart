import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';
import 'package:trainlog_app/core/data/models/polyline_entry.dart';
import 'package:trainlog_app/core/data/models/ticket.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/utils/date_utils.dart';

/// The pages of the "Add Trip" wizard, in order. Each view builds one page
/// per step; the step count and the progress indicator follow this list.
enum AddTripStep {
  vehicleType,
  route,
  operator,
  when,
  details,
  ticket,
  checkRoute;

  /// Validates the data the step owns before the wizard moves on. Steps
  /// without a check always pass.
  bool validate(TripFormModel model) => switch (this) {
    AddTripStep.vehicleType => model.vehicleType != null,
    AddTripStep.route => model.validateBasics(),
    AddTripStep.when => model.validateDate(),
    AddTripStep.ticket => model.validateDetails(),
    _ => true,
  };

  /// Optional steps show a "Skip" action next to Continue.
  bool get canSkip =>
      this == AddTripStep.operator || this == AddTripStep.details;
}

/// What [AddTripWizardController.next] did.
enum AddTripNextResult {
  /// The current step is not valid: the view says which fields to fill.
  invalid,

  /// The wizard moved to the next step.
  moved,

  /// The current step is the last one: the view submits the trip.
  isLastStep,
}

/// Result of [AddTripWizardController.submit]. The view turns it into a
/// message and closes the wizard (or starts the next leg) on success.
sealed class AddTripSubmitResult {
  const AddTripSubmitResult();
}

/// The trip was saved and added to the local trips.
class AddTripSaved extends AddTripSubmitResult {
  const AddTripSaved();
}

/// The trip was saved, but the server's answer did not describe it: the
/// user should refresh to see it.
class AddTripSavedWithoutFeedback extends AddTripSubmitResult {
  const AddTripSavedWithoutFeedback();
}

/// The trip was not saved; [errorCode] is the HTTP status, or "unknown".
class AddTripFailed extends AddTripSubmitResult {
  const AddTripFailed(this.errorCode);
  final String errorCode;
}

/// A submission is already running: nothing was done.
class AddTripBusy extends AddTripSubmitResult {
  const AddTripBusy();
}

/// State and actions of the "Add Trip" wizard, shared by its Material and
/// iOS views: the current step, the router state of the last step, and the
/// submission of the trip. The trip data itself lives in [model].
class AddTripWizardController extends ChangeNotifier {
  AddTripWizardController({
    required this.model,
    required this.routingController,
    required Future<void> Function(Trips trip) insertTrip,
    Future<void> Function(List<int> ids)? deletePreRecords,
    this.preRecorderIdsToDelete,
  }) : _insertTrip = insertTrip,
       _deletePreRecords = deletePreRecords {
    // Continuing from Geologs: the vehicle type is already known.
    _currentStep = isFromSmartPreRecorder ? 1 : 0;
    _enterStep();
    model.addListener(_onModelChanged);
  }

  final TripFormModel model;

  /// Drives the routing web view of the last step and submits the trip.
  final TrainlogWebPageController routingController;

  final Future<void> Function(Trips trip) _insertTrip;
  final Future<void> Function(List<int> ids)? _deletePreRecords;

  /// Geologs to delete once the trip is saved (Smart Prerecorder).
  final List<int>? preRecorderIdsToDelete;

  static const List<AddTripStep> steps = AddTripStep.values;

  int _currentStep = 0;
  bool _isRouterLoading = false;
  bool _hasRoutingError = false;
  bool _isSubmitting = false;
  bool _disposed = false;

  bool get isFromSmartPreRecorder =>
      preRecorderIdsToDelete != null && preRecorderIdsToDelete!.isNotEmpty;

  int get currentStep => _currentStep;
  int get totalSteps => steps.length;
  AddTripStep get step => steps[_currentStep];
  bool get isFirstStep => _currentStep == 0;
  bool get isLastStep => _currentStep == totalSteps - 1;
  bool get canSkip => step.canSkip;

  /// What the current step held when it was shown, to tell whether the
  /// user changed it.
  String? _stepSnapshot;
  bool _stepUnchanged = true;

  /// The fields an optional step edits, as one comparable value.
  String? _stepSignature() => switch (step) {
    AddTripStep.operator => model.selectedOperators.join('\u0000'),
    AddTripStep.details => [
      model.line,
      model.material,
      model.registration,
      model.seat,
      model.notes,
      model.tagIds?.join(','),
    ].map((v) => v ?? '').join('\u0000'),
    _ => null,
  };

  void _enterStep() {
    _stepSnapshot = _stepSignature();
    _stepUnchanged = true;
  }

  void _onModelChanged() => stepEdited();

  /// A field of the current step changed (text fields do not notify the
  /// model's listeners, so their views call this).
  void stepEdited() {
    if (!canSkip) return;
    final unchanged = _stepSignature() == _stepSnapshot;
    if (unchanged == _stepUnchanged) return;
    _stepUnchanged = unchanged;
    _notify();
  }

  /// On an optional step shown empty and left as it was, the bar's button
  /// reads "Skip" (and skips); once the user changes something, or when the
  /// step was already filled (going back, a duplicated trip), "Continue".
  bool get showsSkip =>
      canSkip &&
      _stepUnchanged &&
      (_stepSnapshot ?? '').replaceAll('\u0000', '').trim().isEmpty;

  /// Picking a vehicle moves on to the next step, so the first step has no
  /// Continue button. Set to false to bring the button back (both designs).
  static const bool advanceOnVehicleSelection = true;

  /// Whether the bottom bar shows Continue on this step.
  bool get showsContinue =>
      !(advanceOnVehicleSelection && step == AddTripStep.vehicleType);

  /// A vehicle tile tapped: selects it and, on the vehicle step, moves on
  /// (also when the tile was already selected, e.g. after going back).
  void pickVehicleType(VehicleType type) {
    selectVehicleType(type);
    if (advanceOnVehicleSelection && step == AddTripStep.vehicleType) next();
  }

  bool get isRouterLoading => _isRouterLoading;
  bool get hasRoutingError => _hasRoutingError;
  bool get isSubmitting => _isSubmitting;

  /// The last step's save buttons are off while the route is computed or
  /// when the router failed.
  bool get saveActionsEnabled => !_isRouterLoading && !_hasRoutingError;

  /// Leaving the wizard asks first once the trip data was changed.
  bool get needsExitConfirmation => model.hasBeenChanged;

  set isRouterLoading(bool value) {
    if (_isRouterLoading == value) return;
    _isRouterLoading = value;
    _notify();
  }

  set hasRoutingError(bool value) {
    if (_hasRoutingError == value) return;
    _hasRoutingError = value;
    _notify();
  }

  /// Validates the current step and moves to the next one.
  AddTripNextResult next() {
    if (!step.validate(model)) return AddTripNextResult.invalid;
    if (isLastStep) return AddTripNextResult.isLastStep;
    _currentStep++;
    _enterStep();
    _notify();
    return AddTripNextResult.moved;
  }

  /// Moves to the next step without validating the current one.
  void skip() {
    if (isLastStep) return;
    _currentStep++;
    _enterStep();
    _notify();
  }

  /// Moves to the previous step. Returns false on the first step, where the
  /// view leaves the wizard instead.
  bool back() {
    if (isFirstStep) return false;
    _currentStep--;
    _enterStep();
    // The router of the last step starts again when it is shown again.
    _hasRoutingError = false;
    _isRouterLoading = false;
    _notify();
    return true;
  }

  /// Submits the trip through the routing web view, adds it to the local
  /// trips and deletes the Geologs it came from.
  Future<AddTripSubmitResult> submit() async {
    if (_isSubmitting) return const AddTripBusy();
    _isSubmitting = true;
    _notify();
    try {
      final res = await routingController.submitTrip(
        timeout: const Duration(seconds: 25),
      );
      if (!res.ok) {
        final m = RegExp(
          r'\bstatus\s*:\s*(\d{3})\s*,',
        ).firstMatch(res.error ?? '');
        return AddTripFailed(m?.group(1) ?? 'unknown');
      }

      // From here the server holds the trip: whatever fails below, the
      // submission is a save (failing would invite a second tap, and a
      // duplicate trip). At worst the user refreshes to see it.
      var addedLocally = false;
      try {
        addedLocally = await _addLocally(res.payload);
      } catch (e) {
        debugPrint('AddTripWizardController: saved, not added locally: $e');
      }
      try {
        await _deleteGeologs();
      } catch (e) {
        debugPrint('AddTripWizardController: Geologs not deleted: $e');
      }
      return addedLocally
          ? const AddTripSaved()
          : const AddTripSavedWithoutFeedback();
    } finally {
      _isSubmitting = false;
      _notify();
    }
  }

  /// Adds the trip the server answered with to the local trips. False when
  /// the answer does not describe it.
  Future<bool> _addLocally(dynamic payload) async {
    final newTrip = payload is Map ? payload['newTrip'] : null;
    if (newTrip is! Map) return false;
    final json = Map<String, dynamic>.from(newTrip);

    // TODO: if trip is future change Trip display page to show future trips
    json['uid'] = json['trip_id']; // Trips model expects "uid"
    if (model.dateType == DateType.unknown) {
      // Unknown date: -1 for past trips and 1 for future trips, which
      // Trips.fromJson understands.
      json['start_datetime'] = model.isPast ? '-1' : '1';
      json['end_datetime'] = model.isPast ? '-1' : '1';
    }
    final path = PolylineTools.toLatLngList(json['path']);
    json['path'] = PolylineTools.encodePath(path);

    await _insertTrip(Trips.fromJson(json));
    return true;
  }

  Future<void> _deleteGeologs() async {
    if (!isFromSmartPreRecorder) return;
    await _deletePreRecords?.call(preRecorderIdsToDelete!);
  }

  /// Groups of vehicle types sharing the same station kind: switching within
  /// a group keeps the stations already chosen.
  static const similarVehicleTypes = [
    {
      VehicleType.train,
      VehicleType.metro,
      VehicleType.funicular,
      VehicleType.rail,
    },
  ];

  /// Picks the vehicle type; the stations are cleared when the new type
  /// uses another kind of station (a bus stop is not a train station).
  void selectVehicleType(VehicleType type) {
    if (type == model.vehicleType) return;

    final keepStations = similarVehicleTypes.any(
      (group) => group.contains(type) && group.contains(model.vehicleType),
    );

    model.setVehicleType(type);
    if (keepStations) return;

    model.setDeparture(
      name: null,
      lat: null,
      long: null,
      address: null,
      geoMode: false,
    );
    model.setArrival(
      name: null,
      lat: null,
      long: null,
      address: null,
      geoMode: false,
    );
  }

  /// Account setting value of each default trip visibility.
  static const _visibilityByAccountSetting = {
    0: TripVisibility.private,
    1: TripVisibility.friends,
    2: TripVisibility.public,
  };

  /// Defaults of the ticket step: the currency from the app settings, and
  /// the visibility from the account settings unless the trip has one.
  /// Defaulting is not the user editing the form.
  Future<void> prepareTicketDefaults({
    required String defaultCurrency,
    required Future<Map<String, String>> Function() fetchAccountSettings,
    required String visibilitySettingKey,
  }) async {
    model.initCurrencyCode(model.currencyCode ?? defaultCurrency);
    if (model.tripVisibility != null) return;
    final settings = await fetchAccountSettings();
    if (model.tripVisibility != null) return;
    final value = int.tryParse(settings[visibilitySettingKey] ?? '');
    model.setVisibility(
      _visibilityByAccountSetting[value] ?? TripVisibility.private,
      init: true,
    );
  }

  /// The form of the next leg of the journey: the arrival becomes the
  /// departure, with the same vehicle type and date.
  ///
  /// It keeps the tags, and the passes that still cover its day ([tickets]
  /// being the user's): a single ticket or a use of a card is spent.
  TripFormModel continuationModel({TicketList? tickets}) {
    final next = TripFormModel();

    next.vehicleType = model.vehicleType;

    next.departureAddress = model.arrivalAddress;
    next.departureGeoMode = model.arrivalGeoMode;
    next.departureLat = model.arrivalLat;
    next.departureLong = model.arrivalLong;
    next.departureStationName = model.arrivalStationName;

    next.dateType = model.dateType;
    switch (next.dateType) {
      case DateType.precise:
        next.departureDate = model.arrivalDate;
        next.departureDateLocal = model.arrivalDateLocal;
        // A departure the form holds in full is set: the When step shows
        // it, and Continue must not ask for it again.
        final known = next.departureDate != null;
        next.hasDepartureDateTime = (depDate: known, depTime: known);
      case DateType.date:
        next.departureDayDateOnly = model.departureDayDateOnly;
      case DateType.unknown:
        next.isPast = model.isPast;
    }

    final day = next.departureDay;
    next.initTicketsAndTags(
      ticketIds: [
        for (final id in model.ticketIds ?? const <int>[])
          if (tickets?.byId(id) case final ticket?
              when ticket.kind == TicketKind.pass &&
                  day != null &&
                  ticket.covers(day))
            id,
      ],
      tagIds: model.tagIds,
    );

    next.initState(); // Toggle hasBeenModified
    return next;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    model.removeListener(_onModelChanged);
    super.dispose();
  }
}
