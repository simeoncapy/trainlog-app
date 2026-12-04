import 'package:flutter/foundation.dart';

/// What is wrong with a field of the login or sign-up form. The views turn
/// it into words.
enum AuthFieldError {
  emailRequired,
  emailInvalid,
  usernameRequired,
  passwordRequired,
}

/// The checks of the login and sign-up form, shared by both designs.
@immutable
abstract final class AuthValidation {
  static final _email = RegExp(r'^[^@]+@[^@]+\.[^@]+$');

  static AuthFieldError? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return AuthFieldError.emailRequired;
    if (!_email.hasMatch(v)) return AuthFieldError.emailInvalid;
    return null;
  }

  static AuthFieldError? username(String? value) =>
      (value ?? '').trim().isEmpty ? AuthFieldError.usernameRequired : null;

  static AuthFieldError? password(String? value) =>
      (value ?? '').isEmpty ? AuthFieldError.passwordRequired : null;

  /// The first error of the form, top to bottom; [email] is checked only
  /// when [withEmail] (sign-up).
  static AuthFieldError? first({
    required bool withEmail,
    required String email,
    required String username,
    required String password,
  }) =>
      (withEmail ? AuthValidation.email(email) : null) ??
      AuthValidation.username(username) ??
      AuthValidation.password(password);
}
