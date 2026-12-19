import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:trainlog_app/features/user/auth_validation.dart';
import 'package:trainlog_app/features/user/widgets/auth_form.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';

/// The login / sign-up fields on iOS: one inset group of rows (an icon, a
/// borderless field showing its label as placeholder, the eye on the
/// password), the first error in red under it, then the action as a glass
/// capsule with an amber icon and label.
class AuthFormCupertino extends StatelessWidget {
  const AuthFormCupertino({super.key, required this.form});

  final AuthFormState form;

  /// Where the separators start: under the text, past the icon.
  static const double _textIndent = 48;

  /// Padding of the glass around the button; its corners follow the
  /// button's (both are capsules).
  static const double _barPadding = 4;

  @override
  Widget build(BuildContext context) {
    final widget = form.widget;
    final loc = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final error = form.error;
    final note = text.bodySmall?.copyWith(color: secondary, letterSpacing: 0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppGroupedSection(
          dividerIndent: _textIndent,
          children: [
            if (form.isCreate)
              _AuthFieldRow(
                icon: CupertinoIcons.envelope,
                placeholder: loc.emailLabel,
                controller: form.emailCtrl,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                invalid:
                    error == AuthFieldError.emailRequired ||
                    error == AuthFieldError.emailInvalid,
              ),
            _AuthFieldRow(
              icon: CupertinoIcons.person,
              placeholder: loc.usernameLabel,
              controller: form.usernameCtrl,
              readOnly: widget.usernameReadOnly,
              autofillHints: const [AutofillHints.username],
              invalid: error == AuthFieldError.usernameRequired,
              onSubmitted: (_) => form.passwordFocus.requestFocus(),
            ),
            _AuthFieldRow(
              icon: CupertinoIcons.lock,
              placeholder: loc.passwordLabel,
              controller: form.passwordCtrl,
              focusNode: form.passwordFocus,
              autofocus: widget.usernameReadOnly,
              obscureText: form.obscure,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              invalid: error == AuthFieldError.passwordRequired,
              onSubmitted: (_) => form.submit(),
              trailing: CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                minimumSize: const Size(44, 44),
                onPressed: form.toggleObscure,
                child: Semantics(
                  label: form.obscure
                      ? loc.passwordShowLabel
                      : loc.passwordHideLabel,
                  child: Icon(
                    form.obscure
                        ? CupertinoIcons.eye
                        : CupertinoIcons.eye_slash,
                    size: 20,
                    color: secondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              error.label(loc),
              style: note?.copyWith(
                color: CupertinoColors.systemRed.resolveFrom(context),
              ),
            ),
          )
        else if (form.isCreate)
          // The group's footer, as in iOS forms.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(loc.emailHelper, style: note),
          ),
        if (widget.showSubmitButton) ...[
          const SizedBox(height: 24),
          LiquidGlass(
            padding: const EdgeInsets.all(_barPadding),
            child: widget.busy
                ? const SizedBox(
                    height: GlassPrimaryButton.height,
                    child: Center(child: CupertinoActivityIndicator()),
                  )
                : GlassPrimaryButton(
                    key: const ValueKey('auth-submit'),
                    label:
                        widget.submitButtonText ??
                        (form.isCreate
                            ? loc.createAccountButtonShort
                            : loc.loginButton),
                    icon: form.isCreate
                        ? CupertinoIcons.person_badge_plus
                        : CupertinoIcons.arrow_right_circle,
                    filled: false,
                    onPressed: form.submit,
                  ),
          ),
        ],
      ],
    );
  }
}

/// A row of the form: an icon (red while the field is wrong), a borderless
/// field with its label as placeholder, an optional trailing button.
class _AuthFieldRow extends StatelessWidget {
  const _AuthFieldRow({
    required this.icon,
    required this.placeholder,
    required this.controller,
    this.focusNode,
    this.keyboardType,
    this.autofillHints,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.textInputAction = TextInputAction.next,
    this.invalid = false,
    this.onSubmitted,
    this.trailing,
  });

  final IconData icon;
  final String placeholder;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final bool readOnly;
  final bool autofocus;
  final bool obscureText;
  final TextInputAction textInputAction;
  final bool invalid;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Icon(
              icon,
              size: 20,
              color: invalid
                  ? CupertinoColors.systemRed.resolveFrom(context)
                  : CupertinoTheme.of(context).primaryColor,
            ),
          ),
          Expanded(
            child: CupertinoTextField.borderless(
              controller: controller,
              focusNode: focusNode,
              placeholder: placeholder,
              readOnly: readOnly,
              autofocus: autofocus,
              obscureText: obscureText,
              autocorrect: false,
              enableSuggestions: !obscureText,
              keyboardType: keyboardType,
              autofillHints: readOnly ? null : autofillHints,
              textInputAction: textInputAction,
              onSubmitted: onSubmitted,
              padding: EdgeInsets.fromLTRB(
                12,
                13,
                trailing == null ? 16 : 0,
                13,
              ),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: readOnly ? secondary : label,
                letterSpacing: 0,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
