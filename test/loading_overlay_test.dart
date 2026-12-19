import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/widgets/loading_overlay.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Stack(children: [child])),
      );

  testWidgets('shows a spinner and the localized loading label', (t) async {
    await t.pumpWidget(wrap(const LoadingOverlay()));

    final label = AppLocalizations.of(t.element(find.byType(LoadingOverlay)))!
        .dataLoading;

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(label), findsOneWidget);
  });

  testWidgets('sits inside a Positioned.fill and ignores pointer events', (
    t,
  ) async {
    await t.pumpWidget(wrap(const LoadingOverlay()));

    // The overlay is meant to be the top-most, filling layer of a Stack.
    expect(
      find.descendant(
        of: find.byType(LoadingOverlay),
        matching: find.byType(Positioned),
      ),
      findsOneWidget,
    );

    // Pointer events must fall through to the app underneath.
    final ignorePointer = t.widget<IgnorePointer>(
      find.descendant(
        of: find.byType(LoadingOverlay),
        matching: find.byType(IgnorePointer),
      ),
    );
    expect(ignorePointer.ignoring, isTrue);
  });
}