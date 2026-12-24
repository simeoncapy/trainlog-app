import 'package:flutter/material.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_app_bar.dart';

/// The page of an Android form: an app bar with "Save", over the scrolling
/// [children].
class FormSavePage extends StatelessWidget {
  const FormSavePage({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.isSaving = false,
  });

  final String title;
  final List<Widget> children;

  /// Null while the form cannot be saved.
  final VoidCallback? onSave;
  final bool isSaving;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AdaptiveAppBar(
      title: title,
      onBack: () => Navigator.of(context).pop(),
      materialActions: [
        if (isSaving)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              key: const ValueKey('form-save'),
              onPressed: onSave,
              child: Text(AppLocalizations.of(context)!.editPathSaveButton),
            ),
          ),
      ],
    ),
    body: SafeArea(
      top: false,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

/// A message in place of a page's content that can still be pulled to
/// refresh; a spinner when [text] is null.
class PageMessage extends StatelessWidget {
  const PageMessage(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: constraints.maxHeight,
        padding: const EdgeInsets.all(32),
        alignment: Alignment.center,
        child: text == null
            ? const CircularProgressIndicator()
            : Text(
                text!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
      ),
    ),
  );
}
