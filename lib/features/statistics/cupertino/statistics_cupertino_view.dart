import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/statistics_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/features/statistics/statistics_chart.dart';
import 'package:trainlog_app/features/statistics/statistics_controller.dart';
import 'package:trainlog_app/features/statistics/cupertino/statistics_table_cupertino.dart';
import 'package:trainlog_app/features/statistics/statistics_graph_images.dart';
import 'package:trainlog_app/features/statistics/widgets/stats_figure_text.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/app_steps_tab_bar.dart';
import 'package:trainlog_app/ui/cupertino/glass_info_popover.dart';
import 'package:trainlog_app/ui/cupertino/glass_menu_parts.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/features/statistics/statistics_labels.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

/// The Statistics page on iOS: a large title with the sort menu, the view's
/// segmented control (icons only) at full width, the year, mode and unit
/// menus, the dimension as the chart's heading menu, the total, then the
/// chart on a rounded card.
class StatisticsCupertinoView extends StatelessWidget {
  const StatisticsCupertinoView({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ListView(
      padding: EdgeInsets.only(bottom: media.padding.bottom + 24),
      children: const [
        _TitleBar(),
        _ViewSegments(),
        SizedBox(height: 12),
        _FilterCapsules(),
        SizedBox(height: 18),
        _DimensionHeading(),
        SizedBox(height: 6),
        _TotalFigure(),
        SizedBox(height: 12),
        _ChartCard(),
      ],
    );
  }
}

/// "Statistics" in the large-title style, with the round sort menu (not on
/// the pie, which keeps its own order).
class _TitleBar extends StatelessWidget {
  const _TitleBar();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final controller = context.watch<StatisticsController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 16, 10),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              child: Text(
                loc.statisticsTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CupertinoTheme.of(
                  context,
                ).textTheme.navLargeTitleTextStyle,
              ),
            ),
            if (controller.canSort)
              GlassMenuIconButton(
                icon: CupertinoIcons.arrow_up_arrow_down,
                semanticLabel: loc.rankingSortMenu,
                sections: _sortSections(loc, controller),
              ),
          ],
        ),
      ),
    );
  }

  List<AppMenuSection> _sortSections(
    AppLocalizations loc,
    StatisticsController controller,
  ) => [
    AppMenuSection(
      entries: [
        AppMenuEntry(
          label: loc.rankingSortByValue,
          checked: !controller.sortedAlpha,
          onTap: () => controller.sortedAlpha = false,
        ),
        AppMenuEntry(
          label: loc.rankingSortAlphabetical,
          checked: controller.sortedAlpha,
          onTap: () => controller.sortedAlpha = true,
        ),
      ],
    ),
  ];
}

/// Year, mode and unit, each a capsule opening its own menu. Unfiltered,
/// the year and mode capsules name their menu; filtered, they show the
/// choice, filled (the mode in its colour). Year and unit labels are short;
/// the mode takes the rest of the row, with an ellipsis if needed. The "Years"
/// dimension spans every year, so it has no year menu.
class _FilterCapsules extends StatelessWidget {
  const _FilterCapsules();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final statsProv = context.watch<StatisticsProvider>();
    final years = context.watch<TripsProvider>().years;
    final vehicles = context.watch<TripsProvider>().vehicleTypesWithoutPoi;
    final palette = MapColorPaletteHelper.getPalette(
      context.watch<SettingsProvider>().mapColorPalette,
    );
    final label = CupertinoColors.label.resolveFrom(context);
    final year = statsProv.year ?? 0;
    final vehicle = statsProv.vehicle;
    Color vehicleColor(VehicleType? v) =>
        v == null ? label : palette[v] ?? label;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          if (statsProv.graph != GraphType.years)
            GlassMenuCapsule(
              // Unfiltered, the capsule names its menu ("Year").
              label: year == 0 ? loc.statisticsFilterYear : year.toString(),
              selected: year != 0,
              leading: CupertinoIcons.calendar,
              semanticLabel: loc.statisticsFilterYear,
              menuWidth: 220,
              sections: [
                AppMenuSection(
                  entries: [
                    for (final y in [0, ...years])
                      AppMenuEntry(
                        label: _yearLabel(loc, y),
                        checked: y == year,
                        onTap: () => statsProv.year = y,
                      ),
                  ],
                ),
              ],
            ),
          Flexible(
            child: GlassMenuCapsule(
              label: vehicle == null
                  ? loc.statisticsFilterMode
                  : _vehicleLabel(context, vehicle),
              selected: vehicle != null,
              selectedColor: vehicle == null ? null : vehicleColor(vehicle),
              leading: statisticsVehicleIcon(vehicle).icon,
              leadingColor: vehicleColor(vehicle),
              semanticLabel: loc.statisticsFilterMode,
              sections: [
                AppMenuSection(
                  entries: [
                    for (final v in <VehicleType?>[null, ...vehicles])
                      AppMenuEntry(
                        label: _vehicleLabel(context, v),
                        checked: v == vehicle,
                        leading: Icon(
                          statisticsVehicleIcon(v).icon,
                          size: 18,
                          color: vehicleColor(v),
                        ),
                        onTap: () => statsProv.vehicle = v,
                      ),
                  ],
                ),
              ],
            ),
          ),
          GlassMenuCapsule(
            label: statsProv.unit.label(context),
            selected: false,
            leading: statsProv.unit.icon().icon,
            semanticLabel: loc.statisticsFilterUnit,
            menuWidth: 200,
            sections: [
              AppMenuSection(
                entries: [
                  for (final u in GraphUnit.values)
                    AppMenuEntry(
                      label: u.label(context),
                      checked: u == statsProv.unit,
                      onTap: () => statsProv.unit = u,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _yearLabel(AppLocalizations loc, int year) =>
    year == 0 ? loc.tripsFilterAllYears : year.toString();

String _vehicleLabel(BuildContext context, VehicleType? v) => v == null
    ? AppLocalizations.of(context)!.statisticsAllVehicles
    : v.label(context);

/// Bars, pie or table: an icon-only segmented control at full width.
class _ViewSegments extends StatelessWidget {
  const _ViewSegments();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final controller = context.watch<StatisticsController>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppStepsTabBar(
        fullWidth: true,
        selectedIndex: controller.view.index,
        onTabChanged: (i) => controller.view = StatisticsView.values[i],
        tabs: [
          AppStepsTab(
            label: loc.statisticsViewBar,
            iconOnly: true,
            leadingIcon: const Icon(CupertinoIcons.chart_bar_alt_fill),
          ),
          AppStepsTab(
            label: loc.statisticsViewPie,
            iconOnly: true,
            leadingIcon: const Icon(CupertinoIcons.chart_pie_fill),
          ),
          AppStepsTab(
            label: loc.statisticsViewTable,
            iconOnly: true,
            leadingIcon: const Icon(CupertinoIcons.table),
          ),
        ],
      ),
    );
  }
}

/// The dimension (Operator, Country…) as the chart's heading, opening a
/// menu of the other dimensions.
class _DimensionHeading extends StatelessWidget {
  const _DimensionHeading();

  @override
  Widget build(BuildContext context) {
    final statsProv = context.watch<StatisticsProvider>();
    final label = statsProv.graph.label(context, statsProv.vehicle);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: GlassMenuHeading(
          label: label,
          semanticLabel: label,
          style: AppTheme.displayFont.copyWith(
            fontSize: Theme.of(context).textTheme.titleLarge?.fontSize,
            color: AppColors.amber,
          ),
          sections: [
            AppMenuSection(
              entries: [
                for (final g in GraphType.values)
                  AppMenuEntry(
                    label: g.label(context, statsProv.vehicle),
                    checked: g == statsProv.graph,
                    leading: Icon(
                      g.icon().icon,
                      size: 18,
                      color: CupertinoColors.label.resolveFrom(context),
                    ),
                    onTap: () => statsProv.graph = g,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The total as a large figure, with the unit scale behind an info button
/// for the units shortened to k/M/G (distance, CO2).
class _TotalFigure extends StatelessWidget {
  const _TotalFigure();

  @override
  Widget build(BuildContext context) {
    final statsProv = context.watch<StatisticsProvider>();
    final text = Theme.of(context).textTheme;
    final units = statsProv.unitsByFactor(context);
    final showUnits =
        statsProv.unit != GraphUnit.trip &&
        statsProv.unit != GraphUnit.duration &&
        units != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text.rich(
                  statsFigureSpans(
                    statsProv.isLoading
                        ? '–'
                        : statsProv.totalFormatted(context),
                    mono: AppTheme.monoFont.copyWith(
                      fontSize: text.titleMedium?.fontSize,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.label.resolveFrom(context),
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showUnits)
                GlassInfoButton(
                  semanticLabel: _unitsTitle(context),
                  child: _UnitsTable(units: units),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _unitsTitle(BuildContext context) => AppLocalizations.of(
  context,
)!.statisticsUnitLabel.replaceAll(RegExp(r'\s*:\s*$'), '');

/// The scale of the units shortened to k/M/G: "1 Mm = 1 000 km"… in
/// columns, values right-aligned, figures in Space Mono, under the title
/// "Units".
class _UnitsTable extends StatelessWidget {
  const _UnitsTable({required this.units});

  final Map<UnitFactor, String> units;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = CupertinoColors.label.resolveFrom(context);
    final mono = AppTheme.monoFont.copyWith(fontSize: 14, color: label);
    final base = units[UnitFactor.base]!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _unitsTitle(context),
          style: text.titleSmall?.copyWith(color: label, letterSpacing: 0),
        ),
        const SizedBox(height: 8),
        // Columns as in the Android tooltip: unit = value (right-aligned) base.
        Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            for (final f in UnitFactor.values.where(
              (f) => f != UnitFactor.base,
            ))
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text.rich(
                      statsFigureSpans('1 ${units[f]}', mono: mono),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('=', style: mono),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      formatNumber(context, f.multiplier, noDecimal: true),
                      style: mono,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text.rich(statsFigureSpans(base, mono: mono)),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// The chart on a rounded surface card, without border or shadow. The
/// table is an inset grouped list on the page instead, under its unit.
class _ChartCard extends StatelessWidget {
  const _ChartCard();

  @override
  Widget build(BuildContext context) {
    final view = context.select<StatisticsController, StatisticsView>(
      (c) => c.view,
    );
    if (view == StatisticsView.table) {
      final statsProv = context.watch<StatisticsProvider>();
      final loc = AppLocalizations.of(context)!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (statsProv.unit != GraphUnit.duration)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
              child: Text(
                '${loc.statisticsUnitLabel} ${statsProv.baseUnitLabel(context)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  letterSpacing: 0,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: StatisticsChart(
              tableBuilder: (_, data) => StatisticsTableCupertino(data: data),
            ),
          ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: Theme.of(context).colorScheme.surface,
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(26)),
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.fromLTRB(12, 16, 12, 12),
          child: StatisticsChart(),
        ),
      ),
    );
  }
}
