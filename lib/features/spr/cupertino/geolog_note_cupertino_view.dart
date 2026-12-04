import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/spr/geolog_note_controller.dart';
import 'package:trainlog_app/features/spr/geolog_station_search_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/details_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/ticket_step_cupertino.dart';
import 'package:trainlog_app/ui/cupertino/glass_search_page.dart';
import 'package:trainlog_app/features/trips_edit_copy/cupertino/trip_form_rows_cupertino.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_section.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/cupertino/edit_trip_app_bar_cupertino.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/edit_trip_section_bar.dart';
import 'package:trainlog_app/features/trips_edit_copy/widgets/section_anchors.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/cupertino/glass_date_popover.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/number_formatter.dart';
import 'package:trainlog_app/utils/platform_utils.dart';
import 'package:trainlog_app/utils/signed_int_formatter.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';

const double _barPadding = 6;

/// The Geolog note page, iOS (Liquid Glass), laid out like the trip edit
/// page: the glass ✕, the note icon before the title and a red bin when
/// the Geolog has a note; the section chips; the station (searched in the
/// glass search among the stations around the Geolog), operators, date,
/// time and delay, details and ticket as inset groups; a floating glass bar
/// with Save.
class GeologNoteCupertinoView extends StatefulWidget {
  const GeologNoteCupertinoView({super.key});

  @override
  State<GeologNoteCupertinoView> createState() =>
      _GeologNoteCupertinoViewState();
}

class _GeologNoteCupertinoViewState extends State<GeologNoteCupertinoView>
    with SectionAnchors {
  @override
  List<EditTripSection> get anchorSections => EditTripSection.geologNote;

  late final GeologNoteController _controller = context
      .read<GeologNoteController>();

  /// The stations around the Geolog, nearest first, searched once; a failed
  /// search is not kept, so opening the search again retries it.
  Future<List<StationCandidate>>? _stations;

  void _closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  Future<List<StationCandidate>> _loadStations(double lat, double long) async {
    final trainlog = context.read<TrainlogProvider>();
    final radius = math.max(
      context.read<SettingsProvider>().sprRadius,
      GeologStationSearchPage.minimumRadiusMeters,
    );
    try {
      final stations = await trainlog.findStationsFromCoordinate(
        lat,
        long,
        distanceLimitMeters: radius,
      );
      return stations..sort((a, b) => a.$4.compareTo(b.$4));
    } catch (e) {
      debugPrint('GeologNoteCupertinoView: station search failed: $e');
      _stations = null;
      return const [];
    }
  }

  Future<void> _searchStation() async {
    final record = _controller.record;
    final lat = record.lat;
    final long = record.long;
    if (lat == null || long == null) return;
    _closeKeyboard();

    final loc = AppLocalizations.of(context)!;
    final palette = MapColorPaletteHelper.getPalette(
      context.read<SettingsProvider>().mapColorPalette,
    );
    final stations = _stations ??= _loadStations(lat, long);
    final picked = await showGlassSearchPage<StationCandidate>(
      context,
      placeholder: loc.geologNoteStationSearchHint,
      search: (query) async {
        final all = await stations;
        final q = query.trim().toLowerCase();
        if (q.isEmpty) return all;
        return all
            .where(
              (s) =>
                  (s.$1 ?? '').toLowerCase().contains(q) ||
                  (s.$2 ?? '').toLowerCase().contains(q),
            )
            .toList();
      },
      title: (s) => s.$1 ?? loc.prerecorderUnknownStation,
      subtitle: (s) => loc.prerecorderAway(formatNumber(context, s.$4)),
      leading: (s) => VehicleTypeBadge(
        type: s.$3,
        colour: palette[s.$3] ?? AppColors.amber,
      ),
      extraRow: GlassSearchExtraRow(
        label: (_) => loc.prerecorderUnknownStation,
        icon: CupertinoIcons.question_circle_fill,
        value: (_) => (null, null, VehicleType.unknown, 0),
      ),
      emptyHint: loc.geologNoteNoStationFound,
      pickOnSubmit: false,
    );
    if (picked == null || !mounted) return;
    final (name, address, type, _) = picked;
    _controller.pickStation((name, address, type));
  }

  void _save() {
    _closeKeyboard();
    Navigator.of(context).pop(_controller.save());
  }

  Future<void> _delete() async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await AdaptiveDialog.confirmDelete(
      context: context,
      title: loc.geologNoteDeleteButton,
      message: loc.geologNoteDeleteConfirm,
    );
    if (!confirmed || !mounted) return;
    Navigator.of(context).pop(_controller.delete());
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final controller = context.watch<GeologNoteController>();
    final record = controller.record;
    final (stationName, _, _) = controller.station;
    final media = MediaQuery.of(context);
    final background = CupertinoDynamicColor.resolve(
      CupertinoTheme.of(context).scaffoldBackgroundColor,
      context,
    );
    final barBottom =
        (media.viewInsets.bottom > 0
            ? media.viewInsets.bottom
            : media.padding.bottom) +
        8;
    final barHeight = GlassPrimaryButton.height + 2 * _barPadding;

    return CupertinoPageScaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: background,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CupertinoEditTripAppBar(
                title: loc.geologNoteTitle,
                subtitle: loc.geologNoteSummary(
                  stationName ?? loc.prerecorderUnknownStation,
                  formatDateTime(context, record.dateTime, hasTime: false),
                ),
                tint: AppColors.amber,
                modeIcon: AdaptiveIcons.note,
                actionIcon: record.hasNote ? AdaptiveIcons.deleteOutline : null,
                actionTooltip: loc.geologNoteDeleteButton,
                onAction: _delete,
                actionDestructive: true,
              ),
              const SizedBox(height: 4),
              EditTripSectionBar(
                selected: activeSection,
                onSelected: scrollToSection,
                sections: EditTripSection.geologNote,
              ),
              const SizedBox(height: 4),
              Expanded(
                child: ChangeNotifierProvider<TripFormModel>.value(
                  value: controller.form,
                  child: _Form(
                    scrollKey: anchorScrollKey,
                    scrollController: anchorScroll,
                    bottomInset: barBottom + barHeight + 16,
                    anchor: anchorSection,
                    onSearchStation: _searchStation,
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: barBottom + barHeight + 16,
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
            child: LiquidGlass(
              padding: const EdgeInsets.all(_barPadding),
              child: GlassPrimaryButton(
                key: const ValueKey('geolog-note-save'),
                label: loc.geologNoteSaveButton,
                icon: CupertinoIcons.checkmark,
                filled: false,
                onPressed: _save,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({
    required this.scrollKey,
    required this.scrollController,
    required this.bottomInset,
    required this.anchor,
    required this.onSearchStation,
  });

  final GlobalKey scrollKey;
  final ScrollController scrollController;
  final double bottomInset;
  final Widget Function(EditTripSection section, Widget child) anchor;
  final VoidCallback onSearchStation;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final controller = context.watch<GeologNoteController>();
    final record = controller.record;
    final palette = MapColorPaletteHelper.getPalette(
      context.select<SettingsProvider, MapColorPalette>(
        (s) => s.mapColorPalette,
      ),
    );
    final (stationName, _, type) = controller.station;
    final colour = palette[type] ?? AppColors.amber;
    final hasStation = stationName != null && stationName.trim().isNotEmpty;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    Widget section(EditTripSection s, List<Widget> children) => anchor(
      s,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [AddTripSectionTitle(s.label(loc)), ...children],
      ),
    );

    return SingleChildScrollView(
      key: scrollKey,
      controller: scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16, 4, 16, bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The vehicle type follows the station: it is not changed here.
          AddTripSectionTitle(loc.editTripVehicleTypeLabel),
          AppGroupedSection(
            children: [
              AppListTile.form(
                leading: VehicleTypeBadge(type: type, colour: colour),
                title: type.label(context),
              ),
            ],
          ),
          section(EditTripSection.station, [
            AppGroupedSection(
              children: [
                AppListTile.form(
                  key: const ValueKey('geolog-note-station'),
                  leading: SizedBox(
                    width: 24,
                    child: Center(
                      child: RouteEndpointMarker(colour: colour, filled: true),
                    ),
                  ),
                  title: hasStation
                      ? stationName
                      : loc.prerecorderUnknownStation,
                  trailing: controller.canSearchStation
                      ? const AppDisclosure()
                      : null,
                  onTap: controller.canSearchStation ? onSearchStation : null,
                ),
              ],
            ),
            if (controller.canSearchStation)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Text(
                  '${record.lat!.toStringAsFixed(6)}, '
                  '${record.long!.toStringAsFixed(6)}',
                  style: AppTheme.monoFont.copyWith(
                    fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                    color: secondary,
                  ),
                ),
              ),
            AddTripFootnote(loc.geologNoteStationHelper),
          ]),
          section(EditTripSection.operators, const [OperatorsGroupCupertino()]),
          section(EditTripSection.when, const [_GeologWhen()]),
          section(EditTripSection.details, const [
            TripDetailsFieldsCupertino(),
          ]),
          anchor(
            EditTripSection.ticket,
            TicketFieldsCupertino(
              ticketTitle: EditTripSection.ticket.label(loc),
              // Visibility is chosen when the trip is created.
              showVisibility: false,
              defaultCurrency: context.read<SettingsProvider>().currency,
            ),
          ),
        ],
      ),
    );
  }
}

/// The date and time the Geolog stands for (the recorded ones until
/// changed) as compact buttons, the recorded time under them with a reset,
/// then On time / Delayed and the delay in minutes.
class _GeologWhen extends StatefulWidget {
  const _GeologWhen();

  @override
  State<_GeologWhen> createState() => _GeologWhenState();
}

class _GeologWhenState extends State<_GeologWhen> {
  late final GeologNoteController _controller = context
      .read<GeologNoteController>();
  late bool _delayed = _controller.delayMinutes != null;
  late final TextEditingController _delay = TextEditingController(
    text: _signed(_controller.delayMinutes),
  );

  static String _signed(int? minutes) => minutes == null
      ? ''
      : minutes > 0
      ? '+$minutes'
      : '$minutes';

  @override
  void dispose() {
    _delay.dispose();
    super.dispose();
  }

  bool get _use24h => !context.read<SettingsProvider>().hourFormat12;

  Future<void> _pickDate() async {
    final current = _controller.shownDateTime;
    final picked = await showGlassDatePopover(
      context,
      initial: current,
      minimum: DateTime(1900),
    );
    if (picked == null) return;
    _controller.setDateTime(
      DateTime(
        picked.year,
        picked.month,
        picked.day,
        current.hour,
        current.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final loc = AppLocalizations.of(context)!;
    final current = _controller.shownDateTime;
    final picked = await showGlassTimeWheel(
      context,
      title: loc.geologNoteTimeLabel,
      initial: current,
      use24h: _use24h,
    );
    // Closed without moving the wheels: the time stays as it was.
    if (picked.hour == current.hour && picked.minute == current.minute) return;
    _controller.setDateTime(
      DateTime(
        current.year,
        current.month,
        current.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  void _setDelayed(bool delayed) {
    setState(() {
      _delayed = delayed;
      if (!delayed) _delay.clear();
    });
    if (!delayed) _controller.setDelayMinutes(null);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final controller = context.watch<GeologNoteController>();
    final current = controller.shownDateTime;
    final minutes = controller.delayMinutes;
    final text = Theme.of(context).textTheme;
    final delayColour = (minutes ?? 0) > 0
        ? CupertinoColors.systemRed.resolveFrom(context)
        : (minutes ?? 0) < 0
        ? CupertinoColors.systemGreen.resolveFrom(context)
        : CupertinoColors.label.resolveFrom(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppGroupedSection(
          children: [
            AppListTile.form(
              title: loc.geologNoteDateLabel,
              trailing: GlassDateButton(
                key: const ValueKey('geolog-note-date'),
                text: formatDateTime(context, current, hasTime: false),
                isSet: true,
                tinted: false,
                onTap: _pickDate,
              ),
            ),
            AppListTile.form(
              title: loc.geologNoteTimeLabel,
              trailing: GlassDateButton(
                key: const ValueKey('geolog-note-time'),
                text: formatDateTime(context, current, timeOnly: true),
                isSet: true,
                tinted: false,
                onTap: _pickTime,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  loc.geologNoteRecordedAt(
                    formatDateTime(context, controller.record.dateTime),
                  ),
                  style: text.bodySmall?.copyWith(
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                    letterSpacing: 0,
                  ),
                ),
              ),
              if (controller.dateTimeEdited)
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 32),
                  onPressed: () => controller.setDateTime(null),
                  child: Text(
                    loc.geologNoteResetDateTime,
                    style: text.bodySmall?.copyWith(
                      color: CupertinoTheme.of(context).primaryColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AdaptiveSegmentedButton.build<bool>(
          context: context,
          segments: [
            AdaptiveSegmentedButtonSegment(
              value: false,
              label: Text(loc.addTripOnTime),
            ),
            AdaptiveSegmentedButtonSegment(
              value: true,
              label: Text(loc.addTripDelayed),
            ),
          ],
          selectedValue: _delayed,
          onChanged: _setDelayed,
        ),
        if (_delayed) ...[
          const SizedBox(height: 12),
          AppGroupedSection(
            children: [
              AppListTile.form(
                title: loc.addTripDelayMinutes,
                trailing: SizedBox(
                  width: 110,
                  child: CupertinoTextField.borderless(
                    key: const ValueKey('geolog-note-delay'),
                    controller: _delay,
                    textAlign: TextAlign.end,
                    placeholder: '0',
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^[+-]?\d*$')),
                      SignedIntFormatter(),
                    ],
                    style: text.bodyLarge?.copyWith(
                      fontFamily: AppTheme.monoFont.fontFamily,
                      fontWeight: FontWeight.w700,
                      color: delayColour,
                    ),
                    onChanged: (v) => _controller.setDelayMinutes(
                      int.tryParse(v.replaceAll('+', '')),
                    ),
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
