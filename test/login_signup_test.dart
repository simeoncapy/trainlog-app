import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/features/user/auth_validation.dart';
import 'package:trainlog_app/features/user/cupertino/instance_selector_cupertino.dart';
import 'package:trainlog_app/features/user/cupertino/login_cupertino_view.dart';
import 'package:trainlog_app/features/user/cupertino/signup_cupertino_view.dart';
import 'package:trainlog_app/features/user/instance_controller.dart';
import 'package:trainlog_app/features/user/login_controller.dart';
import 'package:trainlog_app/features/user/login_page.dart';
import 'package:trainlog_app/features/user/material/login_material_view.dart';
import 'package:trainlog_app/features/user/material/signup_material_view.dart';
import 'package:trainlog_app/features/user/signup_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

import 'fake_trainlog_server.dart';

late SettingsProvider _settings;
late TrainlogProvider _trainlog;

Future<void> _providers(WidgetTester t) async {
  await t.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    _settings = SettingsProvider();
    await _settings.ready;
    final client = TrainlogHttpClient()
      ..dio.httpClientAdapter = FakeAdapter(fakeServer(signedIn: () => false));
    _trainlog = TrainlogProvider(client: client);
  });
}

Future<void> _pump(WidgetTester t, DesignLanguage design, Widget home) async {
  AppPlatform.debugDesignOverride = design;
  // Wide enough for the test font's wide glyphs in the Material rows.
  t.view.physicalSize = const Size(1800, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await _providers(t);
  await t.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: _settings),
        ChangeNotifierProvider<TrainlogProvider>.value(value: _trainlog),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await t.pump();
}

void main() {
  tearDown(() => AppPlatform.debugDesignOverride = null);

  group('AuthValidation', () {
    test('checks each field, top to bottom', () {
      expect(AuthValidation.email(''), AuthFieldError.emailRequired);
      expect(AuthValidation.email('nope'), AuthFieldError.emailInvalid);
      expect(AuthValidation.email(' a@b.fr '), isNull);
      expect(AuthValidation.username('  '), AuthFieldError.usernameRequired);
      expect(AuthValidation.password(''), AuthFieldError.passwordRequired);
      expect(
        AuthValidation.first(
          withEmail: false,
          email: '',
          username: 'lea',
          password: '',
        ),
        AuthFieldError.passwordRequired,
      );
      expect(
        AuthValidation.first(
          withEmail: true,
          email: '',
          username: '',
          password: '',
        ),
        AuthFieldError.emailRequired,
      );
    });
  });

  group('LoginController', () {
    testWidgets('a refused password fails with the reason', (t) async {
      await _providers(t);
      final c = LoginController(auth: _trainlog, settings: _settings);
      late bool ok;
      await t.runAsync(() async => ok = await c.login('alice', 'wrong'));
      expect(ok, isFalse);
      expect(c.failed, isTrue);
      expect(c.loggingIn, isFalse);
    });
  });

  group('Login page', () {
    for (final design in DesignLanguage.values) {
      testWidgets('${design.name}: its own view', (t) async {
        await _pump(t, design, const LoginPage());
        final isMaterial = design == DesignLanguage.material;
        expect(
          find.byType(LoginMaterialView),
          isMaterial ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(LoginCupertinoView),
          isMaterial ? findsNothing : findsOneWidget,
        );
        expect(find.text('Log in'), findsWidgets);
      });
    }

    testWidgets('iOS: an empty password is said under the fields', (t) async {
      await _pump(t, DesignLanguage.cupertino, const LoginPage());
      await t.enterText(find.byType(CupertinoTextField).first, 'alice');
      await t.tap(find.byKey(const ValueKey('auth-submit')));
      await t.pump();
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('iOS: the instance row opens the glass sheet', (t) async {
      await _pump(t, DesignLanguage.cupertino, const LoginPage());
      await t.ensureVisible(find.byType(InstanceSelectorCupertino));
      await t.pumpAndSettle();
      await t.tap(find.byType(InstanceSelectorCupertino));
      await t.pumpAndSettle();
      expect(find.byType(InstanceSheetCupertino), findsOneWidget);
      final c = Provider.of<InstanceController>(
        t.element(find.byType(InstanceSheetCupertino)),
        listen: false,
      );
      await t.tap(find.text('Custom instance'));
      await t.pump();
      expect(c.selected, InstanceType.user);
    });
  });

  group('Sign-up page', () {
    for (final design in DesignLanguage.values) {
      testWidgets('${design.name}: its own view', (t) async {
        await _pump(t, design, const SignupPage());
        final isMaterial = design == DesignLanguage.material;
        expect(
          find.byType(SignupMaterialView),
          isMaterial ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(SignupCupertinoView),
          isMaterial ? findsNothing : findsOneWidget,
        );
        // Lets the anti-bot challenge's request time out.
        await t.pump(const Duration(minutes: 1));
      });
    }

    testWidgets('iOS: a wrong email is said under the fields', (t) async {
      await _pump(t, DesignLanguage.cupertino, const SignupPage());
      await t.enterText(find.byType(CupertinoTextField).first, 'nope');
      await t.tap(find.byKey(const ValueKey('auth-submit')));
      await t.pump();
      expect(find.text('Enter a valid email'), findsOneWidget);
      await t.pump(const Duration(minutes: 1));
    });
  });
}
