import 'package:duration/locale.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/core/data/models/trip_form_model.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/map_color_palette.dart';
import 'package:trainlog_app/utils/signed_int_formatter.dart';
import 'package:trainlog_app/features/trips_add/material/widgets/relative_date_time_picker_dialog.dart';
import 'package:trainlog_app/features/trips_add/when_step_controller.dart';
import 'package:trainlog_app/ui/adaptive/app_steps_tab_bar.dart';
import 'package:trainlog_app/widgets/error_banner.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_tiles.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';

/// Step 4 of the "Add Trip" wizard: temporal data of the trip.
///
/// A bold headline followed by an [AppStepsTabBar] switching between the
/// three temporal tracking modes:
///  * Precise — departure/arrival blocks with scheduled date & time pickers,
///    an On time / Delayed selector per endpoint and, when delayed, a signed
///    minute input synchronized both ways with an actual-time picker;
///  * Date — a single calendar date plus an optional duration;
///  * Unknown — a Past/Future selector plus an optional duration.
///
/// The state and the rules are in [WhenStepController]; this view only
/// keeps the text of the two delay fields.
class AddTripWhenStep extends StatelessWidget {
  const AddTripWhenStep({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => WhenStepController(
        model: context.read<TripFormModel>(),
        // Android leaves the arrival day empty until a day is picked.
        offersArrivalDay: false,
      ),
      child: const _WhenStepBody(),
    );
  }
}

class _WhenStepBody extends StatefulWidget {
  const _WhenStepBody();

  @override
  State<_WhenStepBody> createState() => _WhenStepBodyState();
}

class _WhenStepBodyState extends State<_WhenStepBody> {
  late final WhenStepController _when;

  // The signed minute value (in the controller) is the single source of
  // truth: the actual time shown next to it is always scheduled time +
  // minutes, so both inputs stay synchronized.
  final TextEditingController _departureDelayCtl = TextEditingController();
  final TextEditingController _arrivalDelayCtl = TextEditingController();

  TextEditingController _delayCtl(bool isDeparture) =>
      isDeparture ? _departureDelayCtl : _arrivalDelayCtl;

  @override
  void initState() {
    super.initState();
    _when = context.read<WhenStepController>();
    _departureDelayCtl.text = _signedText(_when.departureDelay);
    _arrivalDelayCtl.text = _signedText(_when.arrivalDelay);
  }

  @override
  void dispose() {
    _departureDelayCtl.dispose();
    _arrivalDelayCtl.dispose();
    super.dispose();
  }

  static TimeOfDay? _timeOfDay(ClockTime? time) =>
      time == null ? null : TimeOfDay(hour: time.hour, minute: time.minute);

  /// Signed text for the minute delay field — a positive value always shows
  /// its "+" prefix.
  String _signedText(int? minutes) {
    if (minutes == null) return '';
    return minutes >= 0 ? '+$minutes' : '$minutes';
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final model = context.watch<TripFormModel>();
    context.watch<WhenStepController>();
    final settings = context.watch<SettingsProvider>();
    final colours = MapColorPaletteHelper.getPalette(settings.mapColorPalette);
    final vType = model.vehicleType ?? VehicleType.train;
    final markerColour = colours[vType] ?? theme.colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.addTripWhenTitle,
            style: AppTheme.displayFont.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),

          // --- Mode selector ---
          AppStepsTabBar(
            fullWidth: true,
            tabs: [
              AppStepsTab(label: loc.addTripDateTypePrecise),
              AppStepsTab(label: loc.addTripDateTypeDate),
              AppStepsTab(label: loc.addTripDateTypeUnknown),
            ],
            selectedIndex: WhenStepController.modes.indexOf(_when.mode),
            onTabChanged: (index) =>
                _when.setMode(WhenStepController.modes[index]),
          ),
          const SizedBox(height: 16),

          if (_when.mode == DateType.precise)
            ..._buildPreciseMode(loc, theme, markerColour),
          if (_when.mode == DateType.date) ..._buildDateMode(loc, theme),
          if (_when.mode == DateType.unknown) ..._buildUnknownMode(loc, theme),
        ],
      ),
    );
  }

  /* --------------------------------------------------------------
     ******************** PRECISE *********************************
     --------------------------------------------------------------
  */
  List<Widget> _buildPreciseMode(
    AppLocalizations loc,
    ThemeData theme,
    Color markerColour,
  ) {
    final durationSummary = _durationSummary(loc, theme);

    return [
      // Global timezone helper, between the mode selector and the blocks.
      Text(
        loc.timezoneInformation,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
      _endpointCard(isDeparture: true, markerColour: markerColour),
      const SizedBox(height: 16),
      _endpointCard(isDeparture: false, markerColour: markerColour),
      if (_when.departureAfterArrival) ...[
        const SizedBox(height: 12),
        ErrorBanner(message: loc.addTripDepartureAfterArrival),
      ],
      if (durationSummary != null) ...[
        const SizedBox(height: 16),
        durationSummary,
      ],
    ];
  }

  /// One departure/arrival block: header with route marker and label,
  /// scheduled date & time pickers with the endpoint timezone underneath,
  /// then the On time / Delayed selector and its optional sub-panel.
  Widget _endpointCard({
    required bool isDeparture,
    required Color markerColour,
  }) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    final label = isDeparture ? loc.addTripDeparture : loc.addTripArrival;
    final timezone = _when.timezone(isDeparture);
    final date = _when.date(isDeparture);
    final time = _timeOfDay(_when.time(isDeparture));
    final delayed = _when.delayed(isDeparture);

    return TripFormCard(
      padding: const EdgeInsets.all(16),
      separated: false,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            RouteEndpointMarker(colour: markerColour, filled: !isDeparture),
            const SizedBox(width: 8),
            Expanded(child: TripFormSectionLabel(label)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _PickerField(
                icon: Icons.calendar_today,
                text: date != null
                    ? formatDateTime(context, date, hasTime: false)
                    : '',
                onTap: () => _pickScheduledDate(isDeparture),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: _PickerField(
                text: time != null ? time.format(context) : '',
                mono: true,
                onTap: () => _pickScheduledTime(isDeparture),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${loc.addTripTimezoneLabel} $timezone',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        AppStepsTabBar(
          tabs: [
            AppStepsTab(label: loc.addTripOnTime),
            AppStepsTab(label: loc.addTripDelayed),
          ],
          selectedIndex: delayed ? 1 : 0,
          onTabChanged: (index) => _setDelayed(isDeparture, index == 1),
        ),
        if (delayed) ...[
          const SizedBox(height: 8),
          Text(
            loc.addTripDelayHelper,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          _delayPanel(isDeparture),
        ],
      ],
    );
  }

  /// Sub-panel of a delayed endpoint: the signed minute input and the actual
  /// time picker side by side, kept synchronized in both directions.
  Widget _delayPanel(bool isDeparture) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    final controller = _delayCtl(isDeparture);
    final minutes = _when.delay(isDeparture);

    // Green for early / in advance, red for late; neutral otherwise.
    final Color delayColour;
    if (minutes == null || minutes == 0) {
      delayColour = theme.colorScheme.onSurface;
    } else if (minutes > 0) {
      delayColour = theme.colorScheme.error;
    } else {
      delayColour = isDark ? AppColors.successDark : AppColors.successLight;
    }

    // The actual time always mirrors scheduled time + delay minutes. Before
    // any delay is entered it previews the scheduled time itself.
    final DateTime? actual = _when.actualTime(isDeparture);
    final int dayShift = _when.dayShift(isDeparture);

    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: false,
              signed: true,
            ),
            style: theme.textTheme.bodyLarge?.copyWith(
              color: delayColour,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              // A plain suffixText would be hidden while the field is empty
              // and unfocused; a suffixIcon is always visible.
              suffixIcon: Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Text(
                  'min',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: delayColour,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              suffixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^[+-]?\d*$')),
              SignedIntFormatter(),
            ],
            onChanged: (value) =>
                _when.setDelayMinutes(isDeparture, int.tryParse(value)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PickerField(
            icon: Icons.access_time,
            text: actual != null
                ? formatDateTime(context, actual, timeOnly: true)
                : '',
            trailing: dayShift != 0
                ? '${loc.daySingleCharacter}${dayShift > 0 ? '+' : '-'}${dayShift.abs()}'
                : null,
            mono: true,
            muted: minutes == null,
            onTap: () => _pickActualTime(isDeparture),
          ),
        ),
      ],
    );
  }

  /// Inline summary of the computed trip duration, shown at the bottom of
  /// the precise mode column once both endpoints have a full date & time.
  Widget? _durationSummary(AppLocalizations loc, ThemeData theme) {
    final summary = _when.durationSummary;
    if (summary == null) return null;
    final (:actual, :scheduled) = summary;

    final text = actual == scheduled
        ? loc.addTripDurationSummary(formatDurationFixed(actual))
        : loc.addTripDurationSummaryScheduled(
            formatDurationFixed(actual),
            formatDurationFixed(scheduled),
          );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.schedule,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: AppTheme.monoFont.copyWith(
              fontSize: 12,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickScheduledDate(bool isDeparture) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _when.date(isDeparture) ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(DateTime.now().year + 200),
    );
    if (picked == null) return;

    _when.setScheduledDate(isDeparture, picked);
  }

  Future<void> _pickScheduledTime(bool isDeparture) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _timeOfDay(_when.time(isDeparture)) ?? TimeOfDay.now(),
    );
    if (picked == null) return;

    _when.setScheduledTime(
      isDeparture,
      (hour: picked.hour, minute: picked.minute),
    );
  }

  void _setDelayed(bool isDeparture, bool delayed) {
    if (!delayed) _delayCtl(isDeparture).clear();
    _when.setDelayed(isDeparture, delayed);
  }

  Future<void> _pickActualTime(bool isDeparture) async {
    final loc = AppLocalizations.of(context)!;
    final origin = _when.delayOrigin(isDeparture);

    if (origin == null) {
      AdaptiveInformationMessage.showInfo(
        loc.addTripSelectScheduledTimeFirst,
        replace: true,
      );
      return;
    }

    final picked = await showRelativeDateTimePickerDialog(
      context: context,
      title: loc.addTripRealTime,
      origin: origin,
      initialDateTime: _when.delay(isDeparture) == null
          ? null
          : _when.actualTime(isDeparture),
      originDateLabel: loc.addTripOriginDayLabel,
      resetLabel: loc.addTripResetToScheduled,
    );
    if (picked == null) return;

    if (_when.setActualTime(isDeparture, picked)) {
      _delayCtl(isDeparture).text = _signedText(_when.delay(isDeparture));
    }
  }

  /* --------------------------------------------------------------
     ******************** DATE ************************************
     --------------------------------------------------------------
  */
  List<Widget> _buildDateMode(AppLocalizations loc, ThemeData theme) {
    return [
      TripFormCard(
        children: [
          _CardLineItem(
            icon: Icons.calendar_today,
            label: loc.addTripDateTypeDate,
            value: Text(
              formatDateTime(
                context,
                _when.dateOnly ?? DateTime.now(),
                hasTime: false,
              ),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: _pickDateOnly,
          ),
          _durationLineItem(loc, theme, DateType.date),
        ],
      ),
      const SizedBox(height: 12),
      Center(
        child: Text(
          loc.addTripDateOnlyHelper,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ];
  }

  Future<void> _pickDateOnly() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _when.dateOnly ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(DateTime.now().year + 200),
    );
    if (picked == null) return;

    _when.setDateOnly(picked);
  }

  /* --------------------------------------------------------------
     ******************** UNKNOWN *********************************
     --------------------------------------------------------------
  */
  List<Widget> _buildUnknownMode(AppLocalizations loc, ThemeData theme) {
    return [
      TripFormSectionLabel(loc.addTripRoughlyWhen),
      const SizedBox(height: 8),
      AppStepsTabBar(
        fullWidth: true,
        tabs: [
          AppStepsTab(label: loc.addTripPast),
          AppStepsTab(label: loc.addTripFuture),
        ],
        selectedIndex: _when.isPast ? 0 : 1,
        onTabChanged: (index) => _when.setPast(index == 0),
      ),
      const SizedBox(height: 16),
      TripFormCard(
        children: [_durationLineItem(loc, theme, DateType.unknown)],
      ),
    ];
  }

  /* --------------------------------------------------------------
     ******************** SHARED DURATION *************************
     --------------------------------------------------------------
  */
  Widget _durationLineItem(
    AppLocalizations loc,
    ThemeData theme,
    DateType type,
  ) {
    final duration = _when.duration(type);
    final text = duration == null ? null : formatDurationFixed(duration);

    return _CardLineItem(
      icon: Icons.schedule,
      label: '${loc.duration} (${loc.addTripOptional})',
      value: Text(
        text ?? loc.addTripDurationNotSet,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: text == null
              ? theme.colorScheme.onSurfaceVariant
              : theme.colorScheme.onSurface,
        ),
      ),
      onTap: () => _pickDuration(type),
    );
  }

  // A custom dialog (two number fields), which AdaptiveDialog cannot draw.
  Future<void> _pickDuration(DateType type) async {
    final model = _when.model;
    final result = await showDialog<(int?, int?)>(
      context: context,
      builder: (_) => _DurationPickerDialog(
        initialHour: model.durationHourByType(type),
        initialMinute: model.durationMinuteByType(type),
      ),
    );
    if (result == null) return;

    _when.setDuration(type, result.$1, result.$2);
  }
}

/// Input-styled tappable field showing a picked date or time value, with an
/// optional leading icon and an optional trailing marker (e.g. "D+1").
class _PickerField extends StatelessWidget {
  const _PickerField({
    this.icon,
    required this.text,
    this.trailing,
    this.mono = false,
    this.muted = false,
    required this.onTap,
  });

  final IconData? icon;
  final String text;
  final String? trailing;
  final bool mono;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColour = muted
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.onSurface;
    final style = mono
        ? AppTheme.monoFont.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: textColour,
          )
        : theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: textColour,
          );

    return Material(
      color: theme.inputDecorationTheme.fillColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  text,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 4),
                Text(
                  trailing!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One tappable line item of a grouped card: small icon + uppercase label on
/// the first line, current value underneath.
class _CardLineItem extends StatelessWidget {
  const _CardLineItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                TripFormSectionLabel(label),
              ],
            ),
            const SizedBox(height: 6),
            value,
          ],
        ),
      ),
    );
  }
}

/// Dialog editing the optional trip duration as hours + minutes. Pops with a
/// record of the two values on confirmation, or null when cancelled.
class _DurationPickerDialog extends StatefulWidget {
  const _DurationPickerDialog({this.initialHour, this.initialMinute});

  final int? initialHour;
  final int? initialMinute;

  @override
  State<_DurationPickerDialog> createState() => _DurationPickerDialogState();
}

class _DurationPickerDialogState extends State<_DurationPickerDialog> {
  late final TextEditingController _hourCtl =
      TextEditingController(text: widget.initialHour?.toString() ?? '');
  late final TextEditingController _minuteCtl =
      TextEditingController(text: widget.initialMinute?.toString() ?? '');

  @override
  void dispose() {
    _hourCtl.dispose();
    _minuteCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final materialLoc = MaterialLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final durLoc = DurationLocale.fromLanguageCode(localeCode) ??
        const EnglishDurationLocale();

    return AlertDialog(
      title: Text(loc.duration),
      content: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: _hourCtl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: durLoc.hour(0, false),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: _minuteCtl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: durLoc.minute(0, false),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(materialLoc.cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            (int.tryParse(_hourCtl.text), int.tryParse(_minuteCtl.text)),
          ),
          child: Text(materialLoc.okButtonLabel),
        ),
      ],
    );
  }
}
