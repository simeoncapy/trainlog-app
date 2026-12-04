import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show Material, MaterialLocalizations, MaterialType, Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/about/privacy_tab.dart';
import 'package:trainlog_app/features/user/signup_controller.dart';
import 'package:trainlog_app/features/user/widgets/auth_form.dart';
import 'package:trainlog_app/features/user/widgets/signup_error_text.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/widgets/footer.dart';

/// The sign-up page on iOS: a glass back button, the logo and the large
/// title, the fields in an inset group (the email's note as its footer)
/// with a glass "Create account" capsule (a spinner while it runs, and
/// "Verifying…" during the anti-bot check), the error in red, the privacy
/// policy link, and the footer.
class SignupCupertinoView extends StatelessWidget {
  const SignupCupertinoView({super.key});

  void _openPrivacy(BuildContext context) {
    final trainlog = context.read<TrainlogProvider>();
    final language = Localizations.localeOf(context).languageCode;
    final url = Uri.parse('${trainlog.instanceUrl}/privacy/$language');
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => Material(
          type: MaterialType.transparency,
          child: _PrivacyPage(url: url),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final signup = context.watch<SignupController>();
    final text = Theme.of(context).textTheme;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final error = signup.error?.label(loc, signup.serverMessage);
    final navigator = Navigator.of(context);

    // No back swipe while the account is being created: the page would
    // close under the request.
    return PopScope(
      canPop: !signup.signingUp,
      child: CupertinoPageScaffold(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: CupertinoIcons.chevron_back,
                      shadow: false,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: signup.signingUp
                          ? null
                          : () => navigator.maybePop(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AbsorbPointer(
                  absorbing: signup.signingUp,
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 240,
                                  maxHeight: 72,
                                ),
                                child: Image.asset(
                                  'assets/logo/wide_cutted.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              loc.createAccountTitle,
                              textAlign: TextAlign.center,
                              style: CupertinoTheme.of(
                                context,
                              ).textTheme.navLargeTitleTextStyle,
                            ),
                            const SizedBox(height: 24),
                            AuthForm(
                              type: AuthFormType.createAccount,
                              busy: signup.signingUp,
                              onSubmitted: (result) async {
                                final ok = await signup.signup(
                                  email: result.email!,
                                  username: result.username,
                                  password: result.password,
                                );
                                if (ok && context.mounted) navigator.pop();
                              },
                            ),
                            if (signup.verifying)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(
                                  loc.createAccountVerifying,
                                  textAlign: TextAlign.center,
                                  style: text.bodySmall?.copyWith(
                                    color: secondary,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                            if (error != null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  0,
                                ),
                                child: Text(
                                  error,
                                  textAlign: TextAlign.center,
                                  style: text.bodySmall?.copyWith(
                                    color: CupertinoColors.systemRed
                                        .resolveFrom(context),
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            _PrivacyNote(onOpen: () => _openPrivacy(context)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Footer(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "By signing up, you agree to our Privacy Policy." in grey, the policy's
/// name in amber, underlined, with an arrow: the whole line opens it.
class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final base = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: CupertinoColors.secondaryLabel.resolveFrom(context),
      letterSpacing: 0,
    );
    final amber = CupertinoTheme.of(context).primaryColor;
    final link = base?.copyWith(
      color: amber,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: amber,
    );
    final sentence = loc.createAccountPrivacyPolicy;
    final name = loc.createAccountPrivacyPolicyLink;
    final at = sentence.indexOf(name);
    final arrow = WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.only(left: 3),
        child: Icon(CupertinoIcons.arrow_up_right, size: 14, color: amber),
      ),
    );
    final spans = at < 0
        // The name is not in the sentence: the whole sentence is the link.
        ? [TextSpan(text: sentence, style: link), arrow]
        : [
            TextSpan(text: sentence.substring(0, at)),
            TextSpan(text: name, style: link),
            arrow,
            TextSpan(text: sentence.substring(at + name.length)),
          ];
    return Semantics(
      link: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text.rich(
            TextSpan(style: base, children: spans),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

/// The instance's privacy policy, pushed from the sign-up page: a glass
/// back button over the policy.
class _PrivacyPage extends StatelessWidget {
  const _PrivacyPage({required this.url});

  final Uri url;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Row(
                children: [
                  GlassIconButton(
                    icon: CupertinoIcons.chevron_back,
                    shadow: false,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  MediaQuery.paddingOf(context).bottom + 16,
                ),
                child: PrivacyHtmlTab(url: url),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
