import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/services/api/trips_api.dart';
import 'package:trainlog_app/core/services/trip_edit_copy_service.dart';

/// Outcome of [EditCopyController.save].
sealed class EditCopySaveResult {
  const EditCopySaveResult();
}

/// A save is already running: nothing was done.
class EditCopyBusy extends EditCopySaveResult {
  const EditCopyBusy();
}

/// The schedule is incomplete or inconsistent: nothing was sent.
class EditCopyInvalidDate extends EditCopySaveResult {
  const EditCopyInvalidDate();
}

/// An edit with nothing changed: there is nothing to send, the page closes.
class EditCopyUnchanged extends EditCopySaveResult {
  const EditCopyUnchanged();
}

/// The edit was saved, or the copy created.
class EditCopySaved extends EditCopySaveResult {
  const EditCopySaved();
}

/// The server refused the save; [reason] is its message.
class EditCopyFailed extends EditCopySaveResult {
  const EditCopyFailed(this.reason);

  final String reason;
}

/// State and actions of the edit / duplicate page, shared by its Material
/// and iOS views.
///
/// The trip is loaded through [TripEditCopyService], which reconciles the
/// locally cached copy with the server's; [warning] says what that
/// reconciliation has to report. The loaded trip seeds a [TripFormModel]
/// shared with the add-trip wizard. Saving hands the form back to the
/// service: an edit, or a new trip for a duplicate.
class EditCopyController extends ChangeNotifier {
  EditCopyController({
    required this.tripId,
    required this.mode,
    required TripEditCopyService service,
    required String? username,
    List<int>? Function(int tripId)? ticketIdsOf,
    List<int>? Function(int tripId)? tagIdsOf,
  }) : _service = service,
       _username = username,
       _ticketIdsOf = ticketIdsOf,
       _tagIdsOf = tagIdsOf;

  /// Id of the trip to edit, or of the trip to copy from.
  final int tripId;

  /// Whether the page edits [tripId] in place or seeds a new trip from it.
  final EditCopy mode;

  final TripEditCopyService _service;
  final String? _username;

  /// The tickets and tags of a trip; null when the app does not have them.
  final List<int>? Function(int tripId)? _ticketIdsOf;
  final List<int>? Function(int tripId)? _tagIdsOf;

  bool _loading = true;
  bool _saving = false;
  bool _saved = false;
  bool _warningDismissed = false;
  bool _disposed = false;
  TripEditCopyResult? _result;
  TripFormModel? _form;

  bool get isCopy => mode == EditCopy.copy;

  /// True until the trip has loaded.
  bool get loading => _loading;

  /// True while the form is being written to the server.
  bool get saving => _saving;

  /// The form seeded from the loaded trip; null until it has loaded, or when
  /// there is no trip to show at all.
  TripFormModel? get form => _form;

  /// The trip as it was loaded, before any change made on the page.
  Trips? get trip => _result?.trip;

  /// What the load has to report, or null when the trip came back exactly
  /// as cached (or the warning was dismissed).
  TripEditCopySource? get warning {
    final source = _result?.source;
    if (source == null ||
        source == TripEditCopySource.upToDate ||
        _warningDismissed) {
      return null;
    }
    return source;
  }

  void dismissWarning() {
    if (_warningDismissed) return;
    _warningDismissed = true;
    _notify();
  }

  /// Whether closing the page loses changes, and so asks first. Not once the
  /// trip was saved: the page then closes on its own.
  bool get needsExitConfirmation => !_saved && (_form?.hasBeenChanged ?? false);

  /// Vehicle type the trip is stored with, which stays the "current" one
  /// until the edit is saved, whatever the form picked since.
  VehicleType? get storedType => _result?.trip?.type;

  /// The vehicle types a trip can be given (the grid of the add wizard).
  static final List<VehicleType> vehicleTypes = VehicleType.values
      .where((v) => v != VehicleType.unknown && v != VehicleType.poi)
      .toList();

  /// Whether [type] can be picked for this trip: an edit and a copy can
  /// only move within the types [VehicleType.canTransform] allows.
  bool canPickVehicleType(VehicleType type) {
    final stored = storedType;
    return stored == null || VehicleType.canTransform(stored, type);
  }

  /// Whether the trip can be given another vehicle type at all.
  bool get canChangeVehicleType {
    final stored = storedType;
    if (stored == null) return true;
    return vehicleTypes.any(
      (type) => type != stored && VehicleType.canTransform(stored, type),
    );
  }

  /// Keeps [type] in the form. The change itself is only sent when the
  /// whole edit is saved.
  void pickVehicleType(VehicleType type) {
    final form = _form;
    if (form == null || type == form.vehicleType) return;
    if (!canPickVehicleType(type)) return;
    form.setVehicleType(type);
  }

  Future<void> load() async {
    final result = await _service.load(
      username: _username,
      tripId: tripId,
      mode: mode,
    );
    if (_disposed) return;
    _result = result;
    _form = result.trip == null ? null : _seedForm(result.trip!);
    _loading = false;
    _notify();
  }

  /// The form for the loaded trip. A duplicate starts on today, as the
  /// website's copy form does: a trip copied is usually taken again.
  TripFormModel _seedForm(Trips trip) {
    final form = TripFormModel.fromTrip(trip);
    form.initTicketsAndTags(
      ticketIds: _ticketIdsOf?.call(tripId),
      tagIds: _tagIdsOf?.call(tripId),
      asEdited: isCopy,
    );
    if (isCopy) form.moveScheduleToToday();
    // Seeding is not the user changing the form.
    form.initState();
    return form;
  }

  /// Writes the form back to the server: the edited trip, or a new trip for
  /// a duplicate.
  Future<EditCopySaveResult> save() async {
    final form = _form;
    if (form == null || _saving) return const EditCopyBusy();

    // The schedule is the only thing this form can leave invalid: the
    // stations keep the position they were loaded with.
    if (!form.validateDate()) return const EditCopyInvalidDate();

    // Nothing was touched: closing the page is the whole answer. Not for a
    // duplicate, which is a new trip whatever was changed.
    if (!isCopy && !form.hasBeenChanged) {
      _saved = true;
      return const EditCopyUnchanged();
    }

    _saving = true;
    _notify();
    try {
      final fields = form.toTripColumns(stored: _result?.trip);
      final path = form.editedRoute?.path;
      if (isCopy) {
        await _service.duplicate(
          username: _username,
          tripId: tripId,
          fields: fields,
          oldType: storedType,
          newType: form.vehicleType,
          path: path,
        );
      } else {
        await _service.save(
          username: _username,
          tripId: tripId,
          fields: fields,
          oldType: storedType,
          newType: form.vehicleType,
          path: path,
        );
      }
      _saved = true;
      return const EditCopySaved();
    } catch (e) {
      _saving = false;
      _notify();
      return EditCopyFailed(e is TripPatchException ? e.message : '$e');
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _form?.dispose();
    super.dispose();
  }
}
