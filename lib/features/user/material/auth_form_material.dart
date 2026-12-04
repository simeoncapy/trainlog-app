import 'package:flutter/material.dart';
import 'package:trainlog_app/features/user/auth_validation.dart';
import 'package:trainlog_app/features/user/widgets/auth_form.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_button.dart';

/// The login / sign-up fields on Android: labelled filled fields checked
/// by a [Form], then the submit button (with Back when signing up).
class AuthFormMaterial extends StatelessWidget {
  const AuthFormMaterial({super.key, required this.form});

  final AuthFormState form;

  Widget _labeledField(BuildContext context, String label, Widget field) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }

  InputDecoration _fieldDecoration(BuildContext context, {Widget? suffixIcon}) {
    return InputDecoration(
      filled: true,
      fillColor: Theme.of(context).cardColor,
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final widget = form.widget;
    final isCreate = form.isCreate;
    final loc = AppLocalizations.of(context)!;

    final defaultButtonText =
        isCreate ? loc.createAccountButtonShort : loc.loginButton;
    final buttonText = widget.submitButtonText ?? defaultButtonText;

    return Form(
        key: form.formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isCreate) ...[
              _labeledField(
                context,
                loc.emailLabel,
                TextFormField(
                  controller: form.emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: _fieldDecoration(context).copyWith(
                    hintText: loc.emailHint,
                    helperText: loc.emailHelper,
                  ),
                  validator: (v) => AuthValidation.email(v)?.label(loc),
                ),
              ),
              const SizedBox(height: 16),
            ],
            _labeledField(
              context,
              loc.usernameLabel,
              TextFormField(
                controller: form.usernameCtrl,
                readOnly: widget.usernameReadOnly,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                decoration: _fieldDecoration(context),
                validator: (v) => AuthValidation.username(v)?.label(loc),
                onFieldSubmitted: (_) => form.passwordFocus.requestFocus(),
              ),
            ),
            const SizedBox(height: 16),
            _labeledField(
              context,
              loc.passwordLabel,
              TextFormField(
                controller: form.passwordCtrl,
                focusNode: form.passwordFocus,
                autofocus: widget.usernameReadOnly,
                decoration: _fieldDecoration(
                  context,
                  suffixIcon: IconButton(
                    tooltip: form.obscure ? loc.passwordShowLabel : loc.passwordHideLabel,
                    icon: Icon(form.obscure ? Icons.visibility : Icons.visibility_off),
                    onPressed: form.toggleObscure,
                  ),
                ),
                obscureText: form.obscure,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => form.submit(),
                validator: (v) => AuthValidation.password(v)?.label(loc),
              ),
            ),
            if (widget.showSubmitButton) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  if (isCreate) ...[
                    AdaptiveButton.build(
                      context: context,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icons.arrow_back,
                      label: Text(MaterialLocalizations.of(context).backButtonTooltip),
                      type: AdaptiveButtonType.outlined,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: AdaptiveButton.build(
                      context: context,
                      onPressed: form.submit,
                      label: Text(buttonText),
                      type: AdaptiveButtonType.primary,
                      minimumSize: const Size(double.infinity, 56),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
    );
  }
}
