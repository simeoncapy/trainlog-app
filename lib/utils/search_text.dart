import 'package:diacritic/diacritic.dart';

final _combiningMarks = RegExp('[\\u0300-\\u036f]');

/// [text] as a search compares it: without case, accents nor the spaces
/// around it. "Köln", "KÖLN" and "koln" give the same.
String searchText(String text) => removeDiacritics(
  // The package makes it a single s.
  text.trim().toLowerCase().replaceAll('ß', 'ss'),
).replaceAll(_combiningMarks, '');
