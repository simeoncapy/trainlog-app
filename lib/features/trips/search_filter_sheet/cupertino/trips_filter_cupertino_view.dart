import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/trips/search_filter_sheet/filter_group_section.dart';
import 'package:trainlog_app/features/trips/search_filter_sheet/trips_filter_controller.dart';
import 'package:trainlog_app/features/trips/search_filter_sheet/trips_filter_entries.dart';
import 'package:trainlog_app/features/trips/search_filter_sheet/cupertino/when_section_cupertino.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_search_field.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_vehicle_type_filter_chips.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';

/// Trips search & filter, iOS 26 view: glass ✕ / title / ↺ bar, search
/// field, a grouped list (period menu with optional From / To dates,
/// countries, operators and tags as summary rows opening the pickers), the
/// vehicle capsules. No "Show N trips" button: the trip count is the line
/// under the title, and closing the sheet (✕ or swipe down) applies the
/// filter. The Liquid Glass sheet draws its own grab handle.
///
/// Reads and changes the shared [TripsFilterController]. When [picker] is
/// set (country, operator or tag picker), it replaces the form.
class TripsFilterCupertinoView extends StatelessWidget {
  const TripsFilterCupertinoView({
    super.key,
    required this.keywordController,
    required this.scrollController,
    required this.picker,
    required this.onOpenCountries,
    required this.onOpenOperators,
    required this.onOpenTags,
  });

  final TextEditingController keywordController;
  final ScrollController scrollController;
  final Widget? picker;
  final VoidCallback onOpenCountries;
  final VoidCallback onOpenOperators;
  final VoidCallback onOpenTags;

  @override
  Widget build(BuildContext context) {
    return picker ?? _buildMainView(context, AppLocalizations.of(context)!);
  }

  Widget _buildMainView(BuildContext context, AppLocalizations l10n) {
    final filter = context.watch<TripsFilterController>();
    final trainlog = Provider.of<TrainlogProvider>(context, listen: false);

    final countries = countryEntries(context, filter);
    final operators = operatorEntries(context, filter, trainlog);
    final selectedCountryEntries = countries
        .where((e) => filter.countries.contains(e.value))
        .toList();
    final selectedOperatorEntries = operators
        .where((e) => filter.operators.contains(e.value))
        .toList();
    final selectedTagEntries = tagEntries([
      for (final c in filter.tagChoices)
        if (filter.tags.contains(c.tag.uid)) c,
    ]);
    final allTypesSelected = filter.allTypesSelected;

    return Column(
      children: [
        GlassSheetHeader(
          title: l10n.tripsSearchFilterTitle,
          subtitle: l10n.filterTripCount(filter.matchCount),
          closeTooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          resetTooltip: l10n.mapFilterReset,
          // Closing applies the filter (no "Show N trips" button on iOS).
          onClose: () =>
              Navigator.of(context, rootNavigator: true).pop(filter.result),
          onReset: filter.reset,
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdaptiveSearchField(
                  controller: keywordController,
                  placeholder: l10n.tripsSearchFilterSearchHint,
                ),
                const SizedBox(height: 18),
                CupertinoWhenSection(
                  quickFilter: filter.quickFilter,
                  fromDate: filter.fromDate,
                  toDate: filter.toDate,
                  onQuickFilterSelected: filter.selectQuickFilter,
                  onCustomSelected: filter.selectCustomRange,
                  onFromDateChanged: filter.setFromDate,
                  onToDateChanged: filter.setToDate,
                ),
                const SizedBox(height: 18),
                AppGroupedSection(
                  children: [
                    AppListTile.form(
                      title: l10n.tripsSearchFilterCountries,
                      trailing: AppDisclosure(
                        value: groupSummary(l10n, selectedCountryEntries),
                      ),
                      onTap: onOpenCountries,
                    ),
                    AppListTile.form(
                      title: l10n.tripsSearchFilterOperators,
                      trailing: AppDisclosure(
                        value: groupSummary(l10n, selectedOperatorEntries),
                      ),
                      onTap: onOpenOperators,
                    ),
                    if (filter.tagOptions.isNotEmpty)
                      AppListTile.form(
                        title: l10n.menuTagsTitle,
                        trailing: AppDisclosure(
                          value: groupSummary(l10n, selectedTagEntries),
                        ),
                        onTap: onOpenTags,
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                GlassFilterSectionHeader(
                  title: l10n.typeTitle,
                  actionLabel: allTypesSelected
                      ? l10n.filterDeselectAll
                      : l10n.filterSelectAll,
                  onAction: allTypesSelected
                      ? filter.clearTypes
                      : filter.selectAllTypes,
                ),
                const SizedBox(height: 6),
                AdaptiveVehicleTypeFilterChips(
                  availableTypes: filter.typeOptions,
                  selectedTypes: filter.types,
                  onTypeToggle: filter.setTypeSelected,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
