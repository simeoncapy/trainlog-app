import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';

/// The words for a [ReLoginFailure].
extension ReLoginFailureText on ReLoginFailure {
  String label(AppLocalizations loc) => switch (this) {
    ReLoginFailure.credentials => loc.sessionExpiredWrongPassword,
    ReLoginFailure.network => loc.sessionExpiredNetworkError,
  };
}
