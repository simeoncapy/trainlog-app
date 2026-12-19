import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/time_moment.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/models/trips_filter.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/core/providers/polyline_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/features/trips/detail_sheet/cupertino/trip_actions_cupertino_view.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_actions_controller.dart';
import 'package:trainlog_app/features/trips/detail_sheet/trip_details_actions.dart';
import 'package:trainlog_app/features/trips/pending_trip_deletes_controller.dart';
import 'package:trainlog_app/features/trips/trips_list_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_progress_indicator.dart';
import 'package:trainlog_app/features/trips/detail_sheet/show_trip_details_sheet.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart' as date_utils;
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/utils/style_utils.dart';
import 'package:trainlog_app/ui/models/operator_logos.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';

const double _rowPadding = 16;
const double _tileSize = 36;
const double _tileGap = 12;
const double _separatorIndent = _rowPadding + _tileSize + _tileGap;
const double _headerHeight = 44;

/// Trips list, iOS: an inset grouped list with one group per month, as in
/// Wallet's transactions. The month names stay pinned at the top while their
/// trips scroll under them. A row swipes left for Delete and Edit, and
/// a long press opens its context menu (Edit, Duplicate, Share, Delete).
///
/// A full swipe deletes without asking, and can be undone for a few
/// seconds: the row goes at once, the server is asked only once the "Undo"
/// message is gone ([PendingTripDeletesController]).
class TripsListCupertino extends StatefulWidget {
  const TripsListCupertino({
    super.key,
    required this.repo,
    required this.filter,
    required this.timeMoment,
    required this.revision,
  });

  final TripsRepository repo;
  final TripsFilterResult? filter;
  final TimeMoment timeMoment;

  /// `TripsProvider.revision`: when it changes, the trips on screen are
  /// re-read in place.
  final int revision;

  @override
  State<TripsListCupertino> createState() => _TripsListCupertinoState();
}

class _TripsListCupertinoState extends State<TripsListCupertino>
    with WidgetsBindingObserver {
  late final PendingTripDeletesController _pendingDeletes;
  late TripsListController _list;
  final _scroll = ScrollController();

  TripsListController _newController() => TripsListController(
    repo: widget.repo,
    filter: widget.filter,
    timeMoment: widget.timeMoment,
    isHidden: _pendingDeletes.isHidden,
  )..load();

  @override
  void initState() {
    super.initState();
    // Read now: a deletion still waiting is sent when the list goes away,
    // when the providers can no longer be looked up.
    final trainlog = context.read<TrainlogProvider>();
    final trips = context.read<TripsProvider>();
    final polylines = context.read<PolylineProvider>();
    _pendingDeletes = PendingTripDeletesController(
      deleteTrip: (trip) async {
        final outcome = await TripActionsController(
          trip: trip,
          trainlog: trainlog,
          trips: trips,
          polylines: polylines,
        ).delete();
        return outcome == TripDeleteOutcome.deleted;
      },
      onFailed: _onDeleteFailed,
    );
    _list = _newController();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addObserver(this);
  }

  /// Leaving the app: there may be no later to delete in.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _pendingDeletes.flush();
      case AppLifecycleState.resumed:
      case AppLifecycleState.inactive:
        break;
    }
  }

  /// A full swipe: the row goes, with a few seconds to bring it back.
  void _deleteWithUndo(Trips trip) {
    _pendingDeletes.schedule(trip);
    if (!_pendingDeletes.canUndo(trip.uid)) return;
    AdaptiveInformationMessage.showUndo(
      context,
      AppLocalizations.of(context)!.tripDeletedMessage,
      icon: AdaptiveIcons.delete,
      duration: _pendingDeletes.delay,
      onUndo: () => _pendingDeletes.undo(trip.uid),
    );
  }

  void _onDeleteFailed(Trips trip) {
    if (!mounted) return;
    AdaptiveInformationMessage.showInfo(
      AppLocalizations.of(context)!.tripsDetailsDeleteFailed,
    );
  }

  @override
  void didUpdateWidget(TripsListCupertino old) {
    super.didUpdateWidget(old);
    if (old.repo != widget.repo ||
        old.filter != widget.filter ||
        old.timeMoment != widget.timeMoment) {
      _list.dispose();
      _list = _newController();
    } else if (old.revision != widget.revision) {
      _list.load(showLoader: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    _list.dispose();
    // Sends what is still waiting.
    _pendingDeletes.dispose();
    super.dispose();
  }

  void _onScroll() {
    final p = _scroll.position;
    if (p.pixels >= p.maxScrollExtent - 400) _list.loadMore();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_list, _pendingDeletes]),
      builder: (context, _) {
        if (_list.isLoading) {
          return const Center(child: AdaptiveProgressIndicator());
        }
        if (_list.loadFailed) {
          return Center(child: _LoadFailed(onRetry: _list.load));
        }
        if (_list.isEmpty) {
          return Center(
            child: Text(
              AppLocalizations.of(context)!.tripsEmptyList,
              style: TextStyle(
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
          );
        }
        // A short first page cannot be scrolled to its end: load on.
        if (_list.hasMore) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _scroll.hasClients) _onScroll();
          });
        }

        final bottom = MediaQuery.of(context).padding.bottom;
        return SwipeActionsScope(
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              for (final month in _list.months)
                SliverMainAxisGroup(
                  slivers: [
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _MonthHeader(month),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      sliver: SliverToBoxAdapter(
                        child: _MonthGroup(
                          month: month,
                          onFullSwipeDelete: _deleteWithUndo,
                        ),
                      ),
                    ),
                  ],
                ),
              if (_list.isLoadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CupertinoActivityIndicator()),
                  ),
                ),
              if (_list.loadMoreFailed)
                SliverToBoxAdapter(
                  child: _LoadFailed(onRetry: _list.retryLoadMore),
                ),
              SliverToBoxAdapter(child: SizedBox(height: bottom + 8)),
            ],
          ),
        );
      },
    );
  }
}

/// The trips (or the next ones) could not be read: says so, with a button
/// to try again.
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.tripsLoadFailed,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
          CupertinoButton(onPressed: onRetry, child: Text(l10n.tripsLoadRetry)),
        ],
      ),
    );
  }
}

/// The month's name, pinned above its group while it scrolls.
class _MonthHeader extends SliverPersistentHeaderDelegate {
  _MonthHeader(this.month);

  final TripsMonth month;

  @override
  double get minExtent => _headerHeight;

  @override
  double get maxExtent => _headerHeight;

  @override
  bool shouldRebuild(_MonthHeader old) =>
      old.month.year != month.year || old.month.month != month.month;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final l10n = AppLocalizations.of(context)!;
    final theme = CupertinoTheme.of(context);
    final String label;
    if (month.isUnknownDate) {
      label = l10n.tripCardDateUndefined;
    } else {
      final locale = Localizations.localeOf(context).toString();
      final raw = DateFormat.yMMMM(locale).format(month.date);
      // Month names are lower case in some languages (French): sentence
      // case, as the other section titles.
      label = raw[0].toUpperCase() + raw.substring(1);
    }
    return PinnedHeaderBackground(
      overlaps: overlaps,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_rowPadding + 4, 0, 16, 6),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Text(
            label,
            style: AppTheme.displayFont.copyWith(
              fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
              color: theme.primaryColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// One month's trips: an inset grouped section, one row per trip.
class _MonthGroup extends StatelessWidget {
  const _MonthGroup({required this.month, required this.onFullSwipeDelete});

  final TripsMonth month;
  final ValueChanged<Trips> onFullSwipeDelete;

  @override
  Widget build(BuildContext context) {
    return AppGroupedSection(
      // The hairlines start under the text, after the vehicle tile.
      dividerIndent: _separatorIndent,
      children: [
        for (final trip in month.trips)
          _TripRow(
            key: ValueKey(trip.uid),
            trip: trip,
            onFullSwipeDelete: () => onFullSwipeDelete(trip),
          ),
      ],
    );
  }
}

/// One trip: the vehicle tile, "Origin → Destination", times, duration and
/// distance under it; the day and the operator's logo on the trailing side.
/// Opens the trip's details sheet; swipes left for Delete (a full swipe
/// deletes without asking, [onFullSwipeDelete]) and Edit; a long press opens
/// Edit, Duplicate, Share, Delete.
class _TripRow extends StatelessWidget {
  const _TripRow({
    super.key,
    required this.trip,
    required this.onFullSwipeDelete,
  });

  final Trips trip;
  final VoidCallback onFullSwipeDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = tripActionCallbacks(context, trip, inSheet: false);
    void delete() =>
        actions.onDelete(() => confirmTripDeleteCupertino(context));
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final palette = MapColorPaletteHelper.getPalette(
      context.read<SettingsProvider>().mapColorPalette,
    );

    return AppListTile(
      onTap: () => showAdaptiveTripBottomSheet(context, trip: trip),
      leading: DecoratedBox(
        decoration: ShapeDecoration(
          color: palette[trip.type] ?? AppColors.amber,
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(9)),
          ),
        ),
        child: SizedBox.square(
          dimension: _tileSize,
          child: IconTheme(
            data: const IconThemeData(color: CupertinoColors.white, size: 20),
            child: trip.type.icon(),
          ),
        ),
      ),
      title: Text(
        '${trip.originStation} → ${trip.destinationStation}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: _Details(trip: trip),
      trailing: _Trailing(trip: trip, color: secondary),
      swipeActions: [
        SwipeAction(
          icon: AdaptiveIcons.delete,
          label: l10n.deleteButton,
          isDestructive: true,
          onPressed: delete,
          // A full swipe is deliberate: no confirmation, as in iOS Mail,
          // but a few seconds to undo it.
          onFullSwipe: onFullSwipeDelete,
        ),
        SwipeAction(
          icon: AdaptiveIcons.edit,
          label: l10n.tripsDetailsEditButton,
          color: CupertinoColors.systemGrey,
          onPressed: actions.onEdit,
        ),
      ],
      contextMenuActions: [
        AppContextMenuAction(
          label: l10n.tripsDetailsEditButton,
          icon: AdaptiveIcons.edit,
          onPressed: actions.onEdit,
        ),
        AppContextMenuAction(
          label: l10n.duplicateBtnLabel,
          icon: AdaptiveIcons.copy,
          onPressed: actions.onDuplicate,
        ),
        AppContextMenuAction(
          label: CupertinoLocalizations.of(context).shareButtonLabel,
          icon: AdaptiveIcons.share,
          onPressed: actions.onShare,
        ),
        AppContextMenuAction(
          label: l10n.deleteButton,
          icon: AdaptiveIcons.delete,
          isDestructive: true,
          onPressed: delete,
        ),
      ],
    );
  }
}

/// "TGV 6201 · 08:12 – 10:05 · 2:03 · 465 km", the delays in red or green.
class _Details extends StatelessWidget {
  const _Details({required this.trip});

  final Trips trip;

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final late = isDark ? AppColors.errorDark : AppColors.late;
    final early = isDark ? AppColors.successDark : AppColors.early;

    final parts = <List<InlineSpan>>[];
    if (trip.lineName.isNotEmpty) parts.add([TextSpan(text: trip.lineName)]);

    final showTimes = !trip.isUnknownPastFuture && !trip.isDateOnly;
    if (showTimes) {
      InlineSpan delay(int? minutes, String? text) =>
          minutes == null || minutes == 0 || text == null
          ? const TextSpan()
          : TextSpan(
              text: ' $text',
              style: TextStyle(color: minutes > 0 ? late : early),
            );
      String time(DateTime d) =>
          date_utils.formatDateTime(context, d, timeOnly: true);
      parts.add([
        TextSpan(text: time(trip.startDatetime)),
        delay(trip.departureDelayInMinutes, trip.departureDelayFormatted),
        const TextSpan(text: ' – '),
        TextSpan(text: time(trip.endDatetime)),
        delay(trip.arrivalDelayInMinutes, trip.arrivalDelayFormatted),
      ]);
    }
    if (!trip.isUnknownPastFuture && trip.duration != Duration.zero) {
      parts.add([TextSpan(text: trip.durationFormatted)]);
    }
    if (trip.tripLength > 0) {
      parts.add([TextSpan(text: '${(trip.tripLength / 1000).round()} km')]);
    }
    if (parts.isEmpty) return const SizedBox.shrink();

    return Text.rich(
      TextSpan(
        children: [
          for (int i = 0; i < parts.length; i++) ...[
            if (i > 0) const TextSpan(text: ' · '),
            ...parts[i],
          ],
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// The day ("Mon 24", "lun. 24") above the operator's logo.
class _Trailing extends StatelessWidget {
  const _Trailing({required this.trip, required this.color});

  final Trips trip;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final d = trip.startDatetime;
    final unknown = d.year == 0 || d.year == 9999 || trip.isUnknownPastFuture;
    final locale = Localizations.localeOf(context).toString();
    final operators = trip.operatorName
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!unknown)
          Text(
            // The month is in the section title: weekday and day only.
            locale.startsWith('ja')
                ? DateFormat('d日(E)', locale).format(d)
                : DateFormat('E d', locale).format(d),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: color),
          ),
        if (operators.isNotEmpty) ...[
          const SizedBox(height: 4),
          SizedBox(
            width: 40,
            height: 24,
            child: Align(
              alignment: Alignment.centerRight,
              child: withOperatorLogoBg(
                context,
                context.read<TrainlogProvider>().getOperatorImage(
                  operators.join('&&'),
                  maxWidth: 40,
                  maxHeight: 24,
                ),
                radius: 4,
                padding: const EdgeInsets.all(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
