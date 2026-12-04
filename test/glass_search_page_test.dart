import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/features/trips_add/cupertino/widgets/glass_search_page.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

void main() {
  setUp(() => AppPlatform.debugDesignOverride = DesignLanguage.cupertino);
  tearDown(() => AppPlatform.debugDesignOverride = null);

  const hint = 'No station found';

  /// Opens the search; each query is answered when the test completes the
  /// completer [answers] holds for it.
  Future<void> open(
    WidgetTester t,
    Map<String, Completer<List<String>>> answers,
  ) async {
    late BuildContext context;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const Scaffold();
          },
        ),
      ),
    );
    unawaited(
      showGlassSearchPage<String>(
        context,
        placeholder: 'Search',
        search: (query) =>
            (answers[query] ??= Completer<List<String>>()).future,
        title: (s) => s,
        emptyHint: hint,
        pickOnSubmit: false,
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the empty hint is not shown above results', (t) async {
    final answers = <String, Completer<List<String>>>{};
    await open(t, answers);

    // The first search has not answered yet: nothing is known.
    expect(find.text(hint), findsNothing);

    answers['']!.complete(['Lyon Part-Dieu', 'Lyon Perrache']);
    await t.pump();
    expect(find.text('Lyon Part-Dieu'), findsOneWidget);
    expect(find.text(hint), findsNothing);
  });

  testWidgets('the empty hint shows once a search found nothing', (t) async {
    final answers = <String, Completer<List<String>>>{};
    await open(t, answers);
    answers['']!.complete(['Lyon Part-Dieu']);
    await t.pump();

    // While the search runs: the spinner, not the hint.
    await t.enterText(find.byType(CupertinoTextField), 'zz');
    await t.pump();
    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    expect(find.text(hint), findsNothing);

    answers['zz']!.complete(const []);
    await t.pump();
    expect(find.byType(CupertinoActivityIndicator), findsNothing);
    expect(find.text('Lyon Part-Dieu'), findsNothing);
    expect(find.text(hint), findsOneWidget);

    // Results again: the hint goes.
    answers['Ly'] = Completer()..complete(['Lyon Part-Dieu']);
    await t.enterText(find.byType(CupertinoTextField), 'Ly');
    await t.pump();
    await t.pump();
    expect(find.text('Lyon Part-Dieu'), findsOneWidget);
    expect(find.text(hint), findsNothing);
  });

  testWidgets('nothing around at all: the hint, without typing', (t) async {
    final answers = <String, Completer<List<String>>>{};
    await open(t, answers);
    answers['']!.complete(const []);
    await t.pump();
    expect(find.text(hint), findsOneWidget);
  });
}
