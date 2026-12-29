import 'package:flutter/widgets.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_section.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/widgets/section_pill_bar.dart';

/// Sticky horizontal pill bar anchoring the sections of the edit form, in the
/// style of the ranking category selector (see [SectionPillBar]).
class EditTripSectionBar extends StatelessWidget {
  const EditTripSectionBar({
    super.key,
    required this.selected,
    required this.onSelected,
    this.sections = EditTripSection.trip,
  });

  final EditTripSection selected;
  final ValueChanged<EditTripSection> onSelected;
  final List<EditTripSection> sections;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return SectionPillBar<EditTripSection>(
      sections: sections,
      label: (section) => section.label(loc),
      selected: selected,
      onSelected: onSelected,
    );
  }
}
