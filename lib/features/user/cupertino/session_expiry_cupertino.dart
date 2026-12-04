import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/user/re_login_controller.dart';
import 'package:trainlog_app/features/user/widgets/auth_form.dart';
import 'package:trainlog_app/features/user/widgets/re_login_failure_text.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';

/// The "Session expired" strip on iOS: amber under the status bar, a
/// cloud symbol, the reason, and "Log in" in bold.
class SessionExpiredBannerCupertino extends StatelessWidget {
  const SessionExpiredBannerCupertino({super.key, required this.onLogIn});

  final VoidCallback onLogIn;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppColors.navy,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    );
    return ColoredBox(
      color: AppColors.amber,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 4, 0),
          child: Row(
            children: [
              const Icon(
                CupertinoIcons.cloud_bolt,
                size: 18,
                color: AppColors.navy,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(loc.sessionExpiredBanner, style: style)),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(44, 40),
                onPressed: onLogIn,
                child: Text(
                  loc.loginButton,
                  style: style?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The placeholder of a server page while the session is expired, on iOS:
/// a cloud symbol, the reason, and "Log in" as a glass capsule.
class SessionExpiredPlaceholderCupertino extends StatelessWidget {
  const SessionExpiredPlaceholderCupertino({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.cloud_bolt, size: 48, color: secondary),
              const SizedBox(height: 12),
              Text(
                loc.sessionExpiredWebPage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: secondary,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 20),
              LiquidGlass(
                padding: const EdgeInsets.all(4),
                child: GlassPrimaryButton(
                  label: loc.loginButton,
                  icon: CupertinoIcons.arrow_right_circle,
                  filled: false,
                  onPressed: () =>
                      context.read<TrainlogProvider>().requestLogin(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The "Session expired" sheet on iOS: the title in Space Grotesk, why,
/// the server's address, the form with the username locked and a glass
/// "Log in" capsule (a spinner while it runs), the reason in red, then
/// "Continue offline" as a plain text button. Pops true once logged in.
class LogInAgainSheetCupertino extends StatelessWidget {
  const LogInAgainSheetCupertino({super.key});

  Future<void> _submit(BuildContext context, AuthResult result) async {
    final navigator = Navigator.of(context);
    final ok = await context.read<ReLoginController>().submit(result.password);
    // The sheet may have been closed while the request ran: popping then
    // would close whatever route is now on top.
    if (!context.mounted) return;
    if (ok) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final reLogin = context.watch<ReLoginController>();
    final text = Theme.of(context).textTheme;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final error = reLogin.failure?.label(loc);

    // While the request runs, the back button and a tap outside must not
    // close the sheet under it.
    return PopScope(
      canPop: !reLogin.busy,
      child: Padding(
        // Move above the keyboard.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                loc.sessionExpiredTitle,
                textAlign: TextAlign.center,
                style: AppTheme.displayFont.copyWith(
                  fontSize: text.titleLarge?.fontSize,
                  color: label,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                loc.sessionExpiredMessage,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: label,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                reLogin.instanceUrl,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall
                    ?.merge(AppTheme.monoFont)
                    .copyWith(color: secondary),
              ),
              const SizedBox(height: 20),
              AbsorbPointer(
                absorbing: reLogin.busy,
                child: AuthForm(
                  type: AuthFormType.login,
                  usernameReadOnly: true,
                  busy: reLogin.busy,
                  onSubmitted: (result) => _submit(context, result),
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(
                    error,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(
                      color: CupertinoColors.systemRed.resolveFrom(context),
                      letterSpacing: 0,
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              CupertinoButton(
                onPressed: reLogin.busy
                    ? null
                    : () => Navigator.of(context).pop(false),
                child: Text(
                  loc.sessionExpiredContinueOffline,
                  style: text.bodyLarge?.copyWith(
                    color: secondary,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
