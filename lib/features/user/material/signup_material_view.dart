import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/features/about/privacy_tab.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/user/signup_controller.dart';
import 'package:trainlog_app/features/user/widgets/signup_error_text.dart';
import 'package:trainlog_app/features/user/widgets/auth_form.dart';
import 'package:trainlog_app/widgets/error_banner.dart';
import 'package:trainlog_app/widgets/footer.dart';

/// The sign-up page on Android: logo, the form, the privacy policy link,
/// the error banner, and the footer.
class SignupMaterialView extends StatefulWidget {
  const SignupMaterialView({super.key});

  @override
  State<SignupMaterialView> createState() => _SignupMaterialViewState();
}

class _SignupMaterialViewState extends State<SignupMaterialView> {
  Future<void> _onSignup(
    BuildContext context,
    AuthResult result,
    SignupController signup,
  ) async {
    final navigator = Navigator.of(context);
    final ok = await signup.signup(
      email: result.email!,
      username: result.username,
      password: result.password,
    );
    if (ok && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final signup = context.watch<SignupController>();
    final error = signup.error?.label(loc, signup.serverMessage);
    final locale = Localizations.localeOf(context);
    final languageCode = locale.languageCode;
    final trainlog = Provider.of<TrainlogProvider>(context, listen: false);

    return SafeArea(
      child: Scaffold(
        body: Center(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 30, right: 30, bottom: 10, top: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320, maxHeight: 100),
                  child: Image.asset(
                    'assets/logo/wide_cutted.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              Expanded(
                child: Stack(
                  children: [
                    // Main content
                    AbsorbPointer(
                      absorbing: signup.signingUp, // blocks taps while loading
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              loc.createAccountTitle,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 24),
                            AuthForm(
                              type: AuthFormType.createAccount,
                              onSubmitted: (result) => _onSignup(context, result, signup),
                            ),
                            SizedBox(height: 12),
                            TextButton(
                              onPressed: () {
                                // Handle Privacy Policy link press
                                // PrivacyHtmlTab(url: Uri.parse('${trainlog.instanceUrl}/privacy/$languageCode'))
                                showDialog<String>(
                                  context: context,
                                  builder: (BuildContext context) => Dialog.fullscreen(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: <Widget>[
                                        Expanded(
                                          child: SingleChildScrollView(
                                            child: Padding(
                                              padding: const EdgeInsets.all(16.0),
                                              child: PrivacyHtmlTab(url: Uri.parse('${trainlog.instanceUrl}/privacy/$languageCode')),
                                            ),
                                          ),
                                        ),                                        
                                        const SizedBox(height: 15),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
                                        ),
                                        const SizedBox(height: 15),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              child: Text(loc.createAccountPrivacyPolicy),
                            ),

                            if(error != null) ... [
                              const SizedBox(height: 16),
                              ErrorBanner(message: error)
                            ]
                          ],
                        ),
                      ),
                    ),

                    // Overlay (only covers the Expanded area)
                    if (signup.signingUp)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(),
                                if (signup.verifying) ...[
                                  const SizedBox(height: 16),
                                  Text(
                                    loc.createAccountVerifying,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12, top: 8, left: 16, right: 16),
                child: Column(
                  children: [                    
                    Footer(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
