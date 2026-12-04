import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/models/trips_filter.dart';
import 'package:trainlog_app/features/trips/trips_table_controller.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/features/trips/detail_sheet/show_trip_details_sheet.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/style_utils.dart';
import 'package:trainlog_app/core/data/models/time_moment.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/models/operator_logos.dart';
import 'package:trainlog_app/ui/models/trip_visibility_view.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

class TripTableView extends StatefulWidget {
  final TripsRepository repo;
  final TrainlogProvider trainlog;
  final TripsFilterResult? filter;
  final TimeMoment timeMoment;

  /// `TripsProvider.revision` at build time. The repository object stays the
  /// same when a trip is edited, added or deleted, so this counter is what
  /// tells the table ([TripsTableController]) that its rows are stale.
  final int revision;

  /// Height kept free under the rows for the pagination footer and what
  /// covers the page bottom (tab bar, home indicator), from the bottom
  /// safe-area inset.
  final double Function(double bottomInset) footerHeight;

  const TripTableView({
    super.key,
    required this.repo,
    required this.trainlog,
    required this.filter,
    required this.timeMoment,
    required this.revision,
    required this.footerHeight,
  });

  @override
  State<TripTableView> createState() => _TripTableViewState();
}

class _TripTableViewState extends State<TripTableView> {
  int _sortColumnIndex = 2;
  bool _sortAscending = false;
  TripsTableController? _controller;
  _TripsDataSource? _dataSource;
  Key _tableKey = UniqueKey();

  @override
  void didUpdateWidget(TripTableView old) {
    super.didUpdateWidget(old);
    if (old.filter != widget.filter ||
        old.timeMoment != widget.timeMoment ||
        old.repo != widget.repo) {
      _disposeSource();
      _tableKey = UniqueKey();
    } else if (old.revision != widget.revision) {
      // Same query, changed data: re-read the rows but keep the table's own
      // state (sort column, current page) rather than rebuilding it.
      _controller?.refresh();
    }
  }

  @override
  void dispose() {
    _disposeSource();
    super.dispose();
  }

  void _disposeSource() {
    _dataSource?.dispose();
    _controller?.dispose();
    _dataSource = null;
    _controller = null;
  }

  /// The column the table is sorted by, as [TripsTableController.sort]
  /// names it.
  String _sortKey(List<String> visibleColumns) =>
      visibleColumns.length > _sortColumnIndex
      ? visibleColumns[_sortColumnIndex]
      : 'startTime';

  @override
  Widget build(BuildContext context) {
    const width = 1500.0;
    final visibleColumns = _getVisibleColumns(width);

    if (_dataSource == null) {
      final controller = TripsTableController(
        repo: widget.repo,
        filter: widget.filter,
        timeMoment: widget.timeMoment,
      );
      controller
        ..sort(_sortKey(visibleColumns), ascending: _sortAscending)
        ..refresh();
      _controller = controller;
      _dataSource = _TripsDataSource(
        controller,
        widget.trainlog,
        context.read<SettingsProvider>(),
        onTripTap: (trip) => showAdaptiveTripBottomSheet(context, trip: trip),
      );
    }

    _dataSource!
      ..evenRowColor = Theme.of(context).colorScheme.surfaceContainerHighest
      ..setVisibleColumns(visibleColumns);

    return LayoutBuilder(
      builder: (context, constraints) {
        final btmPad = MediaQuery.of(context).padding.bottom;
        const double headingHeight = 56.0;
        const double rowHeight = 48.0;
        final double footerHeight = widget.footerHeight(btmPad);
        final rowsPerPage =
            ((constraints.maxHeight - headingHeight - footerHeight) ~/ rowHeight).clamp(5, 50);

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: DataTableTheme(
              data: DataTableTheme.of(context).copyWith(
                headingRowColor: WidgetStateProperty.resolveWith<Color?>(
                  (_) => Theme.of(context).colorScheme.primaryContainer,
                ),
                headingTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width,
                    maxWidth: MediaQuery.of(context).size.width,
                  ),
                  child: PaginatedDataTable(
                    showCheckboxColumn: false,
                    key: _tableKey,
                    columns: _buildDataColumns(visibleColumns, width),
                    source: _dataSource!,
                    sortColumnIndex: _sortColumnIndex,
                    sortAscending: _sortAscending,
                    horizontalMargin: 5,
                    columnSpacing: 5,
                    showFirstLastButtons: true,
                    rowsPerPage: rowsPerPage,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<String> _getVisibleColumns(double width) {
    final columns = ['type', 'origin_destination', 'startTime', 'endTime'];
    if (width > 800) columns.add('operator');
    if (width > 1000) columns.add('lineName');
    if (width > 1200) columns.add('tripLength');
    if (width > 1100) columns.add('visibility');
    return columns;
  }

  List<DataColumn> _buildDataColumns(List<String> keys, double width) {
    return List.generate(keys.length, (index) {
      final label = _getLabel(keys[index]);
      return DataColumn(
        label: Text(label),
        columnWidth: (index == 0 && width < 750) ? const FixedColumnWidth(32) : null,
        onSort: (columnIndex, ascending) => setState(() {
          _sortColumnIndex = columnIndex;
          _sortAscending = ascending;
          _controller!.sort(_sortKey(keys), ascending: ascending);
          _tableKey = UniqueKey();
        }),
      );
    });
  }

  String _getLabel(String key) {
    final loc = AppLocalizations.of(context)!;
    switch (key) {
      case 'type':
        return '';
      case 'origin_destination':
        return loc.tripsTableHeaderOriginDestination;
      case 'origin':
        return loc.tripsTableHeaderOrigin;
      case 'destination':
        return loc.tripsTableHeaderDestination;
      case 'startTime':
        return loc.tripsTableHeaderStartTime;
      case 'endTime':
        return loc.tripsTableHeaderEndTime;
      case 'operator':
        return loc.operator;
      case 'lineName':
        return loc.tripsTableHeaderLineName;
      case 'tripLength':
        return loc.tripsTableHeaderTripLength;
      case 'visibility':
        return loc.tripsTableHeaderVisibility;
      default:
        return key;
    }
  }
}

// ---------------------------------------------------------------------------

/// The table's rows, built from the trips [TripsTableController] reads. It
/// holds no `BuildContext`: what a cell needs from one, it reads from its
/// own.
class _TripsDataSource extends DataTableSource {
  _TripsDataSource(
    this._controller,
    this._trainlog,
    this._settings, {
    required this.onTripTap,
  }) {
    _controller.addListener(notifyListeners);
  }

  final TripsTableController _controller;
  final TrainlogProvider _trainlog;
  final SettingsProvider _settings;
  final void Function(Trips trip) onTripTap;

  /// Background of the even rows, from the theme.
  Color? evenRowColor;
  List<String> _visibleColumns = [];

  void setVisibleColumns(List<String> columns) {
    if (listEquals(_visibleColumns, columns)) return;
    _visibleColumns = columns;
    notifyListeners();
  }

  @override
  void dispose() {
    _controller.removeListener(notifyListeners);
    super.dispose();
  }

  @override
  DataRow getRow(int index) {
    final bkgColor = WidgetStateProperty.resolveWith<Color?>(
      (states) => index.isEven ? evenRowColor : null,
    );
    final palette = MapColorPaletteHelper.getPalette(_settings.mapColorPalette);

    final trip = _controller.tripAt(index);
    if (trip == null) {
      return DataRow(
        color: bkgColor,
        cells: List.generate(
          _visibleColumns.length,
          (_) => const DataCell(SizedBox.shrink()),
        ),
      );
    }

    final cells = _visibleColumns.map((key) {
      switch (key) {
        case 'type':
          return DataCell(
            IconTheme(
              data: IconThemeData(color: palette[trip.type]),
              child: trip.type.icon(),
            ),
          );
        case 'origin_destination':
          return DataCell(
            Text('${trip.originStation}\n${trip.destinationStation}'),
          );
        case 'origin':
          return DataCell(Text(trip.originStation));
        case 'destination':
          return DataCell(Text(trip.destinationStation));
        case 'startTime':
          return DataCell(
            _TimeCell(
              datetime: trip.startDatetime,
              delay: trip.departureDelayInMinutes,
              delayFormatted: trip.departureDelayFormatted,
              noTime: trip.isDateOnly,
              shrinkCondition: trip.isUnknownPastFuture,
            ),
          );
        case 'endTime':
          return DataCell(
            _TimeCell(
              datetime: trip.endDatetime,
              delay: trip.arrivalDelayInMinutes,
              delayFormatted: trip.arrivalDelayFormatted,
              noTime: trip.isDateOnly,
              shrinkCondition: trip.isDateOnly,
            ),
          );
        case 'operator':
          if (trip.operatorName.isEmpty) return const DataCell(SizedBox.shrink());
          final operators = trip.operatorName
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
          return DataCell(
            Tooltip(
              message: operators.join(', '),
              child: Builder(
                builder: (context) => _OperatorLogoWithCount(
                  image: withOperatorLogoBg(
                    context,
                    _trainlog.getOperatorImage(
                      operators.join('&&'),
                      maxWidth: 45,
                      maxHeight: 45,
                    ),
                  ),
                  count: operators.length,
                ),
              ),
            ),
          );
        case 'lineName':
          return DataCell(Text(
            trip.lineName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ));
        case 'tripLength':
          return DataCell(Text(
            '${(trip.tripLength / 1000).round()} km',
            textAlign: TextAlign.end,
          ));
        case 'visibility':
          return DataCell(Icon(trip.visibility.icon()));
        default:
          return const DataCell(SizedBox.shrink());
      }
    }).toList();

    return DataRow(
      color: bkgColor,
      onSelectChanged: (_) => onTripTap(trip),
      cells: cells,
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => _controller.rowCount;

  @override
  int get selectedRowCount => 0;
}

/// A date over its time, with the delay beside the time.
class _TimeCell extends StatelessWidget {
  const _TimeCell({
    required this.datetime,
    this.delay,
    this.delayFormatted,
    this.noTime = false,
    this.shrinkCondition = false,
  });

  final DateTime datetime;
  final int? delay;
  final String? delayFormatted;
  final bool noTime;
  final bool shrinkCondition;

  @override
  Widget build(BuildContext context) {
    if (shrinkCondition) return const SizedBox.shrink();

    final delay = this.delay;
    final date = formatDateTime(context, datetime, hasTime: false);
    final time = formatDateTime(context, datetime, hasTime: true, timeOnly: true).trim();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(date),
        if (!noTime)
          Row(
            children: [
              Text(time),
              if (delay != null && delayFormatted != null && delay != 0)
                Text(
                  ' ($delayFormatted)',
                  style: TextStyle(
                    color: delay > 0 ? Colors.red : Colors.green,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _OperatorLogoWithCount extends StatelessWidget {
  const _OperatorLogoWithCount({required this.image, required this.count});

  final Widget image;
  final int count;

  static const double _size = 45;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Center(child: image),
          if (count > 1)
            Positioned(
              top: 2,
              right: 0,
              child: _Badge(text: count > 9 ? '9+' : '$count'),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
