import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/app/app_globals.dart';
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
import 'package:trainlog_app/features/user/signup_controller.dart';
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
        scaffoldMessengerKey: rootScaffoldMessengerKey,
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

/// A login the server always refuses, with [detail] as its reason.
class _RefusedLogin extends LoginController {
  _RefusedLogin(this.detail) : super(auth: _trainlog, settings: _settings);

  String? detail;

  @override
  bool get failed => true;

  @override
  String? get errorDetail => detail;

  @override
  Future<bool> login(String username, String password) async => false;
}

/// A sign-up whose request ends when the test says so.
class _SlowSignup extends SignupController {
  _SlowSignup() : super(auth: _trainlog, settings: _settings);

  final done = Completer<bool>();
  bool _busy = false;

  @override
  bool get signingUp => _busy;

  @override
  Future<bool> signup({
    required String email,
    required String username,
    required String password,
  }) async {
    _busy = true;
    notifyListeners();
    final ok = await done.future;
    _busy = false;
    notifyListeners();
    return ok;
  }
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

    testWidgets('Android: a refusal is one snack bar, replaced by the next', (
      t,
    ) async {
      await _providers(t);
      final login = _RefusedLogin(null);
      addTearDown(login.dispose);
      await _pump(
        t,
        DesignLanguage.material,
        ChangeNotifierProvider<LoginController>.value(
          value: login,
          child: const LoginMaterialView(),
        ),
      );
      final loc = AppLocalizations.of(t.element(find.byType(LoginMaterialView)))!;

      Future<void> submit() async {
        await t.enterText(find.byType(TextFormField).first, 'alice');
        await t.enterText(find.byType(TextFormField).last, 'wrong');
        await t.tap(find.widgetWithText(FilledButton, 'Log in'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 750));
      }

      // No reason from the server: the message alone, without a space left
      // after it.
      await submit();
      expect(find.widgetWithText(SnackBar, loc.connectionError), findsOneWidget);

      // A second try replaces the message instead of queueing behind it.
      login.detail = 'Wrong password';
      await submit();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.widgetWithText(SnackBar, '${loc.connectionError} Wrong password'),
        findsOneWidget,
      );
      await t.pumpAndSettle(const Duration(seconds: 5));
    });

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

    testWidgets('iOS: no way back while signing up; closed under the '
        'request, nothing else is popped', (t) async {
      await _pump(t, DesignLanguage.cupertino, const Text('Login'));
      final signup = _SlowSignup();
      addTearDown(signup.dispose);
      final navigator = t.state<NavigatorState>(find.byType(Navigator));
      final route = CupertinoPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<SignupController>.value(
          value: signup,
          child: const Material(child: SignupCupertinoView()),
        ),
      );
      unawaited(navigator.push(route));
      await t.pumpAndSettle();
      expect(route.popGestureEnabled, isTrue);

      final fields = find.byType(CupertinoTextField);
      await t.enterText(fields.at(0), 'alice@example.org');
      await t.enterText(fields.at(1), 'alice');
      await t.enterText(fields.at(2), 'a-long-secret');
      await t.tap(find.byKey(const ValueKey('auth-submit')));
      await t.pump();
      expect(signup.signingUp, isTrue);

      // Neither the edge swipe nor a system back closes the page.
      expect(route.popGestureEnabled, isFalse);
      expect(await navigator.maybePop(), isTrue);
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(SignupCupertinoView), findsOneWidget);

      // Removed all the same: the answer must not pop the login page.
      navigator.pop();
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(SignupCupertinoView), findsNothing);
      signup.done.complete(true);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(t.takeException(), isNull);
      expect(find.text('Login'), findsOneWidget);

      await t.pump(const Duration(minutes: 1));
    });
  });
}
