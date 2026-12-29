import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/data/models/dashboard.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/dashboard/dashboard_controller.dart';
import 'package:trainlog_app/features/dashboard/dashboard_format.dart';
import 'package:trainlog_app/features/dashboard/dashboard_web_trip_page.dart';
import 'package:trainlog_app/features/dashboard/widgets/dashboard_section_anchors.dart';
import 'package:trainlog_app/features/trips/detail_sheet/show_trip_details_sheet.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/models/country_view.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/widgets/section_pill_bar.dart';
import 'package:trainlog_app/widgets/selector_pill.dart';
import 'package:trainlog_app/widgets/shimmer_box.dart';

/// The dashboard on Android, in the shell's page: the section pill bar, then
/// Material 3 cards in one list (pull to refresh). The all-time totals use
/// the ranking's "your position" card style (inverse surface, amber label,
/// Space Mono figures).
class DashboardMaterialView extends StatefulWidget {
  const DashboardMaterialView({super.key});

  @override
  State<DashboardMaterialView> createState() => _DashboardMaterialViewState();
}

class _DashboardMaterialViewState extends State<DashboardMaterialView> {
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

    Widget section(DashboardSection s, List<Widget> children) => KeyedSubtree(
          key: _anchors.keyOf(s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        SectionPillBar<DashboardSection>(
          sections: DashboardSection.values,
          label: f.sectionLabel,
          selected: c.activeSection,
          onSelected: _anchors.scrollTo,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: RefreshIndicator(
            onRefresh: c.refresh,
            child: SingleChildScrollView(
              key: _anchors.viewportKey,
              controller: _anchors.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                MediaQuery.of(context).padding.bottom + 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  section(DashboardSection.trips, [
                    const _TotalsCard(),
                    const _CurrentTripCard(),
                    _TripsCard(upcoming: true),
                    _TripsCard(upcoming: false),
                  ]),
                  section(DashboardSection.friends, const [_FriendsCard()]),
                  section(DashboardSection.summary, const [
                    _SummaryHeader(),
                    _YearCard(),
                  ]),
                  section(DashboardSection.ranking, const [_RankingCard()]),
                  section(DashboardSection.highlights, const [_HighlightsCard()]),
                  section(DashboardSection.records, const [_RecordsRow()]),
                  section(DashboardSection.money, const [_MoneyCard()]),
                  section(DashboardSection.modes, const [_ModesCard()]),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Shared pieces ──────────────────────────────────────────────────────

/// A section's upper-case label above its card.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The bordered surface card of the statistics page.
class _DashCard extends StatelessWidget {
  const _DashCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? cs.surface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: cs.outline.withValues(alpha: isDark ? 0.25 : 0.18),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }
}

/// A block's skeleton, its error with a retry, or its content.
class _BlockState<T> extends StatelessWidget {
  const _BlockState({
    required this.block,
    required this.id,
    required this.builder,
    this.skeletonHeight = 96,
  });

  final DashboardBlock<T> block;
  final DashboardBlockId id;
  final Widget Function(T data) builder;
  final double skeletonHeight;

  @override
  Widget build(BuildContext context) {
    final data = block.data;
    if (data != null) return builder(data);
    if (block.hasFailed) return _BlockError(id: id);
    return ShimmerBox(
      width: double.infinity,
      height: skeletonHeight,
      borderRadius: BorderRadius.circular(18),
    );
  }
}

class _BlockError extends StatelessWidget {
  const _BlockError({required this.id});

  final DashboardBlockId id;

  @override
  Widget build(BuildContext context) {
    final f = DashboardFormat.of(context);
    final theme = Theme.of(context);
    return _DashCard(
      child: Row(
        children: [
          Icon(Icons.cloud_off, color: theme.colorScheme.error),
          const SizedBox(width: 12),
          Expanded(child: Text(f.loc.dashboardLoadFailed)),
          TextButton(
            onPressed: () => context.read<DashboardController>().retry(id),
            child: Text(f.loc.dashboardRetry),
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// The round badge of a vehicle type, in its colour.
class _ModeBadge extends StatelessWidget {
  const _ModeBadge(this.type, {this.size = 36});

  final VehicleType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: DashboardFormat.colorOf(context, type),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: IconTheme(
        data: IconThemeData(color: Colors.white, size: size * 0.55),
        child: type.icon(),
      ),
    );
  }
}

/// A trip row: badge, route, date · time · operator, distance.
class _TripRow extends StatelessWidget {
  const _TripRow({
    required this.type,
    required this.title,
    required this.subtitle,
    this.km,
    this.onTap,
  });

  final VehicleType type;
  final String title;
  final String subtitle;
  final int? km;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final f = DashboardFormat.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            _ModeBadge(type),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (km != null) ...[
              const SizedBox(width: 8),
              Text(
                f.km(km!),
                style: AppTheme.monoFont.copyWith(
                  fontSize: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Opens one of the user's trips in its details sheet, when it is on the
/// phone.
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
    MaterialPageRoute<void>(builder: (_) => DashboardWebTripPage(tripId: id)),
  );
}

// ─── Trips ──────────────────────────────────────────────────────────────

class _TotalsCard extends StatelessWidget {
  const _TotalsCard();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);
    final cs = Theme.of(context).colorScheme;

    // Two figures a row, as on iOS: four in a row ran together once the
    // numbers were long (354 780 km beside 22 countries).
    Widget figure(String value, String caption) => Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: AppTheme.monoFont.copyWith(
                      color: cs.onInverseSurface,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  caption,
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onInverseSurface.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
        );

    final block = c.totals;
    if (block.data == null && block.hasFailed) {
      return const _BlockError(id: DashboardBlockId.totals);
    }
    final t = block.data;
    return Container(
      decoration: BoxDecoration(
        color: cs.inverseSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            f.loc.dashboardAllTime.toUpperCase(),
            style: const TextStyle(
              color: AppColors.amber,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              figure(t == null ? '—' : f.number(t.trips), f.loc.dashboardTotalTrips),
              figure(t == null ? '—' : f.number(t.km), f.loc.dashboardTotalKm),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              figure(
                t == null ? '—' : f.number(t.countries),
                f.loc.dashboardTotalCountries,
              ),
              figure(t == null ? '—' : f.number(t.hours), f.loc.dashboardTotalHours),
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final colour = DashboardFormat.colorOf(context, trip.type);
    final progress = trip.progressAt(c.now);
    final delay = f.delay(trip);
    final meta = f.operatorAndLine(trip);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: _DashCard(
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
                        f.loc.dashboardOnTheWay.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colour,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      Text(
                        f.route(trip.origin, trip.destination),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (meta.isNotEmpty)
                        Text(
                          meta,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  f.percent(progress),
                  style: AppTheme.monoFont.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colour,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                color: colour,
                backgroundColor: colour.withValues(alpha: 0.18),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(f.time(trip.actualStart), style: AppTheme.monoFont),
                Expanded(
                  child: Text(
                    delay?.text ?? f.loc.dashboardOnTime,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: delay == null
                          ? cs.onSurfaceVariant
                          : (delay.late ? AppColors.late : AppColors.early),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(f.time(trip.actualEnd), style: AppTheme.monoFont),
              ],
            ),
            if (trip.stops.isNotEmpty || c.liveAvailable) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (trip.stops.isNotEmpty)
                    TextButton.icon(
                      onPressed: c.toggleStops,
                      icon: Icon(
                        c.stopsExpanded ? Icons.expand_less : Icons.expand_more,
                      ),
                      label: Text(
                        c.stopsExpanded
                            ? f.loc.dashboardHideStops
                            : f.loc.dashboardShowStops(trip.stops.length),
                      ),
                    ),
                  if (c.liveAvailable)
                    OutlinedButton.icon(
                      onPressed: c.liveRefreshing ? null : c.refreshLive,
                      icon: c.liveRefreshing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sensors),
                      label: Text(f.loc.dashboardLiveDelays),
                    ),
                ],
              ),
            ],
            if (c.stopsExpanded)
              for (final stop in trip.stops)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: colour),
                      const SizedBox(width: 12),
                      Expanded(child: Text(stop.name)),
                      Text(
                        f.time(stop.time),
                        style: AppTheme.monoFont.copyWith(
                          fontSize: 13,
                          color: stop.live ? colour : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _TripsCard extends StatelessWidget {
  const _TripsCard({required this.upcoming});

  final bool upcoming;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(upcoming ? f.loc.dashboardUpcoming : f.loc.dashboardRecent),
        _BlockState<DashboardTrips>(
          block: c.trips,
          id: DashboardBlockId.trips,
          builder: (data) {
            final list = upcoming ? data.upcoming : data.recent;
            final expanded = upcoming ? c.upcomingExpanded : c.recentExpanded;
            final shown = expanded ? list : list.take(data.shown).toList();
            final more = list.length - data.shown;
            return _DashCard(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (list.isEmpty)
                    _EmptyText(
                      upcoming ? f.loc.dashboardNoUpcoming : f.loc.dashboardNoRecent,
                    ),
                  for (final t in shown)
                    _TripRow(
                      type: t.type,
                      title: f.route(t.origin, t.destination),
                      subtitle: f.tripLine(t.start, t.operator),
                      km: t.km,
                      onTap: () => _openOwnTrip(context, t),
                    ),
                  if (more > 0)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: upcoming ? c.toggleUpcoming : c.toggleRecent,
                        child: Text(
                          expanded
                              ? f.loc.dashboardShowLess
                              : f.loc.dashboardShowMore(more),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

// ─── Friends ────────────────────────────────────────────────────────────

class _FriendsCard extends StatelessWidget {
  const _FriendsCard();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);
    final theme = Theme.of(context);

    Widget group(String title, List<DashboardFriendTrip> trips, {Color? dot}) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 2),
              child: Row(
                children: [
                  if (dot != null) ...[
                    Icon(Icons.circle, size: 8, color: dot),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: dot ?? theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            for (final t in trips)
              _TripRow(
                type: t.type,
                title: f.route(t.origin, t.destination),
                subtitle: [t.username, f.tripLine(t.start, t.operator)]
                    .where((s) => s.isNotEmpty)
                    .join(' · '),
                km: t.km,
                onTap: () => _openFriendTrip(context, t),
              ),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(f.loc.dashboardSectionFriends),
        _BlockState<DashboardFriends>(
          block: c.friends,
          id: DashboardBlockId.friends,
          builder: (data) => _DashCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!data.hasFriends)
                  _EmptyText(f.loc.dashboardNoFriends)
                else if (data.isEmpty)
                  _EmptyText(f.loc.dashboardFriendsNoTrips),
                if (data.current.isNotEmpty)
                  group(
                    f.loc.dashboardFriendsOnTheirWay(data.current.length),
                    data.current,
                    dot: AppColors.successLight,
                  ),
                if (data.upcoming.isNotEmpty)
                  group(f.loc.dashboardUpcoming, data.upcoming),
                if (data.recent.isNotEmpty)
                  group(f.loc.dashboardRecent, data.recent),
              ],
            ),
          ),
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
    final choices = c.yearChoices;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(f.loc.dashboardSectionSummary),
        Semantics(
          label: f.loc.dashboardPeriod,
          child: SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: choices.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => SelectorPill(
                label: f.yearLabel(choices[i]),
                selected: choices[i] == c.selectedYear,
                onTap: () => c.selectYear(choices[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _YearCard extends StatelessWidget {
  const _YearCard();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final f = DashboardFormat.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    Widget stat(String value, String caption, {int? change}) {
      final changeText = f.change(change);
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: AppTheme.monoFont.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
            ),
            Text(caption, style: theme.textTheme.bodySmall),
            if (changeText != null)
              Text(
                changeText,
                style: AppTheme.monoFont.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: change! >= 0 ? AppColors.successLight : AppColors.errorLight,
                ),
              ),
          ],
        ),
      );
    }

    if (c.isAllTime) {
      return _BlockState<DashboardTotals>(
        block: c.totals,
        id: DashboardBlockId.totals,
        builder: (t) => _DashCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                f.yearCardTitle(null, c.currentYear),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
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
        return _DashCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                f.yearCardTitle(c.selectedYear, c.currentYear),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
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
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    f.loc.dashboardVsLastYear,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              if (y.busiestMonth case final busiest?) ...[
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(child: Text(f.loc.dashboardBusiestMonth)),
                    Text(
                      f.loc.dashboardMonthTrips(f.month(busiest.month), busiest.trips),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ],
          ),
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    Widget rankRow(String label, int rank, int total) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(child: Text(label)),
                  Text(
                    f.rank(rank),
                    style: AppTheme.monoFont.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    f.outOf(total),
                    style: AppTheme.monoFont.copyWith(
                      fontSize: 13,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: DashboardFormat.rankShare(rank, total),
                  minHeight: 6,
                  color: AppColors.amber,
                  backgroundColor: AppColors.amber.withValues(alpha: 0.18),
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(f.loc.dashboardSectionRanking),
        _BlockState<DashboardLeaderboard>(
          block: c.leaderboard,
          id: DashboardBlockId.leaderboard,
          builder: (board) {
            final rank = c.rank;
            final percentile = c.isAllTime ? null : c.year.data?.percentile;
            return _DashCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (board.isEmpty)
                    _EmptyText(f.loc.dashboardNoRanking)
                  else ...[
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: c.rankTypes.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final type = c.rankTypes[i];
                          return SelectorPill(
                            label: type == null
                                ? f.loc.dashboardRankAll
                                : type.label(context),
                            icon: type?.icon(),
                            accentColor: type == null
                                ? null
                                : DashboardFormat.colorOf(context, type),
                            selected: type == c.rankType,
                            onTap: () => c.selectRankType(type),
                          );
                        },
                      ),
                    ),
                    if (rank != null) ...[
                      rankRow(f.loc.dashboardRankByKm, rank.kmRank, rank.total),
                      rankRow(f.loc.dashboardRankByTrips, rank.tripsRank, rank.total),
                    ],
                  ],
                  if (percentile != null && c.rankType == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        f.loc.dashboardPercentile(
                          percentile.topKmPercent,
                          f.number(percentile.totalUsers),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

// ─── Highlights, records, money, modes ──────────────────────────────────

/// The year's summary, read for the blocks of the chosen period.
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
        _SectionLabel(title),
        _BlockState<DashboardYear>(
          block: c.year,
          id: DashboardBlockId.year,
          builder: (_) => builder(c.scopeStats!),
        ),
      ],
    );
  }
}

class _HighlightsCard extends StatelessWidget {
  const _HighlightsCard();

  @override
  Widget build(BuildContext context) {
    final f = DashboardFormat.of(context);
    final theme = Theme.of(context);

    Widget group(String title, List<(String, String)> rows) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final (i, (name, value)) in rows.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${i + 1}',
                        style: AppTheme.monoFont.copyWith(
                          color: AppColors.amber,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Text(
                      value,
                      style: AppTheme.monoFont.copyWith(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );

    return _ScopeBlock(
      title: f.loc.dashboardSectionHighlights,
      builder: (s) => _DashCard(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!s.hasHighlights) _EmptyText(f.loc.dashboardNoHighlights),
            if (s.topOperators.isNotEmpty)
              group(f.loc.dashboardTopOperators, [
                for (final o in s.topOperators)
                  (o.name, f.loc.dashboardTripCount(o.count)),
              ]),
            if (s.topRoutes.isNotEmpty)
              group(f.loc.dashboardTopRoutes, [
                for (final r in s.topRoutes)
                  (r.name, f.loc.dashboardTripCount(r.count)),
              ]),
            if (s.topCountries.isNotEmpty)
              group(f.loc.dashboardTopCountries, [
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
        ),
      ),
    );
  }
}

class _RecordsRow extends StatelessWidget {
  const _RecordsRow();

  @override
  Widget build(BuildContext context) {
    final f = DashboardFormat.of(context);
    final theme = Theme.of(context);

    Widget record(IconData icon, String label, String value, String detail) =>
        Expanded(
          child: _DashCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: AppColors.amber),
                const SizedBox(height: 6),
                Text(label, style: theme.textTheme.bodySmall),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: AppTheme.monoFont.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );

    return _ScopeBlock(
      title: f.loc.dashboardSectionRecords,
      builder: (s) {
        if (!s.hasRecords) {
          return _DashCard(child: _EmptyText(f.loc.dashboardNoRecords));
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              record(
                Icons.straighten,
                f.loc.dashboardLongestTrip,
                s.longest == null ? '—' : f.km(s.longest!.km),
                s.longest == null
                    ? ''
                    : f.route(s.longest!.origin, s.longest!.destination),
              ),
              const SizedBox(width: 8),
              record(
                Icons.speed,
                f.loc.dashboardFastestTrip,
                s.fastest == null
                    ? '—'
                    : f.loc.dashboardSpeed(f.number(s.fastest!.speedKmh)),
                s.fastest == null
                    ? ''
                    : f.route(s.fastest!.origin, s.fastest!.destination),
              ),
              const SizedBox(width: 8),
              record(
                Icons.local_fire_department,
                f.loc.dashboardLongestStreak,
                s.streak == null ? '—' : f.loc.dashboardDays(s.streak!.days),
                s.streak == null ? '' : f.streakDates(s.streak!),
              ),
            ],
          ),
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
    final theme = Theme.of(context);

    return _ScopeBlock(
      title: f.loc.dashboardSectionMoney,
      builder: (s) {
        final money = s.money;
        if (money == null || money.isEmpty) {
          return _DashCard(child: _EmptyText(f.loc.dashboardNoMoney));
        }
        return _DashCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(f.loc.dashboardMoneySpent, style: theme.textTheme.bodySmall),
              Text(
                f.money(money.total, money.currency),
                style: AppTheme.monoFont.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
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
                        Icon(Icons.circle, size: 10, color: DashboardFormat.colorOf(context, e.key)),
                        const SizedBox(width: 6),
                        Text(
                          '${e.key.label(context)} · ${f.money(e.value, money.currency)}',
                          style: theme.textTheme.bodySmall,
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

class _ModesCard extends StatelessWidget {
  const _ModesCard();

  @override
  Widget build(BuildContext context) {
    final f = DashboardFormat.of(context);
    final theme = Theme.of(context);

    return _ScopeBlock(
      title: f.loc.dashboardSectionModes,
      builder: (s) {
        if (s.modes.isEmpty) {
          return _DashCard(child: _EmptyText(f.loc.dashboardNoModes));
        }
        final maxKm = s.modes.map((m) => m.km).fold<double>(0, (a, b) => a > b ? a : b);
        return _DashCard(
          child: Column(
            children: [
              for (final m in s.modes)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      _ModeBadge(m.type, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    m.type.label(context),
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Text(
                                  f.modeLine(m),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: maxKm <= 0 ? 0 : m.km / maxKm,
                                minHeight: 6,
                                color: DashboardFormat.colorOf(context, m.type),
                                backgroundColor: DashboardFormat.colorOf(context, m.type)
                                    .withValues(alpha: 0.15),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
