import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:trainlog_app/ui/tokens/app_theme.dart';

/// Title above an inset group of the login pages: Space Grotesk bold in
/// amber, as written (no capitals), like the trip form's section titles.
class AuthSectionTitle extends StatelessWidget {
  const AuthSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleMedium
            ?.merge(AppTheme.displayFont)
            .copyWith(color: theme.colorScheme.primary, letterSpacing: 0),
      ),
    );
  }
}
