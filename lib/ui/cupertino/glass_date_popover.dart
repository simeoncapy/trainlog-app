import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/tokens/app_colors.dart';

/// iOS: the graphical calendar of the compact date picker, in a popover
/// card. Tapping a day picks it and closes; tapping outside cancels.
///
/// The calendar is the package's [lg.GlassDatePicker]; only the popover
/// around it is written here (see [_showWheelSheet] for why).
Future<DateTime?> showGlassDatePopover(
  BuildContext context, {
  required DateTime initial,
  required DateTime minimum,
}) async {
  final locale = Localizations.localeOf(context).toString();
  final effectiveInitial = initial.isBefore(minimum) ? minimum : initial;
  // Flutter: 0 = Sunday; the picker: 7 = Sunday, 1 = Monday.
  final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  final firstDayOfWeek = first == 0 ? 7 : first;
  final monthNames = [
    for (int m = 1; m <= 12; m++)
      _capitalize(DateFormat.MMMM(locale).format(DateTime(2024, m, 1))),
  ];
  // 2024-01-07 is a Sunday; shift to the first day of the week.
  final weekdayNames = [
    for (int i = 0; i < 7; i++)
      DateFormat.E(
        locale,
      ).format(DateTime(2024, 1, 7 + (first + i) % 7)).toUpperCase(),
  ];

  DateTime? picked;
  await showGeneralDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: AppColors.iosPopoverBarrier,
    transitionDuration: const Duration(milliseconds: 220),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween(
          begin: 0.92,
          end: 1.0,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
    pageBuilder: (ctx, _, __) => Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: lg.GlassDatePicker(
            initialDateTime: effectiveInitial,
            minimumDate: minimum,
            maximumDate: DateTime(2200),
            tintColor: CupertinoTheme.of(context).primaryColor,
            firstDayOfWeek: firstDayOfWeek,
            monthNames: monthNames,
            weekdayNames: weekdayNames,
            surfaceStyle: lg.GlassSurfaceStyle.solid,
            // Fires only when a day is tapped: pick it and close, as the
            // iOS compact date picker does.
            onDateTimeChanged: (d) {
              picked = d;
              Navigator.of(ctx, rootNavigator: true).maybePop();
            },
          ),
        ),
      ),
    ),
  );
  return picked;
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// iOS: the wheels of the compact time picker, in a popover card like the
/// date one: the value follows the wheels and is kept when the popover is
/// closed by a tap outside, as on iOS (no Cancel / Done). Resolves to the
/// value shown: [initial] when the wheels were not moved, so that closing
/// the popover accepts the value it proposed.
///
/// The presentation is written here: the package shows its pickers in a
/// bottom sheet with "Cancel" and "Done" written in English
/// (`showGlassDatePicker`, `GlassPicker.showSheet`), and its `GlassPopover`
/// has to wrap the widget that opens it, where the app's rows call a
/// function. [card] builds the card and its wheels.
Future<T> _showWheelSheet<T>(
  BuildContext context, {
  required String title,
  required T initial,
  required Widget Function(ValueChanged<T> onChanged) card,
}) async {
  T picked = initial;
  await showGeneralDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: AppColors.iosPopoverBarrier,
    transitionDuration: const Duration(milliseconds: 220),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween(
          begin: 0.92,
          end: 1.0,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
    pageBuilder: (ctx, _, __) => Center(
      child: Semantics(
        label: title,
        child: SizedBox(width: _wheelCardWidth, child: card((v) => picked = v)),
      ),
    ),
  );
  return picked;
}

/// iOS: picks a time of day on wheels (24-hour clock when the device uses
/// it). Only the hour and minute of the result count. Resolves to [initial]
/// when the popover is closed without moving the wheels.
Future<DateTime> showGlassTimeWheel(
  BuildContext context, {
  required String title,
  required DateTime initial,
  bool? use24h,
}) {
  final h24 = use24h ?? MediaQuery.alwaysUse24HourFormatOf(context);
  return _showWheelSheet<DateTime>(
    context,
    title: title,
    initial: initial,
    card: (onChanged) => lg.GlassDatePicker.wheel(
      mode: lg.GlassDatePickerMode.time,
      initialDateTime: initial,
      use24hFormat: h24,
      surfaceStyle: lg.GlassSurfaceStyle.solid,
      onDateTimeChanged: onChanged,
    ),
  );
}

/// iOS: picks a day and a time on wheels, e.g. an actual time that may be
/// on another day than the scheduled one. Resolves to [initial] when the
/// popover is closed without moving the wheels.
Future<DateTime> showGlassDateTimeWheel(
  BuildContext context, {
  required String title,
  required DateTime initial,
  bool? use24h,
}) {
  final h24 = use24h ?? MediaQuery.alwaysUse24HourFormatOf(context);
  return _showWheelSheet<DateTime>(
    context,
    title: title,
    initial: initial,
    card: (onChanged) => lg.GlassDatePicker.wheel(
      mode: lg.GlassDatePickerMode.dateAndTime,
      initialDateTime: initial,
      use24hFormat: h24,
      surfaceStyle: lg.GlassSurfaceStyle.solid,
      onDateTimeChanged: onChanged,
    ),
  );
}

/// iOS: picks a duration in hours and minutes on wheels. Resolves to
/// [initial] when the popover is closed without moving the wheels.
///
/// Hand-made: the package's wheel picker (`GlassDatePicker.wheel`) has the
/// date, time and date-and-time modes only, no duration. The wheels are
/// Flutter's [CupertinoTimerPicker] in a card like the package's solid one.
Future<Duration> showGlassDurationWheel(
  BuildContext context, {
  required String title,
  required Duration initial,
}) {
  return _showWheelSheet<Duration>(
    context,
    title: title,
    initial: initial,
    card: (onChanged) => _WheelCard(
      child: CupertinoTimerPicker(
        mode: CupertinoTimerPickerMode.hm,
        initialTimerDuration: initial,
        onTimerDurationChanged: onChanged,
      ),
    ),
  );
}

const double _wheelCardWidth = 320;

/// The card of [showGlassDurationWheel], as the package's solid date picker
/// card (see there why it is not the package's).
class _WheelCard extends StatelessWidget {
  const _WheelCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: ShapeDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          context,
        ),
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(26)),
        ),
        shadows: [
          BoxShadow(
            color: CupertinoColors.black.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SizedBox(height: 216, child: child),
    );
  }
}
