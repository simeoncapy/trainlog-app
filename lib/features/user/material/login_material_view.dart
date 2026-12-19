import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/features/user/signup_page.dart';
import 'package:trainlog_app/features/user/widgets/instance_selector_widget.dart';
import 'package:trainlog_app/features/user/login_controller.dart';
import 'package:trainlog_app/features/user/widgets/auth_form.dart';
import 'package:trainlog_app/widgets/divider_with_widget.dart';
import 'package:trainlog_app/widgets/footer.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';

/// The login page on Android: logo, welcome, the form, the instance card,
/// and "New here?" with the footer pinned at the bottom.
class LoginMaterialView extends StatefulWidget {
  const LoginMaterialView({super.key});

  @override
  State<LoginMaterialView> createState() => _LoginMaterialViewState();
}

class _LoginMaterialViewState extends State<LoginMaterialView> {
  Future<void> _onLogin(BuildContext context, AuthResult result, LoginController login) async {
    final loc = AppLocalizations.of(context)!;
    final success = await login.login(result.username, result.password);
    if (!mounted || success || !login.failed) return;
    final detail = login.errorDetail;
    AdaptiveInformationMessage.showInfo(
      detail == null ? loc.connectionError : '${loc.connectionError} $detail',
      replace: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final login = context.watch<LoginController>();
    final loggingIn = login.loggingIn;
    final theme = Theme.of(context);

    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            AbsorbPointer(
              absorbing: loggingIn,
              child: Column(
                children: [
                  // Scrollable form area
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Logo
                              Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 320, maxHeight: 100),
                                  child: Image.asset(
                                    'assets/logo/wide_cutted.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),

                              // Welcome heading
                              Text(
                                loc.loginWelcomeBack,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                loc.loginSubtitle,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 32),

                              // Auth form (username + password + login button)
                              AuthForm(
                                type: AuthFormType.login,
                                onSubmitted: (result) => _onLogin(context, result, login),
                              ),
                              const SizedBox(height: 24),

                              // Divider with "Change instance"
                              DividerWithText(text: loc.changeInstance),
                              const SizedBox(height: 16),

                              // Instance selector (handles its own bottom sheet)
                              const InstanceSelectorWidget(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Pinned bottom: New here? + Footer
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              loc.loginNewHere,
                              style: theme.textTheme.bodyMedium,
                            ),
                            TextButton(
                              onPressed: loggingIn
                                  ? null
                                  : () => Navigator.of(context).push(
                                        MaterialPageRoute(builder: (_) => const SignupPage()),
                                      ),
                              child: Text(loc.createAccountButton),
                            ),
                          ],
                        ),
                        const Footer(displayInstance: false),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Loading overlay
            if (loggingIn)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
