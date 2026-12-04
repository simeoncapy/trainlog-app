import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/ui/cupertino/glass_date_popover.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

/// Opens a wheel popover from a button and keeps what it resolves to.
Future<List<T>> _open<T>(
  WidgetTester tester,
  Future<T> Function(BuildContext context) show,
) async {
  final results = <T>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Center(
          child: CupertinoButton(
            onPressed: () async => results.add(await show(context)),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

Future<void> _tapOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(10, 10));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => AppPlatform.debugDesignOverride = DesignLanguage.cupertino);
  tearDown(() => AppPlatform.debugDesignOverride = null);

  testWidgets('time wheels left as they are give the time proposed', (
    tester,
  ) async {
    final initial = DateTime(2026, 3, 10, 8, 5);
    final results = await _open(
      tester,
      (c) => showGlassTimeWheel(
        c,
        title: 'Arrival',
        initial: initial,
        use24h: true,
      ),
    );
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    await _tapOutside(tester);
    expect(results, [initial]);
  });

  testWidgets('time wheels moved give the time they show', (tester) async {
    final initial = DateTime(2026, 3, 10, 8, 5);
    final results = await _open(
      tester,
      (c) => showGlassTimeWheel(
        c,
        title: 'Arrival',
        initial: initial,
        use24h: true,
      ),
    );
    // The hour wheel, one row down.
    final wheels = tester.getCenter(find.byType(CupertinoDatePicker));
    await tester.dragFrom(wheels - const Offset(40, 0), const Offset(0, -40));
    await tester.pumpAndSettle();
    await _tapOutside(tester);
    expect(results.single.hour, isNot(8));
    expect(results.single.minute, 5);
  });

  testWidgets('date and time wheels left as they are give the proposal', (
    tester,
  ) async {
    final initial = DateTime(2026, 3, 10, 23, 50);
    final results = await _open(
      tester,
      (c) => showGlassDateTimeWheel(
        c,
        title: 'Actual time',
        initial: initial,
        use24h: true,
      ),
    );
    await _tapOutside(tester);
    expect(results, [initial]);
  });

  testWidgets('duration wheels left as they are give the proposal', (
    tester,
  ) async {
    const initial = Duration(hours: 1, minutes: 30);
    final results = await _open(
      tester,
      (c) => showGlassDurationWheel(c, title: 'Duration', initial: initial),
    );
    expect(find.byType(CupertinoTimerPicker), findsOneWidget);
    await _tapOutside(tester);
    expect(results, [initial]);
  });
}
