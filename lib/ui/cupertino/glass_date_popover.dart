import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:trainlog_app/ui/tokens/app_colors.dart';

/// iOS: the graphical calendar of the compact date picker, in a popover
/// card. Tapping a day picks it and closes; tapping outside cancels.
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
    barrierColor: const Color(0x14000000),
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

/// iOS: a wheel picker in a bottom card, as the Calendar app's: a glass ✕,
/// the [title] and an amber ✓ above the wheels. Resolves to the value the
/// wheels show when ✓ is tapped, null on ✕ or a tap outside.
Future<T?> _showWheelSheet<T>(
  BuildContext context, {
  required String title,
  required T initial,
  required Widget Function(ValueChanged<T> onChanged) wheels,
}) {
  var value = initial;
  final material = MaterialLocalizations.of(context);
  return showCupertinoModalPopup<T>(
    context: context,
    useRootNavigator: true,
    builder: (ctx) {
      final label = CupertinoColors.label.resolveFrom(ctx);
      return SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          decoration: ShapeDecoration(
            color: CupertinoColors.systemBackground.resolveFrom(ctx),
            shape: const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(32)),
            ),
            shadows: [
              BoxShadow(
                color: CupertinoColors.black.withValues(alpha: 0.2),
                blurRadius: 30,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  lg.GlassIconButton(
                    icon: Icon(CupertinoIcons.xmark, size: 17, color: label),
                    size: 40,
                    useOwnLayer: true,
                    quality: lg.GlassQuality.premium,
                    semanticLabel: material.cancelButtonLabel,
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        color: label,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: material.okButtonLabel,
                    child: GestureDetector(
                      key: const ValueKey('wheel-sheet-done'),
                      onTap: () => Navigator.of(ctx).pop(value),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: CupertinoTheme.of(ctx).primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          CupertinoIcons.checkmark,
                          size: 18,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(height: 216, child: wheels((v) => value = v)),
            ],
          ),
        ),
      );
    },
  );
}

/// iOS: picks a time of day on wheels (24-hour clock when the device uses
/// it). Only the hour and minute of the result count.
Future<DateTime?> showGlassTimeWheel(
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
    wheels: (onChanged) => CupertinoDatePicker(
      mode: CupertinoDatePickerMode.time,
      initialDateTime: initial,
      use24hFormat: h24,
      onDateTimeChanged: onChanged,
    ),
  );
}

/// iOS: picks a day and a time on wheels, e.g. an actual time that may be
/// on another day than the scheduled one.
Future<DateTime?> showGlassDateTimeWheel(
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
    wheels: (onChanged) => CupertinoDatePicker(
      mode: CupertinoDatePickerMode.dateAndTime,
      initialDateTime: initial,
      use24hFormat: h24,
      onDateTimeChanged: onChanged,
    ),
  );
}

/// iOS: picks a duration in hours and minutes on wheels.
Future<Duration?> showGlassDurationWheel(
  BuildContext context, {
  required String title,
  required Duration initial,
}) {
  return _showWheelSheet<Duration>(
    context,
    title: title,
    initial: initial,
    wheels: (onChanged) => CupertinoTimerPicker(
      mode: CupertinoTimerPickerMode.hm,
      initialTimerDuration: initial,
      onTimerDurationChanged: onChanged,
    ),
  );
}
