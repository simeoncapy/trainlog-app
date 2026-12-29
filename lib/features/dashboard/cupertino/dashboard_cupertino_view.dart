import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show MaterialLocalizations, Theme, LinearProgressIndicator;
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/data/models/dashboard.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/dashboard/dashboard_controller.dart';
import 'package:trainlog_app/features/dashboard/dashboard_format.dart';
import 'package:trainlog_app/features/dashboard/dashboard_web_trip_page.dart';
import 'package:trainlog_app/features/dashboard/widgets/dashboard_section_anchors.dart';
import 'package:trainlog_app/features/trips/detail_sheet/show_trip_details_sheet.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_button.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/app_large_title.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/glass_pop_up_button.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/models/country_view.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_text_sizes.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/widgets/section_pill_bar.dart';

/// The dashboard on iOS, pushed over the shell without its navigation bar:
/// glass back and refresh buttons, the large title, the section chips, then
/// rounded cards and inset grouped lists under amber Space Grotesk titles
/// (pull to refresh).
class DashboardCupertinoView extends StatefulWidget {
  const DashboardCupertinoView({super.key});

  @override
  State<DashboardCupertinoView> createState() => _DashboardCupertinoViewState();
}

class _DashboardCupertinoViewState extends State<DashboardCupertinoView> {
  late final DashboardController _controller;
  late final DashboardSectionAnchors _anchors;
  int _liveFailuresShown = 0;

  @override
  void initState() {
    super.initState();
    _controller = context.read<DashboardController>();
    _anchors = DashboardSectionAnchors(_controller);
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _anchors.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (_controller.liveFailures > _liveFailuresShown) {
      _liveFailuresShown = _controller.liveFailures;
      AdaptiveInformationMessage.showInfo(
        DashboardFormat.of(context).loc.dashboardLiveFailed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);
    final media = MediaQuery.of(context);

    Widget section(DashboardSection s, List<Widget> children) => KeyedSubtree(
          key: _anchors.keyOf(s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        );

    return ColoredBox(
      color: CupertinoDynamicColor.resolve(
        CupertinoTheme.of(context).scaffoldBackgroundColor,
        context,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: media.padding.top),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                GlassIconButton(
                  icon: CupertinoIcons.chevron_back,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                GlassIconButton(
                  icon: CupertinoIcons.arrow_clockwise,
                  tooltip: f.loc.dashboardRefresh,
                  onPressed: c.refresh,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 16, 8),
            child: AppLargeTitle(f.loc.menuDashboardTitle),
          ),
          SectionPillBar<DashboardSection>(
            sections: DashboardSection.values,
            label: f.sectionLabel,
            selected: c.activeSection,
            onSelected: _anchors.scrollTo,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CustomScrollView(
              key: _anchors.viewportKey,
              controller: _anchors.scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                CupertinoSliverRefreshControl(onRefresh: c.refresh),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    media.padding.bottom + 32,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        section(DashboardSection.trips, const [
                          _TotalsCard(),
                          _CurrentTripCard(),
                          _TripsList(upcoming: true),
                          _TripsList(upcoming: false),
                        ]),
                        section(DashboardSection.friends, const [_FriendsList()]),
                        section(DashboardSection.summary, const [
                          _SummaryHeader(),
                          _YearCard(),
                        ]),
                        section(DashboardSection.ranking, const [_RankingCard()]),
                        section(DashboardSection.highlights, const [_Highlights()]),
                        section(DashboardSection.records, const [_Records()]),
                        section(DashboardSection.money, const [_MoneyCard()]),
                        section(DashboardSection.modes, const [_Modes()]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared pieces ──────────────────────────────────────────────────────

Color _secondary(BuildContext context) =>
    CupertinoColors.secondaryLabel.resolveFrom(context);

TextStyle _mono(BuildContext context, double size, {Color? color}) =>
    AppTheme.monoFont.copyWith(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color ?? CupertinoColors.label.resolveFrom(context),
      letterSpacing: 0,
    );

TextStyle _text(
  BuildContext context,
  double size, {
  Color? color,
  FontWeight? weight,
}) =>
    TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color ?? CupertinoColors.label.resolveFrom(context),
      letterSpacing: 0,
    );

/// A section title: Space Grotesk bold, amber, as written.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 28, 0, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTheme.displayFont.copyWith(
                fontSize: AppTextSizes.title3,
                color: AppColors.amber,
                letterSpacing: 0,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// A small grey title above a grouped list, inside a section.
class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text, {this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
        child: Text(
          text,
          style: _text(
            context,
            AppTextSizes.footnote,
            color: color ?? _secondary(context),
            weight: FontWeight.w600,
          ),
        ),
      );
}

/// The elevated rounded card (iOS 26 continuous corners).
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: ShapeDecoration(
          color: Theme.of(context).colorScheme.surface,
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppGroupedSection.radius),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      );
}

/// A block's spinner, its error with a retry, or its content.
class _BlockState<T> extends StatelessWidget {
  const _BlockState({
    required this.block,
    required this.id,
    required this.builder,
  });

  final DashboardBlock<T> block;
  final DashboardBlockId id;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final data = block.data;
    if (data != null) return builder(data);
    if (block.hasFailed) return _BlockError(id: id);
    return const _Card(
      child: SizedBox(
        height: 64,
        child: Center(child: CupertinoActivityIndicator()),
      ),
    );
  }
}

class _BlockError extends StatelessWidget {
  const _BlockError({required this.id});

  final DashboardBlockId id;

  @override
  Widget build(BuildContext context) {
    final f = DashboardFormat.of(context);
    return _Card(
      child: Row(
        children: [
          Icon(
            CupertinoIcons.exclamationmark_triangle,
            color: CupertinoColors.systemRed.resolveFrom(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              f.loc.dashboardLoadFailed,
              style: _text(context, AppTextSizes.subheadline),
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: const Size(44, 44),
            onPressed: () => context.read<DashboardController>().retry(id),
            child: Text(
              f.loc.dashboardRetry,
              style: _text(
                context,
                AppTextSizes.subheadline,
                color: AppColors.amber,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyText extends StatelessWidget {
  const _EmptyText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => _Card(
        child: Text(
          text,
          style: _text(context, AppTextSizes.subheadline, color: _secondary(context)),
        ),
      );
}

/// The round badge of a vehicle type, in its colour.
class _ModeBadge extends StatelessWidget {
  const _ModeBadge(this.type, {this.size = 32});

  final VehicleType type;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: DashboardFormat.colorOf(context, type),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: IconTheme(
          data: IconThemeData(color: CupertinoColors.white, size: size * 0.55),
          child: type.icon(),
        ),
      );
}

/// A bar of [value] (0 to 1) in [color].
class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 6,
          color: color,
          backgroundColor: color.withValues(alpha: 0.18),
        ),
      );
}

AppListTile _tripTile(
  BuildContext context, {
  required VehicleType type,
  required String title,
  required String subtitle,
  int? km,
  VoidCallback? onTap,
}) {
  final f = DashboardFormat.of(context);
  return AppListTile(
    leading: _ModeBadge(type),
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: subtitle.isEmpty
        ? null
        : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: km == null
        ? null
        : Text(f.km(km), style: _mono(context, AppTextSizes.footnote, color: _secondary(context))),
    onTap: onTap,
  );
}

Future<void> _openOwnTrip(BuildContext context, DashboardTrip trip) async {
  final id = trip.tripId;
  if (id == null) return;
  final controller = context.read<DashboardController>();
  final loc = DashboardFormat.of(context).loc;
  final local = await controller.localTrip(id);
  if (!context.mounted) return;
  if (local == null) {
    AdaptiveInformationMessage.showInfo(loc.dashboardTripNotSynced);
    return;
  }
  await showAdaptiveTripBottomSheet(context, trip: local);
}

void _openFriendTrip(BuildContext context, DashboardFriendTrip trip) {
  final id = trip.tripId;
  if (id == null) return;
  Navigator.of(context).push(
    CupertinoPageRoute<void>(builder: (_) => DashboardWebTripPage(tripId: id)),
  );
}

// ─── Trips ──────────────────────────────────────────────────────────────

class _TotalsCard extends StatelessWidget {
  const _TotalsCard();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);
    if (c.totals.data == null && c.totals.hasFailed) {
      return const _BlockError(id: DashboardBlockId.totals);
    }
    final t = c.totals.data;

    Widget figure(int? value, String caption) => Expanded(
          child: Padding(
            // The end padding keeps two figures apart when a long one
            // (13,615 km) is scaled down to its column.
            padding: const EdgeInsetsDirectional.only(
              top: 8,
              bottom: 8,
              end: 8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value == null ? '—' : f.number(value),
                    style: _mono(context, AppTextSizes.largeTitle),
                  ),
                ),
                Text(
                  caption,
                  style: _text(context, AppTextSizes.footnote, color: _secondary(context)),
                ),
              ],
            ),
          ),
        );

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            f.loc.dashboardAllTime,
            style: _text(
              context,
              AppTextSizes.footnote,
              color: AppColors.amber,
              weight: FontWeight.w700,
            ),
          ),
          Row(
            children: [
              figure(t?.trips, f.loc.dashboardTotalTrips),
              figure(t?.km, f.loc.dashboardTotalKm),
            ],
          ),
          Row(
            children: [
              figure(t?.countries, f.loc.dashboardTotalCountries),
              figure(t?.hours, f.loc.dashboardTotalHours),
            ],
          ),
        ],
      ),
    );
  }
}

class _CurrentTripCard extends StatelessWidget {
  const _CurrentTripCard();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final trip = c.currentTrip.data;
    if (trip == null) return const SizedBox.shrink();
    final f = DashboardFormat.of(context);
    final colour = DashboardFormat.colorOf(context, trip.type);
    final progress = trip.progressAt(c.now);
    final delay = f.delay(trip);
    final meta = f.operatorAndLine(trip);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(f.loc.dashboardOnTheWay),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _ModeBadge(trip.type, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.route(trip.origin, trip.destination),
                          style: _text(context, AppTextSizes.body, weight: FontWeight.w600),
                        ),
                        if (meta.isNotEmpty)
                          Text(
                            meta,
                            style: _text(
                              context,
                              AppTextSizes.footnote,
                              color: _secondary(context),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    f.percent(progress),
                    style: _mono(context, AppTextSizes.title3, color: colour),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _Bar(value: progress, color: colour),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(f.time(trip.actualStart), style: _mono(context, AppTextSizes.subheadline)),
                  Expanded(
                    child: Text(
                      delay?.text ?? f.loc.dashboardOnTime,
                      textAlign: TextAlign.center,
                      style: _text(
                        context,
                        AppTextSizes.footnote,
                        weight: FontWeight.w600,
                        color: delay == null
                            ? _secondary(context)
                            : (delay.late
                                ? CupertinoColors.systemRed.resolveFrom(context)
                                : CupertinoColors.systemGreen.resolveFrom(context)),
                      ),
                    ),
                  ),
                  Text(f.time(trip.actualEnd), style: _mono(context, AppTextSizes.subheadline)),
                ],
              ),
              if (trip.stops.isNotEmpty || c.liveAvailable) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (trip.stops.isNotEmpty)
                      AdaptiveButton.build(
                        context: context,
                        onPressed: c.toggleStops,
                        size: AdaptiveButton.small,
                        type: AdaptiveButtonType.secondary,
                        icon: c.stopsExpanded
                            ? CupertinoIcons.chevron_up
                            : CupertinoIcons.chevron_down,
                        label: Text(
                          c.stopsExpanded
                              ? f.loc.dashboardHideStops
                              : f.loc.dashboardShowStops(trip.stops.length),
                        ),
                      ),
                    if (c.liveAvailable)
                      AdaptiveButton.build(
                        context: context,
                        onPressed: c.liveRefreshing ? null : c.refreshLive,
                        size: AdaptiveButton.small,
                        type: AdaptiveButtonType.secondary,
                        icon: CupertinoIcons.dot_radiowaves_left_right,
                        label: Text(f.loc.dashboardLiveDelays),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (c.stopsExpanded && trip.stops.isNotEmpty) ...[
          const SizedBox(height: 12),
          AppGroupedSection(
            children: [
              for (final stop in trip.stops)
                AppListTile(
                  boldTitle: false,
                  title: Text(stop.name),
                  trailing: Text(
                    f.time(stop.time),
                    style: _mono(
                      context,
                      AppTextSizes.subheadline,
                      color: stop.live ? colour : _secondary(context),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TripsList extends StatelessWidget {
  const _TripsList({required this.upcoming});

  final bool upcoming;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(upcoming ? f.loc.dashboardUpcoming : f.loc.dashboardRecent),
        _BlockState<DashboardTrips>(
          block: c.trips,
          id: DashboardBlockId.trips,
          builder: (data) {
            final list = upcoming ? data.upcoming : data.recent;
            if (list.isEmpty) {
              return _EmptyText(
                upcoming ? f.loc.dashboardNoUpcoming : f.loc.dashboardNoRecent,
              );
            }
            final expanded = upcoming ? c.upcomingExpanded : c.recentExpanded;
            final shown = expanded ? list : list.take(data.shown).toList();
            final more = list.length - data.shown;
            return AppGroupedSection(
              dividerIndent: 60,
              children: [
                for (final t in shown)
                  _tripTile(
                    context,
                    type: t.type,
                    title: f.route(t.origin, t.destination),
                    subtitle: f.tripLine(t.start, t.operator),
                    km: t.km,
                    onTap: () => _openOwnTrip(context, t),
                  ),
                if (more > 0)
                  AppListTile(
                    boldTitle: false,
                    title: Text(
                      expanded ? f.loc.dashboardShowLess : f.loc.dashboardShowMore(more),
                      style: const TextStyle(color: AppColors.amber),
                    ),
                    onTap: upcoming ? c.toggleUpcoming : c.toggleRecent,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ─── Friends ────────────────────────────────────────────────────────────

class _FriendsList extends StatelessWidget {
  const _FriendsList();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);

    List<Widget> group(String title, List<DashboardFriendTrip> trips, {Color? color}) => [
          _GroupTitle(title, color: color),
          AppGroupedSection(
            dividerIndent: 60,
            children: [
              for (final t in trips)
                _tripTile(
                  context,
                  type: t.type,
                  title: f.route(t.origin, t.destination),
                  subtitle: [t.username, f.tripLine(t.start, t.operator)]
                      .where((s) => s.isNotEmpty)
                      .join(' · '),
                  km: t.km,
                  onTap: () => _openFriendTrip(context, t),
                ),
            ],
          ),
        ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(f.loc.dashboardSectionFriends),
        _BlockState<DashboardFriends>(
          block: c.friends,
          id: DashboardBlockId.friends,
          builder: (data) {
            if (!data.hasFriends) return _EmptyText(f.loc.dashboardNoFriends);
            if (data.isEmpty) return _EmptyText(f.loc.dashboardFriendsNoTrips);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (data.current.isNotEmpty)
                  ...group(
                    f.loc.dashboardFriendsOnTheirWay(data.current.length),
                    data.current,
                    color: CupertinoColors.systemGreen.resolveFrom(context),
                  ),
                if (data.upcoming.isNotEmpty)
                  ...group(f.loc.dashboardUpcoming, data.upcoming),
                if (data.recent.isNotEmpty)
                  ...group(f.loc.dashboardRecent, data.recent),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ─── Summary ────────────────────────────────────────────────────────────

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);
    return GlassPopUpButton<int?>(
      semanticLabel: f.loc.dashboardPeriod,
      choices: [
        for (final year in c.yearChoices)
          GlassMenuChoice<int?>(
            value: year,
            label: f.yearLabel(year),
            dividerBefore: year == null,
          ),
      ],
      selected: c.selectedYear,
      onChanged: c.selectYear,
      maxWidthFactor: 0.5,
      builder: (context, button, open) =>
          _SectionTitle(f.loc.dashboardSectionSummary, trailing: button),
    );
  }
}

class _YearCard extends StatelessWidget {
  const _YearCard();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);

    Widget stat(String value, String caption, {int? change}) {
      final changeText = f.change(change);
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: _mono(context, AppTextSizes.title3)),
            ),
            Text(
              caption,
              style: _text(context, AppTextSizes.footnote, color: _secondary(context)),
            ),
            if (changeText != null)
              Text(
                changeText,
                style: _mono(
                  context,
                  AppTextSizes.caption,
                  color: change! >= 0
                      ? CupertinoColors.systemGreen.resolveFrom(context)
                      : CupertinoColors.systemRed.resolveFrom(context),
                ),
              ),
          ],
        ),
      );
    }

    Widget title(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            text,
            style: _text(context, AppTextSizes.body, weight: FontWeight.w600),
          ),
        );

    if (c.isAllTime) {
      return _BlockState<DashboardTotals>(
        block: c.totals,
        id: DashboardBlockId.totals,
        builder: (t) => _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title(f.yearCardTitle(null, c.currentYear)),
              Row(
                children: [
                  stat(f.number(t.trips), f.loc.dashboardTotalTrips),
                  stat(f.number(t.km), f.loc.dashboardTotalKm),
                  stat(f.number(t.hours), f.loc.dashboardTotalHours),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return _BlockState<DashboardYear>(
      block: c.year,
      id: DashboardBlockId.year,
      builder: (y) {
        final hasChange = y.tripsChange != null || y.kmChange != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title(f.yearCardTitle(c.selectedYear, c.currentYear)),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      stat(f.number(y.totalTrips), f.loc.dashboardTotalTrips,
                          change: y.tripsChange),
                      stat(f.number(y.totalKm), f.loc.dashboardTotalKm,
                          change: y.kmChange),
                      stat(f.number(y.hours), f.loc.dashboardTotalHours),
                    ],
                  ),
                  if (hasChange)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        f.loc.dashboardVsLastYear,
                        style: _text(
                          context,
                          AppTextSizes.caption,
                          color: _secondary(context),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (y.busiestMonth case final busiest?) ...[
              const SizedBox(height: 12),
              AppGroupedSection(
                children: [
                  AppListTile.form(
                    title: f.loc.dashboardBusiestMonth,
                    trailing: Text(
                      f.loc.dashboardMonthTrips(
                        f.month(busiest.month),
                        busiest.trips,
                      ),
                      style: _text(
                        context,
                        AppTextSizes.body,
                        color: _secondary(context),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

// ─── Ranking ────────────────────────────────────────────────────────────

class _RankingCard extends StatelessWidget {
  const _RankingCard();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);

    Widget rankRow(String label, int rank, int total) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(label, style: _text(context, AppTextSizes.subheadline)),
                  ),
                  Text(f.rank(rank), style: _mono(context, AppTextSizes.title3)),
                  const SizedBox(width: 4),
                  Text(
                    f.outOf(total),
                    style: _mono(context, AppTextSizes.footnote, color: _secondary(context)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _Bar(value: DashboardFormat.rankShare(rank, total), color: AppColors.amber),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(f.loc.dashboardSectionRanking),
        _BlockState<DashboardLeaderboard>(
          block: c.leaderboard,
          id: DashboardBlockId.leaderboard,
          builder: (board) {
            if (board.isEmpty) return _EmptyText(f.loc.dashboardNoRanking);
            final rank = c.rank;
            final percentile = c.isAllTime ? null : c.year.data?.percentile;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: FilterCapsule.height,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: c.rankTypes.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final type = c.rankTypes[i];
                      return FilterCapsule(
                        label: type == null ? f.loc.dashboardRankAll : type.label(context),
                        selected: type == c.rankType,
                        selectedColor:
                            type == null ? null : DashboardFormat.colorOf(context, type),
                        onTap: () => c.selectRankType(type),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (rank != null) ...[
                        rankRow(f.loc.dashboardRankByKm, rank.kmRank, rank.total),
                        rankRow(f.loc.dashboardRankByTrips, rank.tripsRank, rank.total),
                      ],
                      if (percentile != null && c.rankType == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            f.loc.dashboardPercentile(
                              percentile.topKmPercent,
                              f.number(percentile.totalUsers),
                            ),
                            style: _text(
                              context,
                              AppTextSizes.footnote,
                              color: _secondary(context),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ─── Highlights, records, money, modes ──────────────────────────────────

class _ScopeBlock extends StatelessWidget {
  const _ScopeBlock({required this.title, required this.builder});

  final String title;
  final Widget Function(DashboardScopeStats stats) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(title),
        _BlockState<DashboardYear>(
          block: c.year,
          id: DashboardBlockId.year,
          builder: (_) => builder(c.scopeStats!),
        ),
      ],
    );
  }
}

class _Highlights extends StatelessWidget {
  const _Highlights();

  @override
  Widget build(BuildContext context) {
    final f = DashboardFormat.of(context);

    List<Widget> group(String title, List<(String, String)> rows) => [
          _GroupTitle(title),
          AppGroupedSection(
            dividerIndent: 44,
            children: [
              for (final (i, (name, value)) in rows.indexed)
                AppListTile(
                  boldTitle: false,
                  leading: SizedBox(
                    width: 16,
                    child: Text(
                      '${i + 1}',
                      style: _mono(context, AppTextSizes.subheadline, color: AppColors.amber),
                    ),
                  ),
                  title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Text(
                    value,
                    style: _text(context, AppTextSizes.subheadline, color: _secondary(context)),
                  ),
                ),
            ],
          ),
        ];

    return _ScopeBlock(
      title: f.loc.dashboardSectionHighlights,
      builder: (s) {
        if (!s.hasHighlights) return _EmptyText(f.loc.dashboardNoHighlights);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s.topOperators.isNotEmpty)
              ...group(f.loc.dashboardTopOperators, [
                for (final o in s.topOperators)
                  (o.name, f.loc.dashboardTripCount(o.count)),
              ]),
            if (s.topRoutes.isNotEmpty)
              ...group(f.loc.dashboardTopRoutes, [
                for (final r in s.topRoutes)
                  (r.name, f.loc.dashboardTripCount(r.count)),
              ]),
            if (s.topCountries.isNotEmpty)
              ...group(f.loc.dashboardTopCountries, [
                for (final country in s.topCountries)
                  (
                    () {
                      final d = countryDetailOf(country.code, context);
                      return '${d.emoji} ${d.name}';
                    }(),
                    f.km(country.km),
                  ),
              ]),
          ],
        );
      },
    );
  }
}

class _Records extends StatelessWidget {
  const _Records();

  @override
  Widget build(BuildContext context) {
    final f = DashboardFormat.of(context);

    AppListTile record(IconData icon, String label, String value, String detail) =>
        AppListTile(
          leading: Icon(icon, color: AppColors.amber),
          title: Text(label),
          subtitle: detail.isEmpty
              ? null
              : Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Text(value, style: _mono(context, AppTextSizes.subheadline)),
        );

    return _ScopeBlock(
      title: f.loc.dashboardSectionRecords,
      builder: (s) {
        if (!s.hasRecords) return _EmptyText(f.loc.dashboardNoRecords);
        return AppGroupedSection(
          dividerIndent: 52,
          children: [
            if (s.longest case final longest?)
              record(
                CupertinoIcons.arrow_left_right,
                f.loc.dashboardLongestTrip,
                f.km(longest.km),
                f.route(longest.origin, longest.destination),
              ),
            if (s.fastest case final fastest?)
              record(
                CupertinoIcons.speedometer,
                f.loc.dashboardFastestTrip,
                f.loc.dashboardSpeed(f.number(fastest.speedKmh)),
                f.route(fastest.origin, fastest.destination),
              ),
            if (s.streak case final streak?)
              record(
                CupertinoIcons.flame,
                f.loc.dashboardLongestStreak,
                f.loc.dashboardDays(streak.days),
                f.streakDates(streak),
              ),
          ],
        );
      },
    );
  }
}

class _MoneyCard extends StatelessWidget {
  const _MoneyCard();

  @override
  Widget build(BuildContext context) {
    final f = DashboardFormat.of(context);

    return _ScopeBlock(
      title: f.loc.dashboardSectionMoney,
      builder: (s) {
        final money = s.money;
        if (money == null || money.isEmpty) return _EmptyText(f.loc.dashboardNoMoney);
        return _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                f.loc.dashboardMoneySpent,
                style: _text(context, AppTextSizes.footnote, color: _secondary(context)),
              ),
              Text(
                f.money(money.total, money.currency),
                style: _mono(context, AppTextSizes.largeTitle),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 12,
                  // Stretched: a ColoredBox without a child is as small as
                  // it is allowed to be, so the bar would not show.
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final e in money.byType.entries)
                        Expanded(
                          flex: (e.value / money.total * 1000).round().clamp(1, 1000),
                          child: ColoredBox(color: DashboardFormat.colorOf(context, e.key)),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  for (final e in money.byType.entries)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.circle_fill,
                          size: 10,
                          color: DashboardFormat.colorOf(context, e.key),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${e.key.label(context)} · ${f.money(e.value, money.currency)}',
                          style: _text(context, AppTextSizes.footnote),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Modes extends StatelessWidget {
  const _Modes();

  @override
  Widget build(BuildContext context) {
    final f = DashboardFormat.of(context);

    return _ScopeBlock(
      title: f.loc.dashboardSectionModes,
      builder: (s) {
        if (s.modes.isEmpty) return _EmptyText(f.loc.dashboardNoModes);
        final maxKm =
            s.modes.map((m) => m.km).fold<double>(0, (a, b) => a > b ? a : b);
        return AppGroupedSection(
          dividerIndent: 60,
          children: [
            for (final m in s.modes)
              AppListTile(
                leading: _ModeBadge(m.type),
                title: Row(
                  children: [
                    Expanded(child: Text(m.type.label(context))),
                    Text(
                      f.modeLine(m),
                      style: _text(
                        context,
                        AppTextSizes.footnote,
                        color: _secondary(context),
                      ),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _Bar(
                    value: maxKm <= 0 ? 0 : m.km / maxKm,
                    color: DashboardFormat.colorOf(context, m.type),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
