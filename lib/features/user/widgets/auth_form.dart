import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/user/auth_validation.dart';
import 'package:trainlog_app/features/user/cupertino/auth_form_cupertino.dart';
import 'package:trainlog_app/features/user/material/auth_form_material.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';

enum AuthFormType { login, createAccount }

class AuthResult {
  final AuthFormType type;
  final String? email; // only set for create account
  final String username;
  final String password;

  AuthResult({
    required this.type,
    required this.username,
    required this.password,
    this.email,
  });
}

/// The login / sign-up fields (email, username, password) and their submit
/// button. The fields' state and the checks live here; each design draws
/// them in its own view ([AuthFormMaterial], [AuthFormCupertino]).
class AuthForm extends StatefulWidget {
  final AuthFormType type;
  final void Function(AuthResult) onSubmitted;

  /// If true (default), shows a submit button at the bottom of the form.
  /// Set to false when the form is placed inside a dialog and you want to
  /// trigger submission from the dialog action button instead.
  final bool showSubmitButton;

  /// Optional custom text for the submit button.
  final String? submitButtonText;

  /// Locks the username (prefilled with the saved one) and focuses the
  /// password, e.g. to log the same user back in after a session expiry.
  final bool usernameReadOnly;

  /// The submission is running: the iOS view shows a spinner in place of
  /// its button (the Material pages draw their own overlay).
  final bool busy;

  const AuthForm({
    super.key,
    required this.type,
    required this.onSubmitted,
    this.showSubmitButton = true,
    this.submitButtonText,
    this.usernameReadOnly = false,
    this.busy = false,
  });

  @override
  State<AuthForm> createState() => AuthFormState();
}

class AuthFormState extends State<AuthForm> {
  /// Set on the Material view's [Form], which checks each field under it;
  /// the iOS view has none and shows the first error under the fields.
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final passwordFocus = FocusNode();

  bool _obscure = true;
  AuthFieldError? _error;

  bool get obscure => _obscure;

  /// The first wrong field, after a submit without a [Form] (iOS).
  AuthFieldError? get error => _error;

  bool get isCreate => widget.type == AuthFormType.createAccount;

  void toggleObscure() => setState(() => _obscure = !_obscure);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = context.read<SettingsProvider>();
    if (usernameCtrl.text.isEmpty) {
      usernameCtrl.text = settings.authUsername ?? '';
    }
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    usernameCtrl.dispose();
    passwordCtrl.dispose();
    passwordFocus.dispose();
    super.dispose();
  }

  /// Public submit so parents (e.g., a dialog) can trigger validation & submit.
  void submit() {
    FocusScope.of(context).unfocus();
    final form = formKey.currentState;
    if (form != null) {
      if (!form.validate()) return;
    } else {
      final error = AuthValidation.first(
        withEmail: isCreate,
        email: emailCtrl.text,
        username: usernameCtrl.text,
        password: passwordCtrl.text,
      );
      if (error != _error) setState(() => _error = error);
      if (error != null) return;
    }

    widget.onSubmitted(
      AuthResult(
        type: widget.type,
        email: isCreate ? emailCtrl.text.trim() : null,
        username: usernameCtrl.text.trim(),
        password: passwordCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The group lets password managers fill both fields, and offer to save
    // them once the form goes away after a successful login.
    return AutofillGroup(
      child: PlatformView(
        material: (_) => AuthFormMaterial(form: this),
        cupertino: (_) => AuthFormCupertino(form: this),
      ),
    );
  }
}

/// The words for an [AuthFieldError].
extension AuthFieldErrorText on AuthFieldError {
  String label(AppLocalizations loc) => switch (this) {
    AuthFieldError.emailRequired => loc.emailRequiredLabel,
    AuthFieldError.emailInvalid => loc.emailValidLabel,
    AuthFieldError.usernameRequired => loc.usernameRequiredLabel,
    AuthFieldError.passwordRequired => loc.passwordRequiredLabel,
  };
}
