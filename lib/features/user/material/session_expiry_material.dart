import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/user/re_login_controller.dart';
import 'package:trainlog_app/features/user/widgets/auth_form.dart';
import 'package:trainlog_app/features/user/widgets/re_login_failure_text.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';

/// The placeholder of a server page while the session is expired, on
/// Android: an icon, the reason and a filled "Log in" button.
class SessionExpiredPlaceholderMaterial extends StatelessWidget {
  const SessionExpiredPlaceholderMaterial({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(loc.sessionExpiredWebPage, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.read<TrainlogProvider>().requestLogin(),
              child: Text(loc.loginButton),
            ),
          ],
        ),
      ),
    );
  }
}

/// The "Session expired" strip on Android: amber, with a "Log in" button.
class SessionExpiredBannerMaterial extends StatelessWidget {
  final VoidCallback onLogIn;

  const SessionExpiredBannerMaterial({super.key, required this.onLogIn});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    const foreground = Colors.black87;

    // Same colours as ErrorBanner's warning.
    return Material(
      color: Colors.amber,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(
            children: [
              const Icon(Icons.cloud_off_outlined, size: 20, color: foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  loc.sessionExpiredBanner,
                  style: const TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              TextButton(
                onPressed: onLogIn,
                style: TextButton.styleFrom(foregroundColor: foreground),
                child: Text(
                  loc.loginButton,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The "Session expired" sheet on Android: the form with the username
/// locked, a progress bar while it runs, the reason in red, and "Continue
/// offline". Pops true once logged in.
class LogInAgainSheetMaterial extends StatelessWidget {
  const LogInAgainSheetMaterial({super.key});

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
    final theme = Theme.of(context);
    final reLogin = context.watch<ReLoginController>();
    final instanceUrl = reLogin.instanceUrl;
    final error = reLogin.failure?.label(loc);

    // While the request runs, the back button and a tap outside must not
    // close the sheet under it.
    return PopScope(
      canPop: !reLogin.busy,
      child: Padding(
        // Move above the keyboard.
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.sessionExpiredTitle,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(loc.sessionExpiredMessage, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  instanceUrl,
                  style: theme.textTheme.bodySmall
                      ?.merge(AppTheme.monoFont)
                      .copyWith(color: theme.colorScheme.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 20),
                AbsorbPointer(
                  absorbing: reLogin.busy,
                  child: AuthForm(
                    type: AuthFormType.login,
                    usernameReadOnly: true,
                    onSubmitted: (result) => _submit(context, result),
                  ),
                ),
                if (reLogin.busy) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: reLogin.busy ? null : () => Navigator.of(context).pop(false),
                  child: Text(loc.sessionExpiredContinueOffline),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
