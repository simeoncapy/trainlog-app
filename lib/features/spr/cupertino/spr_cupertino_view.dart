import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/pre_record_model.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';
import 'package:trainlog_app/features/spr/cupertino/spr_vehicle_tile.dart';
import 'package:trainlog_app/features/spr/widgets/spr_page_actions.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/glass_info_popover.dart';
import 'package:trainlog_app/ui/cupertino/glass_menu_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/widgets/shimmer_box.dart';

const double _rowPadding = 16;
const double _separatorIndent = _rowPadding + SprVehicleTile.size + 12;
const double _dayHeaderHeight = 44;

/// The glass bar's height: the buttons and the bar's padding around them.
const double _barPadding = 6;
const double _barHeight = GlassPrimaryButton.height + 2 * _barPadding;

/// Room kept for the hint above the bar (one line and its gap).
const double _hintHeight = 44;

/// Geolog page (Smart Prerecorder), iOS: its own header (glass back button,
/// ⓘ and ↕ in a glass capsule, large title), the Geologs in an inset
/// grouped list with one group per day under pinned day titles, and a
/// floating glass bar: "Record", or once Geologs are selected "Delete (n)"
/// and "Create trip", under a pill telling what the selection makes.
///
/// A tap selects a Geolog (departure first, then arrival); a swipe left
/// deletes it or opens its note, as does a long press.
class SprCupertinoView extends StatelessWidget {
  const SprCupertinoView({super.key, required this.actions});

  final SprPageActions actions;

  @override
  Widget build(BuildContext context) {
    final prerecords = context.watch<PreRecordProvider>();
    final media = MediaQuery.of(context);
    final background = CupertinoDynamicColor.resolve(
      CupertinoTheme.of(context).scaffoldBackgroundColor,
      context,
    );
    final hint = actions.selectionHint;
    final barBottom = media.padding.bottom + 8;
    final listBottom =
        barBottom + _barHeight + (hint == null ? 0 : _hintHeight) + 16;

    return ColoredBox(
      color: background,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: media.padding.top),
              _Header(actions: actions),
              Expanded(
                child: prerecords.records.isEmpty
                    ? Padding(
                        padding: EdgeInsets.only(bottom: listBottom),
                        child: const _EmptyState(),
                      )
                    : _GeologList(
                        actions: actions,
                        bottomPadding: listBottom,
                      ),
              ),
            ],
          ),
          // The list fades out under the bar, as under the tab bar.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: barBottom + _barHeight + 16,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      background.withValues(alpha: 0),
                      background.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: barBottom,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hint != null) ...[
                  _HintPill(hint: hint),
                  const SizedBox(height: 8),
                ],
                _BottomBar(actions: actions),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Back on the left; ⓘ (how it works), the red bin (delete all) and ↕
/// (order) in one glass capsule on the right; the page's large title under them.
class _Header extends StatelessWidget {
  const _Header({required this.actions});

  final SprPageActions actions;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final prerecords = context.read<PreRecordProvider>();
    final ascending = context.select<PreRecordProvider, bool>(
      (p) => p.ascending,
    );
    final label = CupertinoColors.label.resolveFrom(context);
    final deleteAll = actions.deleteAll;
    final hasRecords = context.select<PreRecordProvider, bool>(
      (p) => p.records.isNotEmpty,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Row(
            children: [
              GlassIconButton(
                icon: CupertinoIcons.chevron_back,
                shadow: false,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const Spacer(),
              GlassButtonGroup(
                children: [
                  GlassInfoButton(
                    semanticLabel: loc.prerecorderExplanationTitle,
                    icon: CupertinoIcons.info,
                    iconColor: label,
                    iconSize: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    width: 300,
                    maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                    child: const _Explanation(),
                  ),
                  if (deleteAll != null)
                    GlassGroupItem(
                      icon: AdaptiveIcons.delete,
                      color: CupertinoColors.systemRed.resolveFrom(context),
                      semanticLabel: loc.deleteAll,
                      onPressed: hasRecords ? deleteAll : null,
                    ),
                  GlassMenuGroupItem(
                    icon: CupertinoIcons.arrow_up_arrow_down,
                    semanticLabel: loc.rankingSortMenu,
                    sections: [
                      AppMenuSection(
                        entries: [
                          AppMenuEntry(
                            label: loc.prerecorderSortNewestFirst,
                            checked: !ascending,
                            onTap: () {
                              if (prerecords.ascending) {
                                prerecords.toggleSortOrder();
                              }
                            },
                          ),
                          AppMenuEntry(
                            label: loc.prerecorderSortOldestFirst,
                            checked: ascending,
                            onTap: () {
                              if (!prerecords.ascending) {
                                prerecords.toggleSortOrder();
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 16, 6),
          child: Text(
            loc.menuSmartPrerecorderTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CupertinoTheme.of(context).textTheme.navLargeTitleTextStyle,
          ),
        ),
      ],
    );
  }
}

/// How the Geologs work, in the ⓘ popover.
class _Explanation extends StatelessWidget {
  const _Explanation();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: CupertinoColors.label.resolveFrom(context),
      letterSpacing: 0,
    );
    return DefaultTextStyle.merge(
      style: style,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.prerecorderExplanationTitle,
            style: AppTheme.displayFont.copyWith(
              fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
              color: CupertinoTheme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(loc.prerecorderExplanation),
          const SizedBox(height: 8),
          Text(loc.prerecorderExplanationStation),
          const SizedBox(height: 8),
          Text(loc.prerecorderExplanationDelete),
          const SizedBox(height: 8),
          Text(
            loc.prerecorderExplanationPrivacy,
            style: TextStyle(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// One day's Geologs.
typedef _Day = ({DateTime day, List<PreRecordModel> records});

/// [records] (already in the chosen order) cut into days, by the time each
/// Geolog stands for.
List<_Day> _byDay(List<PreRecordModel> records) {
  final days = <_Day>[];
  for (final r in records) {
    final t = r.effectiveDateTime;
    final day = DateTime(t.year, t.month, t.day);
    if (days.isEmpty || days.last.day != day) {
      days.add((day: day, records: [r]));
    } else {
      days.last.records.add(r);
    }
  }
  return days;
}

class _GeologList extends StatelessWidget {
  const _GeologList({required this.actions, required this.bottomPadding});

  final SprPageActions actions;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final prerecords = context.watch<PreRecordProvider>();
    return SwipeActionsScope(
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          for (final day in _byDay(prerecords.records))
            SliverMainAxisGroup(
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _DayHeader(day.day),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: AppGroupedSection(
                      dividerIndent: _separatorIndent,
                      children: [
                        for (final record in day.records)
                          _GeologRow(
                            key: ValueKey(record.id),
                            record: record,
                            actions: actions,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          SliverToBoxAdapter(child: SizedBox(height: bottomPadding)),
        ],
      ),
    );
  }
}

/// "Today", "Yesterday", or the weekday and date, pinned above its group.
class _DayHeader extends SliverPersistentHeaderDelegate {
  _DayHeader(this.day);

  final DateTime day;

  @override
  double get minExtent => _dayHeaderHeight;

  @override
  double get maxExtent => _dayHeaderHeight;

  @override
  bool shouldRebuild(_DayHeader old) => old.day != day;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return PinnedHeaderBackground(
      overlaps: overlaps,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_rowPadding + 4, 0, 16, 6),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Text(
            sprDayLabel(context, day),
            style: AppTheme.displayFont.copyWith(
              fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
              color: CupertinoTheme.of(context).primaryColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// The title of [day]'s group: "Today", "Yesterday", or the weekday and
/// date ("Saturday 28 November"; with the year when it is not this year),
/// in sentence case.
String sprDayLabel(BuildContext context, DateTime day, {DateTime? now}) {
  final loc = AppLocalizations.of(context)!;
  now ??= DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  if (day == today) return loc.prerecorderDayToday;
  if (day == DateTime(today.year, today.month, today.day - 1)) {
    return loc.prerecorderDayYesterday;
  }
  final locale = Localizations.localeOf(context).toString();
  final raw = day.year == now.year
      ? DateFormat.MMMMEEEEd(locale).format(day)
      : DateFormat.yMMMMEEEEd(locale).format(day);
  return raw[0].toUpperCase() + raw.substring(1);
}

/// One Geolog: its vehicle tile, the station, the time and the address;
/// the D / A badge when selected and the note button on the trailing side.
class _GeologRow extends StatelessWidget {
  const _GeologRow({super.key, required this.record, required this.actions});

  final PreRecordModel record;
  final SprPageActions actions;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final prerecords = context.read<PreRecordProvider>();
    final selectionIndex = context.select<PreRecordProvider, int>(
      (p) => p.selectionIndexOf(record.id),
    );
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final text = Theme.of(context).textTheme;
    final label = CupertinoColors.label.resolveFrom(context);
    final hasStation = record.stationName?.trim().isNotEmpty ?? false;
    final hasCoordinates = record.lat != null && record.long != null;
    final hasAddress = record.address?.trim().isNotEmpty ?? false;
    final deleteOne = actions.deleteOne;
    final noteLabel = record.hasNote
        ? loc.geologNoteEditButton
        : loc.geologNoteAddButton;

    final Widget leading;
    if (!record.loaded) {
      leading = const SizedBox.square(
        dimension: SprVehicleTile.size,
        child: CupertinoActivityIndicator(),
      );
    } else {
      leading = SprVehicleTile(type: record.type, unknown: !hasStation);
    }

    return AppListTile(
      background: selectionIndex < 0
          ? null
          : isDark
          ? Color.alphaBlend(AppColors.amber.withValues(alpha: 0.18), surface)
          : AppColors.amberSoft,
      // A Geolog still being recorded cannot be selected.
      onTap: !record.loaded
          ? null
          : () {
              HapticFeedback.selectionClick();
              prerecords.toggleSelection(record.id);
            },
      leading: leading,
      title: record.loaded
          ? Text(
              hasStation ? record.stationName! : loc.prerecorderUnknownStation,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : const Align(
              alignment: Alignment.centerLeft,
              child: ShimmerBox(width: 160, height: 16),
            ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatDateTime(context, record.effectiveDateTime, timeOnly: true),
            style: AppTheme.monoFont.copyWith(
              fontSize: text.bodySmall?.fontSize,
              fontWeight: FontWeight.w700,
              color: label,
            ),
          ),
          if (hasCoordinates)
            Text(
              hasAddress
                  ? record.address!
                  : '${record.lat!.toStringAsFixed(6)}, '
                        '${record.long!.toStringAsFixed(6)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selectionIndex == 0 || selectionIndex == 1)
            _SelectionBadge(departure: selectionIndex == 0),
          if (record.loaded) ...[
            const SizedBox(width: 8),
            _NoteButton(
              hasNote: record.hasNote,
              label: noteLabel,
              onPressed: () => actions.openNote(record),
            ),
          ],
        ],
      ),
      // No swipe while it is being recorded (the long press still deletes
      // one left unfinished).
      swipeActions: [
        if (deleteOne != null && record.loaded)
          SwipeAction(
            icon: AdaptiveIcons.delete,
            label: loc.deleteButton,
            isDestructive: true,
            onPressed: () => deleteOne(record),
            // A full swipe is deliberate: no confirmation, as in iOS Mail.
            onFullSwipe: () => deleteOne(record, confirm: false),
          ),
        if (record.loaded)
          SwipeAction(
            icon: AdaptiveIcons.note,
            label: loc.prerecorderNoteAction,
            color: AppColors.amber,
            onPressed: () => actions.openNote(record),
          ),
      ],
      contextMenuActions: [
        if (record.loaded)
          AppContextMenuAction(
            label: noteLabel,
            icon: AdaptiveIcons.note,
            onPressed: () => actions.openNote(record),
          ),
        if (deleteOne != null)
          AppContextMenuAction(
            label: loc.deleteButton,
            icon: AdaptiveIcons.delete,
            isDestructive: true,
            onPressed: () => deleteOne(record),
          ),
      ],
    );
  }
}

/// "D" (green) on the departure, "A" (red) on the arrival.
class _SelectionBadge extends StatelessWidget {
  const _SelectionBadge({required this.departure});

  final bool departure;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final color = departure
        ? (isDark ? AppColors.successDark : AppColors.successLight)
        : (isDark ? AppColors.errorDark : AppColors.errorLight);
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        departure ? loc.departureSingleCharacter : loc.arrivalSingleCharacter,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: CupertinoColors.white,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

/// Opens the Geolog's note: an outlined grey circle without a note, a solid
/// amber one with a note.
class _NoteButton extends StatelessWidget {
  const _NoteButton({
    required this.hasNote,
    required this.label,
    required this.onPressed,
  });

  final bool hasNote;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final grey = CupertinoColors.systemGrey2.resolveFrom(context);
    return Semantics(
      button: true,
      label: label,
      child: GlassPressable(
        key: ValueKey(hasNote ? 'geolog-note-edit' : 'geolog-note-add'),
        onPressed: onPressed,
        pressedScale: 1.12,
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hasNote ? AppColors.amber : null,
            border: hasNote ? null : Border.all(color: grey, width: 1.5),
          ),
          child: Icon(
            AdaptiveIcons.note,
            size: 17,
            color: hasNote
                ? AppColors.navy
                : CupertinoColors.secondaryLabel.resolveFrom(context),
          ),
        ),
      ),
    );
  }
}

/// What the selection makes, over the bar; red when it cannot make a trip.
class _HintPill extends StatelessWidget {
  const _HintPill({required this.hint});

  final SprSelectionHint hint;

  @override
  Widget build(BuildContext context) {
    final color = hint.isError
        ? CupertinoColors.systemRed.resolveFrom(context)
        : CupertinoColors.label.resolveFrom(context);
    return LiquidGlass(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        hint.text,
        key: const ValueKey('spr-selection-hint'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

/// "Record" alone, or "Delete (n)" (tinted red) and "Create trip" once
/// Geologs are selected, in a floating glass capsule; Record and Create
/// trip are glass with an amber icon and label, not solid amber.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.actions});

  final SprPageActions actions;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final selected = context.select<PreRecordProvider, int>(
      (p) => p.selectedIds.length,
    );
    return LiquidGlass(
      padding: const EdgeInsets.all(_barPadding),
      child: selected == 0
          ? GlassPrimaryButton(
              label: loc.prerecorderRecordButton,
              icon: CupertinoIcons.location_fill,
              // Glass, not solid amber (Siméon's choice for this bar).
              filled: false,
              onPressed: actions.record,
            )
          : Row(
              children: [
                Expanded(
                  child: GlassPrimaryButton(
                    label: '${loc.deleteButton} ($selected)',
                    icon: AdaptiveIcons.delete,
                    tint: CupertinoColors.systemRed.resolveFrom(context),
                    onPressed: actions.delete,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GlassPrimaryButton(
                    label: loc.prerecorderCreateTripButton,
                    icon: AdaptiveIcons.add,
                    filled: false,
                    onPressed: actions.isValidSelection
                        ? actions.createTrip
                        : null,
                  ),
                ),
              ],
            ),
    );
  }
}

/// No Geolog yet: what the page is for, above the Record bar.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CupertinoIcons.location_circle,
              size: 56,
              color: CupertinoColors.tertiaryLabel.resolveFrom(context),
            ),
            const SizedBox(height: 16),
            Text(
              loc.prerecorderEmptyTitle,
              textAlign: TextAlign.center,
              style: AppTheme.displayFont.copyWith(
                fontSize: text.titleLarge?.fontSize,
                color: CupertinoColors.label.resolveFrom(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              loc.prerecorderEmptyMessage,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
