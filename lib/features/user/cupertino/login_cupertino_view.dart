import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Material, MaterialType, Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/features/user/cupertino/auth_section_title.dart';
import 'package:trainlog_app/features/user/login_controller.dart';
import 'package:trainlog_app/features/user/signup_page.dart';
import 'package:trainlog_app/features/user/widgets/auth_form.dart';
import 'package:trainlog_app/features/user/widgets/instance_selector_widget.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/widgets/footer.dart';

/// The login page on iOS: the logo, the welcome as a large Space Grotesk
/// title, the fields in an inset group with a glass "Log in" capsule (a
/// spinner in its place while logging in, the failure in red under it), the
/// instance as a one-row group, then "New here? Create an account" and the
/// footer pinned at the bottom.
class LoginCupertinoView extends StatelessWidget {
  const LoginCupertinoView({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final login = context.watch<LoginController>();
    final text = Theme.of(context).textTheme;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return CupertinoPageScaffold(
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AbsorbPointer(
                absorbing: login.loggingIn,
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 280,
                                maxHeight: 88,
                              ),
                              child: Image.asset(
                                'assets/logo/wide_cutted.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            loc.loginWelcomeBack,
                            textAlign: TextAlign.center,
                            style: CupertinoTheme.of(
                              context,
                            ).textTheme.navLargeTitleTextStyle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            loc.loginSubtitle,
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(
                              color: secondary,
                              letterSpacing: 0,
                            ),
                          ),
                          const SizedBox(height: 28),
                          AuthForm(
                            type: AuthFormType.login,
                            busy: login.loggingIn,
                            onSubmitted: (result) =>
                                login.login(result.username, result.password),
                          ),
                          if (login.failed)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                              child: Text(
                                [
                                  loc.connectionError,
                                  if (login.errorDetail case final d?
                                      when d.isNotEmpty)
                                    d,
                                ].join('\n'),
                                textAlign: TextAlign.center,
                                style: text.bodySmall?.copyWith(
                                  color: CupertinoColors.systemRed.resolveFrom(
                                    context,
                                  ),
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          AuthSectionTitle(loc.changeInstance),
                          const InstanceSelectorWidget(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        loc.loginNewHere,
                        style: text.bodyMedium?.copyWith(
                          color: secondary,
                          letterSpacing: 0,
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: const Size(44, 44),
                        onPressed: login.loggingIn
                            ? null
                            : () => Navigator.of(context).push(
                                CupertinoPageRoute<void>(
                                  builder: (_) => const Material(
                                    type: MaterialType.transparency,
                                    child: SignupPage(),
                                  ),
                                ),
                              ),
                        child: Text(
                          loc.createAccountButton,
                          style: text.bodyMedium?.copyWith(
                            color: CupertinoTheme.of(context).primaryColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Footer(displayInstance: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
