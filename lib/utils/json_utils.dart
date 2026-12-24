/// Reading values of a JSON answer, whichever way the server wrote them (a
/// decimal column may come as a number or as text).
library;

int? jsonInt(Object? value) => switch (value) {
  num() => value.toInt(),
  String() => int.tryParse(value),
  _ => null,
};

double? jsonDouble(Object? value) => switch (value) {
  num() => value.toDouble(),
  String() => double.tryParse(value),
  _ => null,
};

/// A date, or a date and time, in the local wall-clock time it is written in.
DateTime? jsonDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

String? jsonText(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
