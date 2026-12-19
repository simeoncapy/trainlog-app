import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';

/// Every codepoint of Plane 0 (Basic Multilingual Plane, U+0000–U+FFFF)
/// followed by every codepoint of Plane 1 (Supplementary Multilingual Plane,
/// U+10000–U+1FFFF), with no codepoint removed. That includes control
/// characters, NUL, the newline (U+000A) that is meaningful in free-text
/// fields such as `notes`, and the lone-surrogate code units (0xD800–0xDFFF)
/// that a Dart string can still carry as UTF-16 code units.
String get _utf8Sample {
  final buffer = StringBuffer();
  for (int cp = 0x0000; cp <= 0xFFFF; cp++) {
    buffer.writeCharCode(cp);
  }
  for (int cp = 0x10000; cp <= 0x1FFFF; cp++) {
    buffer.writeCharCode(cp);
  }
  return buffer.toString();
}

/// The user-editable free-text columns of a trip.
const List<String> _userColumns = [
  'origin_station',
  'destination_station',
  'line_name',
  'material_type',
  'seat',
  'reg',
  'notes',
];

/// Full header, in the order the CSV export / parser expects.
const List<String> _header = [
  'uid',
  'username',
  'origin_station',
  'destination_station',
  'start_datetime',
  'end_datetime',
  'line_name',
  'material_type',
  'seat',
  'reg',
  'notes',
];

void main() {
  group('CSV load keeps every UTF-8 character in user-input columns', () {
    test('every user-input column round-trips the full UTF-8 sample', () async {
      // One row per user column, so the full sample is present in each of the
      // seven columns and a column mix-up would be caught by field placement.
      final rows = <List<String>>[
        _header,
        for (int i = 0; i < _userColumns.length; i++)
          _rowFor(_userColumns[i], i),
      ];

      // The writer must use the same eol as the parser (`\n`), otherwise a
      // newline inside a quoted field is not reassembled across rows.
      final csvContent = const ListToCsvConverter(eol: '\n').convert(rows);

      final trips = await TripsRepository.parseCsv(csvContent);
      expect(trips, hasLength(_userColumns.length));

      for (int i = 0; i < _userColumns.length; i++) {
        final column = _userColumns[i];
        final trip = trips[i];
        expect(_fieldOf(trip, column), _utf8Sample,
            reason: 'column $column lost or altered UTF-8 characters');
      }
    });
  });
}

List<String> _rowFor(String focusColumn, int index) {
  final values = <String, String>{
    'uid': 'uid-${index + 1}',
    'username': 'utf8tester',
    'start_datetime': '2026-11-20T08:00:00Z',
    'end_datetime': '2026-11-20T10:00:00Z',
  };
  for (final column in _userColumns) {
    values[column] = column == focusColumn ? _utf8Sample : 'placeholder_$column';
  }
  return [for (final column in _header) values[column] ?? ''];
}

String? _fieldOf(Trips trip, String column) {
  return switch (column) {
    'origin_station' => trip.originStation,
    'destination_station' => trip.destinationStation,
    'line_name' => trip.lineName,
    'material_type' => trip.materialType,
    'seat' => trip.seat,
    'reg' => trip.reg,
    'notes' => trip.notes,
    _ => throw ArgumentError('unknown column $column'),
  };
}