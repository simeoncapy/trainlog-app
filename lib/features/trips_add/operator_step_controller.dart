import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/core/services/operator_suggestion_service.dart';

/// State and actions of the operator step: the operators picked for the
/// trip (kept in [model]) and the suggestions from the user's own trips on
/// the same route, refreshed when the vehicle type or the stations change.
class OperatorStepController extends ChangeNotifier {
  OperatorStepController({
    required this.model,
    required TripsRepository? Function() repository,
    required List<String> Function(String query, int limit) closestOperators,
    OperatorSuggestionService suggestionService =
        const OperatorSuggestionService(),
  }) : _repository = repository,
       _closestOperators = closestOperators,
       _service = suggestionService {
    model.addListener(refreshSuggestions);
    refreshSuggestions();
  }

  final TripFormModel model;
  final TripsRepository? Function() _repository;
  final List<String> Function(String query, int limit) _closestOperators;
  final OperatorSuggestionService _service;

  List<OperatorSuggestion> _suggestions = const [];
  String? _inputsKey;
  bool _disposed = false;

  List<String> get selected => model.selectedOperators;

  /// Suggestions not picked yet.
  List<OperatorSuggestion> get suggestions =>
      _suggestions.where((s) => !selected.contains(s.name)).toList();

  /// Known operators closest to [query] (none while it is blank).
  List<String> search(String query, {int limit = 10}) {
    final q = query.trim();
    return q.isEmpty ? const [] : _closestOperators(q, limit);
  }

  void add(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || selected.contains(trimmed)) return;
    model.setOperators([...selected, trimmed]);
    model.clearOperatorError();
  }

  /// Adds a typed name, spelled as the known operator when it is exactly
  /// one (case aside).
  void addTyped(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    final closest = search(trimmed, limit: 1);
    add(
      closest.isNotEmpty && closest.first.toLowerCase() == trimmed.toLowerCase()
          ? closest.first
          : trimmed,
    );
  }

  void remove(String name) {
    model.setOperators(selected.where((op) => op != name).toList());
  }

  /// Asks for suggestions again when the inputs they depend on changed.
  void refreshSuggestions() {
    final repository = _repository();
    if (repository == null) return;
    final key = [
      model.vehicleType?.name,
      model.departureLat,
      model.departureLong,
      model.departureStationName,
      model.arrivalLat,
      model.arrivalLong,
      model.arrivalStationName,
    ].join('|');
    if (key == _inputsKey) return;
    _inputsKey = key;

    _service
        .suggest(
          repository: repository,
          vehicleType: model.vehicleType ?? VehicleType.train,
          departureLat: model.departureLat,
          departureLong: model.departureLong,
          departureName: model.departureStationName,
          arrivalLat: model.arrivalLat,
          arrivalLong: model.arrivalLong,
          arrivalName: model.arrivalStationName,
        )
        .then((results) {
          if (_disposed || key != _inputsKey) return;
          _suggestions = results;
          notifyListeners();
        });
  }

  @override
  void dispose() {
    _disposed = true;
    model.removeListener(refreshSuggestions);
    super.dispose();
  }
}
