import 'package:flutter/material.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';

/// A non-blocking, full-area loading cue: a translucent gray scrim with a
/// centered pill (spinner + label).
///
/// The whole overlay ignores pointer events, so the app underneath stays
/// interactive while the heavy loading runs on background threads. It is meant
/// to sit inside a `Stack` as the top-most layer (hence [Positioned.fill]),
/// instead of replacing the app with a full-screen loader.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    return Positioned.fill(
      child: IgnorePointer(
        child: ColoredBox(
          color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.dataLoading,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}