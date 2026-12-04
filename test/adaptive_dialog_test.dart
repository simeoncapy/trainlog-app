import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  Future<BuildContext> host(WidgetTester t) async {
    late BuildContext ctx;
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold();
          },
        ),
      ),
    );
    return ctx;
  }

  List<AdaptiveDialogAction> deleteActions() => const [
    AdaptiveDialogAction(
      label: 'Delete',
      result: AdaptiveDialogResult.primary,
      isDestructive: true,
    ),
    AdaptiveDialogAction(
      label: 'Cancel',
      result: AdaptiveDialogResult.cancelled,
      isDefault: true,
    ),
  ];

  testWidgets('iOS: a destructive confirmation is an action sheet', (t) async {
    AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
    final ctx = await host(t);

    final result = AdaptiveDialog.show(
      context: ctx,
      title: 'Delete trip?',
      message: 'This cannot be undone.',
      useActionSheetOnIOS: true,
      barrierDismissible: true,
      actions: deleteActions(),
    );
    await t.pumpAndSettle();

    // The package's Liquid Glass sheet, Cancel as its own last button.
    expect(find.text('Delete trip?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(await result, AdaptiveDialogResult.primary);
  });

  testWidgets('iOS: Cancel on the action sheet is a cancellation', (t) async {
    AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
    final ctx = await host(t);

    final result = AdaptiveDialog.show(
      context: ctx,
      title: 'Delete trip?',
      message: 'This cannot be undone.',
      useActionSheetOnIOS: true,
      actions: deleteActions(),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(await result, AdaptiveDialogResult.cancelled);
  });

  testWidgets('iOS: an alert returns the action pressed', (t) async {
    AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
    final ctx = await host(t);

    final result = AdaptiveDialog.confirm(context: ctx, message: 'Sure?');
    await t.pumpAndSettle();
    expect(find.text('Sure?'), findsOneWidget);
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(await result, isTrue);
  });

  testWidgets('Android: the same call is a Material alert', (t) async {
    AppPlatform.debugDesignOverride = DesignLanguage.material;
    final ctx = await host(t);

    final result = AdaptiveDialog.show(
      context: ctx,
      title: 'Delete trip?',
      message: 'This cannot be undone.',
      useActionSheetOnIOS: true,
      actions: deleteActions(),
    );
    await t.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(await result, AdaptiveDialogResult.cancelled);
  });

  testWidgets('iOS: confirmDelete is the Delete / Cancel action sheet', (
    t,
  ) async {
    AppPlatform.debugDesignOverride = DesignLanguage.cupertino;
    final ctx = await host(t);

    var result = AdaptiveDialog.confirmDelete(
      context: ctx,
      title: 'Delete all',
      message: 'This cannot be undone.',
      confirmLabel: 'Material only',
    );
    await t.pumpAndSettle();
    expect(find.text('Delete all'), findsOneWidget);
    expect(find.text('Material only'), findsNothing);
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(await result, isTrue);

    result = AdaptiveDialog.confirmDelete(
      context: ctx,
      title: 'Delete all',
      message: 'This cannot be undone.',
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(await result, isFalse);
  });

  /// A page pushed on the root navigator, which can then always pop (the
  /// iOS settings, Geolog and trip form pages).
  Future<BuildContext> pushedPage(WidgetTester t) async {
    final root = await host(t);
    late BuildContext page;
    unawaited(
      Navigator.of(root, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => Builder(
            builder: (c) {
              page = c;
              return const Scaffold(body: Text('Pushed page'));
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return page;
  }

  for (final design in DesignLanguage.values) {
    group('${design.name}:', () {
      setUp(() => AppPlatform.debugDesignOverride = design);

      testWidgets('a page pushed on the root navigator shows its dialogs', (
        t,
      ) async {
        final page = await pushedPage(t);
        expect(Navigator.of(page, rootNavigator: true).canPop(), isTrue);

        final confirmed = AdaptiveDialog.confirm(
          context: page,
          message: 'Clear the cache?',
        );
        await t.pumpAndSettle();
        expect(find.text('Clear the cache?'), findsOneWidget);
        await t.tap(find.text('OK'));
        await t.pumpAndSettle();
        expect(await confirmed, isTrue);
        // The dialog closed, not the page under it.
        expect(find.text('Pushed page'), findsOneWidget);

        final deleted = AdaptiveDialog.confirmDelete(
          context: page,
          message: 'Delete the note?',
        );
        await t.pumpAndSettle();
        expect(find.text('Delete the note?'), findsOneWidget);
        await t.tap(find.text('Cancel'));
        await t.pumpAndSettle();
        expect(await deleted, isFalse);
      });

      testWidgets('an important message shows on a pushed page', (t) async {
        final page = await pushedPage(t);

        AdaptiveInformationMessage.show(
          page,
          'The server you are logged in to.',
          isImportant: true,
        );
        await t.pumpAndSettle();
        expect(find.text('The server you are logged in to.'), findsOneWidget);

        // A second one does not stack on it.
        AdaptiveInformationMessage.show(page, 'Again', isImportant: true);
        await t.pumpAndSettle();
        expect(find.text('Again'), findsNothing);

        await t.tap(find.text('OK'));
        await t.pumpAndSettle();
        expect(find.text('The server you are logged in to.'), findsNothing);
        expect(find.text('Pushed page'), findsOneWidget);
      });

      testWidgets('no dialog shows while another one is open', (t) async {
        final page = await pushedPage(t);

        final first = AdaptiveDialog.confirm(context: page, message: 'First?');
        await t.pumpAndSettle();
        expect(AdaptiveDialog.isDialogOnTop(page), isTrue);

        // Dropped at once, as a cancellation.
        expect(
          await AdaptiveDialog.confirm(context: page, message: 'Second?'),
          isFalse,
        );
        expect(
          await AdaptiveDialog.confirmDelete(context: page, message: 'Third?'),
          isFalse,
        );
        await t.pumpAndSettle();
        expect(find.text('First?'), findsOneWidget);
        expect(find.text('Second?'), findsNothing);
        expect(find.text('Third?'), findsNothing);

        await t.tap(find.text('OK'));
        await t.pumpAndSettle();
        expect(await first, isTrue);
        expect(AdaptiveDialog.isDialogOnTop(page), isFalse);
      });

      testWidgets('an action sheet counts as an open dialog', (t) async {
        final page = await pushedPage(t);

        final first = AdaptiveDialog.confirmDelete(
          context: page,
          message: 'Delete?',
        );
        await t.pumpAndSettle();
        expect(
          await AdaptiveDialog.confirm(context: page, message: 'Second?'),
          isFalse,
        );
        await t.tap(find.text('Cancel'));
        await t.pumpAndSettle();
        expect(await first, isFalse);
      });

      testWidgets('a bottom sheet shows its dialogs', (t) async {
        final root = await host(t);
        late BuildContext sheet;
        unawaited(
          showAdaptiveContentSheet<void>(
            context: root,
            useRootNavigator: true,
            builder: (c) {
              sheet = c;
              return const SizedBox(height: 200, child: Text('Trip details'));
            },
          ),
        );
        await t.pumpAndSettle();
        expect(AdaptiveDialog.isDialogOnTop(sheet), isFalse);

        final deleted = AdaptiveDialog.confirmDelete(
          context: sheet,
          message: 'Delete the trip?',
        );
        await t.pumpAndSettle();
        expect(find.text('Delete the trip?'), findsOneWidget);
        await t.tap(find.text('Cancel'));
        await t.pumpAndSettle();
        expect(await deleted, isFalse);
        expect(find.text('Trip details'), findsOneWidget);
      });
    });
  }
}
