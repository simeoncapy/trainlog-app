import 'package:flutter/foundation.dart';
// A value type only, as `TripFormModel` takes it: no widget.
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:geolocator/geolocator.dart';
import 'package:lat_lng_to_timezone/lat_lng_to_timezone.dart' as tzmap;
import 'package:trainlog_app/core/data/models/geolog_note.dart';
import 'package:trainlog_app/core/data/models/pre_record_model.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/services/geolog_note_merger.dart';
import 'package:trainlog_app/core/services/pre_record_service.dart';
import 'package:trainlog_app/utils/debug_log.dart';
import 'package:trainlog_app/utils/location_utils.dart';

/// Validation problems for the current selection. The UI maps these to
/// localized messages.
enum SelectionError {
  lessThanTwoSelected,
  moreThanTwoSelected,
  departureAfterArrival,
  typeMismatch,
}

class SelectionValidation {
  /// Exactly two records selected and all rules pass.
  final bool isValid;

  /// Nothing selected at all (not an error, but not valid either).
  final bool isEmpty;

  final List<SelectionError> errors;

  const SelectionValidation({
    required this.isValid,
    required this.isEmpty,
    required this.errors,
  });
}

/// How the vehicle type must be resolved before a trip form can be built
/// from the current selection.
enum TypeResolution { known, needsFullPicker, needsRailDisambiguation }

/// Outcome of [PreRecordProvider.recordNewLog]. The UI maps these to user
/// feedback messages.
enum RecordOutcome { success, noStationFound, cancelled, locationDisabled, failed }

typedef StationCandidate = (String? name, String? address, VehicleType type, double distance);
typedef StationChoice = (String? name, String? address, VehicleType type);

/// Asks the user to choose among several station candidates; returns null
/// when they cancel.
typedef StationPicker = Future<StationChoice?> Function(List<StationCandidate> stations);

/// A record removed by [PreRecordProvider.deleteRecord], with where it was:
/// what [PreRecordProvider.restoreRecord] puts back.
class DeletedPreRecord {
  const DeletedPreRecord._({
    required this.record,
    required this.index,
    required this.ascending,
    required this.selectionIndex,
  });

  final PreRecordModel record;

  /// Its place in the list, in the order ([ascending]) of that moment.
  final int index;
  final bool ascending;

  /// 0 = departure, 1 = arrival, -1 = it was not selected.
  final int selectionIndex;
}

/// State and business logic of the Smart Prerecorder: the record list, the
/// departure/arrival selection, sorting, validation and the recording flow.
/// Persistence goes through [PreRecordService]; dialogs stay in the UI and
/// are injected as callbacks.
class PreRecordProvider with ChangeNotifier {
  PreRecordProvider({PreRecordService? service})
      : _service = service ?? const PreRecordService();

  final PreRecordService _service;

  List<PreRecordModel> _records = [];
  final List<int> _selectedIds = [];
  bool _ascending = false; // default: newest first

  List<PreRecordModel> get records => List.unmodifiable(_records);
  List<int> get selectedIds => List.unmodifiable(_selectedIds);
  bool get ascending => _ascending;
  bool get hasSelection => _selectedIds.isNotEmpty;

  PreRecordModel recordById(int id) => _records.firstWhere((r) => r.id == id);

  bool isSelected(int id) => _selectedIds.contains(id);

  /// 0 = departure, 1 = arrival, -1 = not selected.
  int selectionIndexOf(int id) => _selectedIds.indexOf(id);

  Future<void> loadRecords() async {
    _records = await _service.loadAll();
    debugLog('PreRecord: loaded ${_records.length} record(s)');
    final ids = {for (final r in _records) r.id};
    _selectedIds.removeWhere((id) => !ids.contains(id));
    _sortRecords();
    notifyListeners();
  }

  void toggleSortOrder() {
    _ascending = !_ascending;
    _sortRecords();
    notifyListeners();
  }

  /// Selects or unselects record [id]. A record still being recorded
  /// (not [PreRecordModel.loaded]) cannot be selected: it may yet be
  /// discarded, and has no position to build a trip from.
  void toggleSelection(int id) {
    if (!_selectedIds.remove(id)) {
      final index = _records.indexWhere((r) => r.id == id);
      if (index == -1 || !_records[index].loaded) return;
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedIds.clear();
    notifyListeners();
  }

  Future<void> deleteRecords({required bool selectionOnly}) async {
    if (selectionOnly) {
      final selected = _selectedIds.toSet();
      _records.removeWhere((r) => selected.contains(r.id));
    } else {
      _records.clear();
    }
    _selectedIds.clear();
    notifyListeners();
    await _service.saveAll(_records);
  }

  /// Deletes the single record [id] (and drops it from the selection).
  /// Returns what [restoreRecord] needs to undo it, or null when there is
  /// no such record.
  Future<DeletedPreRecord?> deleteRecord(int id) async {
    final index = _records.indexWhere((r) => r.id == id);
    if (index == -1) return null;
    final deleted = DeletedPreRecord._(
      record: _records.removeAt(index),
      index: index,
      ascending: _ascending,
      selectionIndex: _selectedIds.indexOf(id),
    );
    _selectedIds.remove(id);
    notifyListeners();
    await _service.saveAll(_records);
    return deleted;
  }

  /// Undoes a [deleteRecord]: the record, its note included, goes back
  /// where it was in the list, and in the selection if it was selected.
  Future<void> restoreRecord(DeletedPreRecord deleted) async {
    final record = deleted.record;
    if (_records.any((r) => r.id == record.id)) return;
    if (deleted.ascending == _ascending) {
      _records.insert(deleted.index.clamp(0, _records.length), record);
    } else {
      // The order changed meanwhile: its place is the sort's to find.
      _records.add(record);
      _sortRecords();
    }
    if (deleted.selectionIndex >= 0) {
      _selectedIds.insert(
        deleted.selectionIndex.clamp(0, _selectedIds.length),
        record.id,
      );
    }
    notifyListeners();
    await _service.saveAll(_records);
  }

  /// Removes the records matching [test], and their ids from the
  /// selection: a selected id always has its record (see [recordById]).
  void _removeRecordsWhere(bool Function(PreRecordModel record) test) {
    _records.removeWhere((r) {
      if (!test(r)) return false;
      _selectedIds.remove(r.id);
      return true;
    });
  }

  void _sortRecords() {
    _records.sort((a, b) => _ascending
        ? a.effectiveDateTimeUtc.compareTo(b.effectiveDateTimeUtc)
        : b.effectiveDateTimeUtc.compareTo(a.effectiveDateTimeUtc));
  }

  // ── Notes ────────────────────────────────────────────────────────────────

  /// Saves the note page of record [id]: its [note] (null or empty removes
  /// it) and, when [station] is given, the station picked for it — which also
  /// sets the record's vehicle type.
  Future<void> saveNote(
    int id, {
    required GeologNote? note,
    StationChoice? station,
  }) async {
    _updateRecord(id, (r) {
      var updated = r.withNote(note);
      if (station != null) {
        final (name, address, type) = station;
        updated = updated.withStation(
          stationName: name,
          address: address,
          type: type,
        );
      }
      return updated;
    });
    _sortRecords();
    notifyListeners();
    await _service.saveAll(_records);
  }

  // ── Selection validation ─────────────────────────────────────────────────

  SelectionValidation validateSelection() {
    if (_selectedIds.isEmpty) {
      return const SelectionValidation(isValid: false, isEmpty: true, errors: []);
    }

    final errors = <SelectionError>[];
    if (_selectedIds.length < 2) {
      errors.add(SelectionError.lessThanTwoSelected);
    } else if (_selectedIds.length > 2) {
      errors.add(SelectionError.moreThanTwoSelected);
    } else {
      final a = recordById(_selectedIds[0]);
      final b = recordById(_selectedIds[1]);

      // Rule 1: departure must be before arrival
      if (a.effectiveDateTimeUtc.isAfter(b.effectiveDateTimeUtc)) {
        errors.add(SelectionError.departureAfterArrival);
      }

      // Rule 2: types must be consistent (ignore unknown)
      final bothKnown =
          a.type != VehicleType.unknown && b.type != VehicleType.unknown;
      if (bothKnown && a.type != b.type) {
        errors.add(SelectionError.typeMismatch);
      }
    }

    return SelectionValidation(
      isValid: errors.isEmpty,
      isEmpty: false,
      errors: errors,
    );
  }

  // ── Trip form building ───────────────────────────────────────────────────

  /// How the vehicle type must be resolved for the current (valid) selection.
  /// The type is non-null only for [TypeResolution.known].
  (TypeResolution, VehicleType?) typeResolutionForSelection() {
    const railGroup = {VehicleType.train, VehicleType.metro, VehicleType.rail};

    final depType = recordById(_selectedIds[0]).type;
    final arrType = recordById(_selectedIds[1]).type;
    final depKnown = depType != VehicleType.unknown;
    final arrKnown = arrType != VehicleType.unknown;

    if (!depKnown && !arrKnown) {
      // Both unknown → the user must pick from the full list
      return (TypeResolution.needsFullPicker, null);
    }

    // At least one is known — pick the known one (or either if both known & equal)
    final knownType = depKnown ? depType : arrType;
    if (railGroup.contains(knownType)) {
      // Rail family → let the user disambiguate
      return (TypeResolution.needsRailDisambiguation, null);
    }
    return (TypeResolution.known, knownType);
  }

  /// The fields whose notes disagree between the selected departure and
  /// arrival; the user picks a side for each before [buildTripForm].
  List<GeologNoteConflict> noteConflictsForSelection() =>
      GeologNoteMerger.conflicts(
        recordById(_selectedIds[0]).note,
        recordById(_selectedIds[1]).note,
      );

  /// Builds the trip form for the current selection once [type] has been
  /// resolved (see [typeResolutionForSelection]) and the note conflicts, if
  /// any, settled in [choices] (see [noteConflictsForSelection]).
  TripFormModel buildTripForm(
    VehicleType type, {
    Map<GeologNoteConflict, GeologNoteSide> choices = const {},
  }) {
    final model = TripFormModel();
    model.vehicleType = type;

    final departure = recordById(_selectedIds[0]);
    final arrival = recordById(_selectedIds[1]);
    _applyEndpoint(model, departure, isDeparture: true);
    _applyEndpoint(model, arrival, isDeparture: false);
    GeologNoteMerger.apply(
      model,
      departure: departure.note,
      arrival: arrival.note,
      choices: choices,
    );

    model.initState(); // Toggle hasBeenModified
    return model;
  }

  void _applyEndpoint(
    TripFormModel model,
    PreRecordModel record, {
    required bool isDeparture,
  }) {
    final timezone = tzmap.latLngToTimezoneString(record.lat!, record.long!);
    // The note's date and time, when it has one, replace the recorded ones.
    final dateTime = record.effectiveDateTime;
    final dateOnly = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final timeOnly = TimeOfDay.fromDateTime(dateTime);
    final geoMode = record.stationName?.trim().isEmpty ?? true;

    if (isDeparture) {
      model.setDepartureDateTime(dateOnly, timeOnly, timezone);
      model.departureLat = record.lat;
      model.departureLong = record.long;
      model.departureGeoMode = geoMode;
      if (!geoMode) {
        model.departureStationName = record.stationName;
        model.departureAddress = record.address;
      }
    } else {
      model.setArrivalDateTime(dateOnly, timeOnly, timezone);
      model.arrivalLat = record.lat;
      model.arrivalLong = record.long;
      model.arrivalGeoMode = geoMode;
      if (!geoMode) {
        model.arrivalStationName = record.stationName;
        model.arrivalAddress = record.address;
      }
    }
  }

  // ── Recording ────────────────────────────────────────────────────────────

  /// Records a new log at the current position: shows a pending record
  /// immediately, then resolves coordinates and the nearby station.
  /// [pickStation] is called only when several candidates are found.
  ///
  /// Location permission must already have been granted by the caller.
  Future<RecordOutcome> recordNewLog({
    required TrainlogProvider trainlog,
    required int radiusMeters,
    required StationPicker pickStation,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch;
    debugLog('PreRecord: recordNewLog start (id=$id)');

    try {
      // Show the pending tile immediately.
      _records.add(PreRecordModel(
        id: id,
        dateTime: DateTime.now(),
        loaded: false, // coordinates, station name and address still pending
      ));
      _sortRecords();
      notifyListeners();
      await _service.saveAll(_records);

      if (!await Geolocator.isLocationServiceEnabled()) {
        await _discardRecord(id);
        return RecordOutcome.locationDisabled;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: platformLocationSettings(),
      );

      _updateRecord(
        id,
        (r) => r.copyWith(lat: position.latitude, long: position.longitude),
      );
      await _service.saveAll(_records);

      final stations = await trainlog.findStationsFromCoordinate(
        position.latitude,
        position.longitude,
        distanceLimitMeters: radiusMeters,
      );

      if (stations.isEmpty) {
        // Unknown station (manual input later)
        _updateRecord(
          id,
          (r) => r.copyWith(type: VehicleType.unknown, loaded: true),
        );
        await _service.saveAll(_records);
        return RecordOutcome.noStationFound;
      }

      StationChoice choice;
      if (stations.length == 1) {
        final (name, address, type, _) = stations[0];
        choice = (name, address, type);
      } else {
        final picked = await pickStation(stations);
        if (picked == null) {
          // User cancelled — remove the pending record
          await _discardRecord(id);
          return RecordOutcome.cancelled;
        }
        choice = picked;
      }

      final (name, address, type) = choice;
      _updateRecord(
        id,
        (r) => r.copyWith(
          stationName: name,
          address: address,
          type: type,
          loaded: true,
        ),
      );
      await _service.saveAll(_records);
      debugLog('PreRecord: recorded $name ($type)');
      return RecordOutcome.success;
    } catch (e) {
      debugLog('recordNewLog failed: $e', level: LogLevel.error);
      _removeRecordsWhere((r) => !r.loaded);
      notifyListeners();
      await _service.saveAll(_records);
      return RecordOutcome.failed;
    }
  }

  void _updateRecord(int id, PreRecordModel Function(PreRecordModel) update) {
    final index = _records.indexWhere((r) => r.id == id);
    if (index == -1) return;
    _records[index] = update(_records[index]);
    notifyListeners();
  }

  Future<void> _discardRecord(int id) async {
    _removeRecordsWhere((r) => r.id == id);
    notifyListeners();
    await _service.saveAll(_records);
  }
}
