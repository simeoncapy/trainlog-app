import 'package:flutter/material.dart';
import 'package:trainlog_app/features/trips/search_filter_sheet/sheet_common.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';

/// One selectable value of a group (a country, an operator or a tag).
class GroupEntry {
  final String value;
  final String label;
  final Widget? leading;
  final int tripCount;

  /// The search also looks in [value] (a country code), unless it means
  /// nothing to the user.
  final bool isValueSearched;

  const GroupEntry({
    required this.value,
    required this.label,
    this.leading,
    this.tripCount = 0,
    this.isValueSearched = true,
  });
}

/// The selection of a group on one line.
String groupSummary(AppLocalizations l10n, List<GroupEntry> selected) {
  // None selected = no restriction ("All"). Every one selected is a
  // restriction (it leaves out the trips with no operator or country)
  // and an active filter: it reads as the selection it is.
  if (selected.isEmpty) return l10n.tripsSearchFilterAny;
  final shown = selected.take(2).map((e) => e.label).join(', ');
  return selected.length > 2 ? '$shown +${selected.length - 2}' : shown;
}

/// Main-sheet section for a multi-select group (Countries / Operators / Tags):
/// title with a selected-count badge, the selected values as removable chips
/// and an "+ Add" chip opening the dedicated picker view.
class FilterGroupSection extends StatelessWidget {
  const FilterGroupSection({
    super.key,
    required this.title,
    required this.addLabel,
    required this.selectedEntries,
    required this.onAdd,
    required this.onRemove,
  });

  final String title;
  final String addLabel;
  final List<GroupEntry> selectedEntries;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetSectionTitle(
          text: title,
          trailing: selectedEntries.isEmpty
              ? null
              : SheetCountBadge(count: selectedEntries.length),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in selectedEntries)
              SelectedValueChip(
                label: entry.label,
                leading: entry.leading,
                onRemove: () => onRemove(entry.value),
              ),
            AddValueChip(label: addLabel, onTap: onAdd),
          ],
        ),
      ],
    );
  }
}
