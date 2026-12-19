import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/energy_type.dart';
import 'package:trainlog_app/core/data/models/geolog_note.dart';
import 'package:trainlog_app/core/data/models/pre_record_model.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';

/// What the note page hands back when it is saved.
class GeologNoteResult {
  /// The note to keep; null when it was deleted (or left empty).
  final GeologNote? note;

  /// The station picked on the page; null when the station was not changed.
  final StationChoice? station;

  const GeologNoteResult({required this.note, this.station});
}

/// State and actions of a Geolog's note page, shared by its Material and
/// iOS views: the station (searched among the stations around the Geolog),
/// the date, time and delay, and a [TripFormModel] behind the operator,
/// details and ticket blocks shared with the trip forms.
class GeologNoteController extends ChangeNotifier {
  GeologNoteController({required this.record})
    : form = _seedForm(record.note),
      _station = (record.stationName, record.address, record.type),
      _dateTime = record.note?.dateTime,
      _delayMinutes = record.note?.delayMinutes;

  final PreRecordModel record;

  /// The trip form behind the shared operator, details and ticket blocks.
  final TripFormModel form;

  StationChoice _station;
  bool _stationChanged = false;
  DateTime? _dateTime;
  int? _delayMinutes;
  bool _closing = false;

  StationChoice get station => _station;

  /// The date and time set on the note; null keeps the recorded one.
  DateTime? get dateTime => _dateTime;

  /// The date and time the page shows: the note's, else the recorded one.
  DateTime get shownDateTime => _dateTime ?? record.dateTime;

  /// Whether the date or time was moved away from the recorded one.
  bool get dateTimeEdited => _dateTime != null && _dateTime != record.dateTime;

  int? get delayMinutes => _delayMinutes;

  /// Whether the station can be searched: the Geolog has a position.
  bool get canSearchStation => record.lat != null && record.long != null;

  /// Whether closing the page loses changes, and so asks first.
  bool get needsExitConfirmation =>
      !_closing &&
      (form.hasBeenChanged ||
          _stationChanged ||
          _dateTime != record.note?.dateTime ||
          _delayMinutes != record.note?.delayMinutes);

  void pickStation(StationChoice station) {
    _station = station;
    _stationChanged = true;
    notifyListeners();
  }

  void setDateTime(DateTime? value) {
    _dateTime = value;
    notifyListeners();
  }

  void setDelayMinutes(int? value) {
    _delayMinutes = value;
    notifyListeners();
  }

  static TripFormModel _seedForm(GeologNote? note) {
    final form = TripFormModel();
    if (note != null) {
      form.selectedOperators = List.of(note.operators);
      form.line = note.line;
      form.material = note.material;
      form.registration = note.registration;
      form.seat = note.seat;
      form.notes = note.memo;
      form.price = note.price;
      form.currencyCode = note.currency;
      form.purchaseDate = note.purchaseDate;
      if (note.energy != null) form.energyType = note.energy!;
    }
    form.initState();
    return form;
  }

  /// The note as the page shows it.
  GeologNote buildNote() {
    final price = form.price;
    return GeologNote(
      dateTime: _dateTime,
      delayMinutes: _delayMinutes,
      operators: form.selectedOperators
          .map((op) => op.trim())
          .where((op) => op.isNotEmpty)
          .toList(),
      line: GeologNote.clean(form.line),
      material: GeologNote.clean(form.material),
      registration: GeologNote.clean(form.registration),
      seat: GeologNote.clean(form.seat),
      memo: GeologNote.clean(form.notes),
      price: price,
      // The ticket fields only mean anything alongside a price.
      currency: price == null ? null : GeologNote.clean(form.currencyCode),
      purchaseDate: price == null ? null : form.purchaseDate,
      energy: form.energyType == EnergyType.auto ? null : form.energyType,
    );
  }

  /// What the page pops with when saved. The page then closes without
  /// asking.
  GeologNoteResult save() {
    _closing = true;
    final note = buildNote();
    return GeologNoteResult(
      note: note.isEmpty ? null : note,
      station: _stationChanged ? _station : null,
    );
  }

  /// What the page pops with once the note was deleted.
  GeologNoteResult delete() {
    _closing = true;
    return const GeologNoteResult(note: null);
  }

  @override
  void dispose() {
    form.dispose();
    super.dispose();
  }
}
