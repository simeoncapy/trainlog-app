import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/when_step_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_segmented_button.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_switch.dart';
import 'package:trainlog_app/ui/cupertino/glass_date_popover.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/signed_int_formatter.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';

/// "When", iOS: precise / date / unknown as a text-only segmented control.
/// Precise: per end, an inset group with the scheduled date and time as
/// compact buttons, an amber "Delayed" switch and, once delayed, the delay
/// in minutes and the actual time (with D+n past midnight), kept in step;
/// the timezone under it, then the duration. Date: the day and an optional
/// duration. Unknown: past or future and an optional duration.
class WhenStepCupertino extends StatelessWidget {
  const WhenStepCupertino({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          WhenStepController(model: context.read<TripFormModel>()),
      child: const _WhenStepBody(),
    );
  }
}

class _WhenStepBody extends StatelessWidget {
  const _WhenStepBody();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = context.watch<WhenStepController>();

    return AddTripStepPage(
      title: loc.addTripWhenTitle,
      children: [
        AdaptiveSegmentedButton.build<DateType>(
          context: context,
          segments: [
            AdaptiveSegmentedButtonSegment(
              value: DateType.precise,
              label: Text(loc.addTripDateTypePrecise),
            ),
            AdaptiveSegmentedButtonSegment(
              value: DateType.date,
              label: Text(loc.addTripDateTypeDate),
            ),
            AdaptiveSegmentedButtonSegment(
              value: DateType.unknown,
              label: Text(loc.addTripDateTypeUnknown),
            ),
          ],
          selectedValue: c.mode,
          onChanged: c.setMode,
        ),
        ...switch (c.mode) {
          DateType.precise => const [_PreciseSection()],
          DateType.date => const [_DateOnlySection()],
          DateType.unknown => const [_UnknownSection()],
        },
      ],
    );
  }
}

bool _use24h(BuildContext context) =>
    !context.read<SettingsProvider>().hourFormat12;

DateTime _at(DateTime day, ClockTime t) =>
    DateTime(day.year, day.month, day.day, t.hour, t.minute);

// ---------------------------------------------------------------------------
// Precise
// ---------------------------------------------------------------------------

class _PreciseSection extends StatelessWidget {
  const _PreciseSection();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = context.watch<WhenStepController>();
    final vehicle = context.select<TripFormModel, VehicleType>(
      (m) => m.vehicleType ?? VehicleType.train,
    );
    final palette = MapColorPaletteHelper.getPalette(
      context.select<SettingsProvider, MapColorPalette>(
        (s) => s.mapColorPalette,
      ),
    );
    final colour = palette[vehicle] ?? AppColors.amber;
    final red = CupertinoColors.systemRed.resolveFrom(context);
    final summary = c.durationSummary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EndTimes(departure: true, colour: colour),
        _EndTimes(departure: false, colour: colour),
        if (c.departureAfterArrival)
          AddTripFootnote(loc.addTripDepartureAfterArrival, color: red),
        if (summary != null) ...[
          const SizedBox(height: 20),
          AppGroupedSection(
            children: [
              AppListTile.form(
                title: loc.duration,
                trailing: Text(
                  key: const ValueKey('when-duration-summary'),
                  summary.actual == summary.scheduled
                      ? formatDurationFixed(summary.actual)
                      : '${formatDurationFixed(summary.actual)}  '
                            '(${formatDurationFixed(summary.scheduled)})',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontFamily: AppTheme.monoFont.fontFamily,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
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

/// One end: scheduled date and time, delayed switch, delay and actual time.
class _EndTimes extends StatelessWidget {
  const _EndTimes({required this.departure, required this.colour});

  final bool departure;
  final Color colour;

  String get _suffix => departure ? 'dep' : 'arr';

  Future<void> _pickDate(BuildContext context, WhenStepController c) async {
    final picked = await showGlassDatePopover(
      context,
      initial: c.date(departure) ?? c.departureDate ?? DateTime.now(),
      minimum: DateTime(1900),
    );
    if (picked != null) {
      c.setScheduledDate(
        departure,
        DateTime(picked.year, picked.month, picked.day),
      );
    }
  }

  Future<void> _pickTime(BuildContext context, WhenStepController c) async {
    final loc = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final day = c.date(departure) ?? DateTime(now.year, now.month, now.day);
    final time =
        c.time(departure) ??
        c.time(!departure) ??
        (hour: now.hour, minute: now.minute);
    final picked = await showGlassTimeWheel(
      context,
      title: departure ? loc.addTripDeparture : loc.addTripArrival,
      initial: _at(day, time),
      use24h: _use24h(context),
    );
    // Closing the popover accepts the time it shows, moved or not.
    c.setScheduledTime(departure, (hour: picked.hour, minute: picked.minute));
  }

  Future<void> _pickActual(BuildContext context, WhenStepController c) async {
    final loc = AppLocalizations.of(context)!;
    final initial = c.actualTime(departure);
    if (initial == null) {
      AdaptiveInformationMessage.showInfoWithIcon(
        context,
        loc.addTripSelectScheduledTimeFirst,
        kind: AdaptiveMessageKind.error,
      );
      return;
    }
    final picked = await showGlassDateTimeWheel(
      context,
      title: loc.addTripRealTime,
      initial: initial,
      use24h: _use24h(context),
    );
    c.setActualTime(departure, picked);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = context.watch<WhenStepController>();
    final date = c.date(departure);
    final time = c.time(departure);
    final delayed = c.delayed(departure);
    final actual = c.actualTime(departure);
    final shift = c.dayShift(departure);
    // Rebuilt when Continue is refused, to point at what is missing.
    context.select<TripFormModel, bool>((m) => m.dateHasError);
    final missing = switch (c.missing(departure)) {
      WhenMissing.date => loc.addTripMissingDate,
      WhenMissing.time => loc.addTripMissingTime,
      WhenMissing.dateAndTime => loc.addTripMissingDateAndTime,
      null => null,
    };
    final mono = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontFamily: AppTheme.monoFont.fontFamily);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddTripSectionTitle(
          departure ? loc.addTripDeparture : loc.addTripArrival,
          leading: RouteEndpointMarker(colour: colour, filled: !departure),
        ),
        AppGroupedSection(
          children: [
            AppListTile.form(
              title: loc.addTripScheduled,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassDateButton(
                    key: ValueKey('when-date-$_suffix'),
                    text: date == null
                        ? loc.addTripDurationNotSet
                        : formatDateTime(context, date, hasTime: false),
                    isSet: date != null,
                    tinted: false,
                    onTap: () => _pickDate(context, c),
                  ),
                  const SizedBox(width: 6),
                  GlassDateButton(
                    key: ValueKey('when-time-$_suffix'),
                    text: time == null
                        ? '--:--'
                        : formatDateTime(
                            context,
                            _at(date ?? DateTime(2000), time),
                            timeOnly: true,
                          ),
                    isSet: time != null,
                    tinted: false,
                    onTap: () => _pickTime(context, c),
                  ),
                ],
              ),
            ),
            AppListTile.form(
              title: loc.addTripDelayed,
              trailing: AdaptiveSwitch(
                key: ValueKey('when-delayed-$_suffix'),
                value: delayed,
                onChanged: (v) => c.setDelayed(departure, v),
              ),
            ),
            if (delayed) ...[
              AppListTile.form(
                title: loc.addTripDelayMinutes,
                trailing: _DelayField(
                  key: ValueKey('when-delay-$_suffix'),
                  departure: departure,
                  style: mono,
                ),
              ),
              AppListTile.form(
                title: loc.addTripRealTime,
                onTap: () => _pickActual(context, c),
                trailing: GlassDateButton(
                  key: ValueKey('when-actual-$_suffix'),
                  text: actual == null
                      ? '--:--'
                      : formatDateTime(context, actual, timeOnly: true) +
                            (shift == 0
                                ? ''
                                : ' ${loc.daySingleCharacter}'
                                      '${shift > 0 ? '+' : ''}$shift'),
                  isSet: actual != null,
                  tinted: false,
                  onTap: () => _pickActual(context, c),
                ),
              ),
            ],
          ],
        ),
        if (missing != null)
          AddTripFootnote(
            missing,
            key: ValueKey('when-missing-$_suffix'),
            color: CupertinoColors.systemRed.resolveFrom(context),
          )
        else
          AddTripFootnote(
            delayed
                ? loc.addTripDelayHelper
                : '${loc.addTripTimezoneLabel} ${c.timezone(departure)}',
          ),
      ],
    );
  }
}

/// The signed delay in minutes, red when late and green when early; follows
/// the actual time when that one is picked.
class _DelayField extends StatefulWidget {
  const _DelayField({super.key, required this.departure, this.style});

  final bool departure;
  final TextStyle? style;

  @override
  State<_DelayField> createState() => _DelayFieldState();
}

class _DelayFieldState extends State<_DelayField> {
  late final TextEditingController _text;
  int? _shown;

  static String _signed(int? minutes) => minutes == null
      ? ''
      : minutes > 0
      ? '+$minutes'
      : '$minutes';

  @override
  void initState() {
    super.initState();
    _shown = context.read<WhenStepController>().delay(widget.departure);
    _text = TextEditingController(text: _signed(_shown));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final parsed = int.tryParse(value.replaceAll('+', ''));
    _shown = parsed;
    context.read<WhenStepController>().setDelayMinutes(
      widget.departure,
      parsed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final minutes = context.select<WhenStepController, int?>(
      (c) => c.delay(widget.departure),
    );
    if (minutes != _shown) {
      // The actual time was picked: show the delay it gives.
      _shown = minutes;
      _text.text = _signed(minutes);
    }
    final colour = (minutes ?? 0) > 0
        ? CupertinoColors.systemRed.resolveFrom(context)
        : (minutes ?? 0) < 0
        ? CupertinoColors.systemGreen.resolveFrom(context)
        : CupertinoColors.label.resolveFrom(context);

    return SizedBox(
      width: 110,
      child: CupertinoTextField.borderless(
        controller: _text,
        textAlign: TextAlign.end,
        placeholder: loc.addTripOnTime,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^[+-]?\d*$')),
          SignedIntFormatter(),
        ],
        style: widget.style?.copyWith(color: colour),
        onChanged: _onChanged,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Date only and unknown
// ---------------------------------------------------------------------------

/// The optional duration of a date-only or unknown trip, on wheels.
class _DurationRow extends StatelessWidget {
  const _DurationRow({required this.type});

  final DateType type;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = context.watch<WhenStepController>();
    final duration = c.duration(type);

    Future<void> pick() async {
      final picked = await showGlassDurationWheel(
        context,
        title: loc.duration,
        initial: duration ?? const Duration(hours: 1),
      );
      c.setDuration(type, picked.inHours, picked.inMinutes % 60);
    }

    return AppListTile.form(
      title: '${loc.duration} (${loc.addTripOptional})',
      onTap: pick,
      trailing: GlassDateButton(
        key: const ValueKey('when-duration'),
        text: duration == null
            ? loc.addTripDurationNotSet
            : formatDurationFixed(duration),
        isSet: duration != null,
        tinted: false,
        onTap: pick,
        onClear: duration == null
            ? null
            : () => c.setDuration(type, null, null),
      ),
    );
  }
}

class _DateOnlySection extends StatelessWidget {
  const _DateOnlySection();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = context.watch<WhenStepController>();
    final day = c.dateOnly;
    context.select<TripFormModel, bool>((m) => m.dateHasError);

    Future<void> pick() async {
      final picked = await showGlassDatePopover(
        context,
        initial: day ?? DateTime.now(),
        minimum: DateTime(1900),
      );
      if (picked != null) {
        c.setDateOnly(DateTime(picked.year, picked.month, picked.day));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        AppGroupedSection(
          children: [
            AppListTile.form(
              title: loc.addTripDateTypeDate,
              onTap: pick,
              trailing: GlassDateButton(
                key: const ValueKey('when-date-only'),
                text: day == null
                    ? loc.addTripDurationNotSet
                    : formatDateTime(context, day, hasTime: false),
                isSet: day != null,
                tinted: false,
                onTap: pick,
              ),
            ),
            const _DurationRow(type: DateType.date),
          ],
        ),
        if (c.dateOnlyMissing)
          AddTripFootnote(
            loc.addTripMissingDate,
            color: CupertinoColors.systemRed.resolveFrom(context),
          )
        else
          AddTripFootnote(loc.addTripDateOnlyHelper),
      ],
    );
  }
}

class _UnknownSection extends StatelessWidget {
  const _UnknownSection();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = context.watch<WhenStepController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddTripSectionTitle(loc.addTripRoughlyWhen),
        AdaptiveSegmentedButton.build<bool>(
          context: context,
          segments: [
            AdaptiveSegmentedButtonSegment(
              value: true,
              label: Text(loc.addTripPast),
            ),
            AdaptiveSegmentedButtonSegment(
              value: false,
              label: Text(loc.addTripFuture),
            ),
          ],
          selectedValue: c.isPast,
          onChanged: c.setPast,
        ),
        const SizedBox(height: 20),
        const AppGroupedSection(children: [_DurationRow(type: DateType.unknown)]),
      ],
    );
  }
}
