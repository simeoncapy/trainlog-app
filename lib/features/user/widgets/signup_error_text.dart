import 'package:trainlog_app/features/user/signup_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';

/// The words for a [SignupError]; [serverMessage] is the server's own,
/// shown for [SignupError.server].
extension SignupErrorText on SignupError {
  String label(AppLocalizations loc, String? serverMessage) => switch (this) {
    SignupError.unreachable => loc.errorCreationAccountUnreachable,
    SignupError.loginFailed => loc.errorCreationAccountLogin,
    SignupError.server => serverMessage ?? loc.errorCreationAccount,
    SignupError.generic => loc.errorCreationAccount,
  };
}
