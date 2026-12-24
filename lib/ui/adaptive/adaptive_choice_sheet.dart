import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_search_field.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';

/// A row of [showAdaptiveChoiceSheet]: something to choose, or an action
/// ([selected] null) such as "New".
class ChoiceItem {
  const ChoiceItem({
    required this.id,
    required this.title,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.selected,
  });

  final String id;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool? selected;
  final VoidCallback onTap;
}

class ChoiceSection {
  const ChoiceSection({this.title, required this.items});

  final String? title;
  final List<ChoiceItem> items;
}

/// A sheet to choose several items from a searched list. [sections] is called
/// again whenever [listenable] changes. Choices apply as they are made:
/// closing the sheet, in any way, keeps them.
///
/// Android: search on top, "Done" at the bottom. iOS: a form sheet with ✕,
/// search at the bottom.
Future<void> showAdaptiveChoiceSheet(
  BuildContext context, {
  required String title,
  required String searchHint,
  required Listenable listenable,
  required ValueChanged<String> onQuery,
  required List<ChoiceSection> Function(BuildContext context) sections,
}) => byDesign(
  context,
  material: () => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _ChoiceSheet(
      title: title,
      searchHint: searchHint,
      listenable: listenable,
      onQuery: onQuery,
      sections: sections,
    ),
  ),
  cupertino: () => showAppleFormSheet<void>(
    context: context,
    builder: (_) => _ChoiceSheet(
      title: title,
      searchHint: searchHint,
      listenable: listenable,
      onQuery: onQuery,
      sections: sections,
    ),
  ),
);

class _ChoiceSheet extends StatefulWidget {
  const _ChoiceSheet({
    required this.title,
    required this.searchHint,
    required this.listenable,
    required this.onQuery,
    required this.sections,
  });

  final String title;
  final String searchHint;
  final Listenable listenable;
  final ValueChanged<String> onQuery;
  final List<ChoiceSection> Function(BuildContext context) sections;

  @override
  State<_ChoiceSheet> createState() => _ChoiceSheetState();
}

class _ChoiceSheetState extends State<_ChoiceSheet> {
  final _text = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      if (_text.text == _query) return; // Only the cursor moved.
      _query = _text.text;
      widget.onQuery(_query);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) =>
      PlatformView(material: _buildMaterial, cupertino: _buildCupertino);

  Widget _buildMaterial(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                widget.title,
                style: theme.textTheme.titleLarge?.merge(AppTheme.displayFont),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: AdaptiveSearchField(
                controller: _text,
                placeholder: widget.searchHint,
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.listenable,
                builder: (context, _) => ListView(
                  children: [
                    for (final section in widget.sections(context)) ...[
                      if (section.title != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Text(
                            section.title!,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      for (final item in section.items) _materialRow(item),
                    ],
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton(
                  onPressed: _close,
                  child: Text(
                    AppLocalizations.of(context)!.tripsSearchFilterDone,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _materialRow(ChoiceItem item) {
    final subtitle = item.subtitle == null ? null : Text(item.subtitle!);
    final selected = item.selected;
    return ListTile(
      key: ValueKey(item.id),
      leading: item.leading,
      title: Text(item.title),
      subtitle: subtitle,
      onTap: item.onTap,
      trailing: selected == null
          ? null
          // The row handles the tap.
          : IgnorePointer(
              child: Checkbox(value: selected, onChanged: (_) {}),
            ),
    );
  }

  Widget _buildCupertino(BuildContext context) {
    final l10n = MaterialLocalizations.of(context);
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    return Column(
      children: [
        GlassSheetHeader(
          title: widget.title,
          onClose: _close,
          closeTooltip: l10n.closeButtonTooltip,
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.listenable,
            builder: (context, _) => ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                for (final section in widget.sections(context)) ...[
                  if (section.title != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                      child: Text(
                        section.title!,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.merge(AppTheme.displayFont)
                            .copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              letterSpacing: 0,
                            ),
                      ),
                    ),
                  AppGroupedSection(
                    children: [
                      for (final item in section.items)
                        _cupertinoRow(context, item),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            (keyboard > 0 ? keyboard : media.padding.bottom) + 8,
          ),
          child: AdaptiveSearchField(
            controller: _text,
            placeholder: widget.searchHint,
          ),
        ),
      ],
    );
  }

  Widget _cupertinoRow(BuildContext context, ChoiceItem item) => AppListTile(
    key: ValueKey(item.id),
    leading: item.leading,
    title: Text(item.title),
    subtitle: item.subtitle == null ? null : Text(item.subtitle!),
    onTap: item.onTap,
    trailing: switch (item.selected) {
      null => null,
      true => Icon(
        CupertinoIcons.checkmark_circle_fill,
        color: Theme.of(context).colorScheme.primary,
      ),
      false => Icon(
        CupertinoIcons.circle,
        color: CupertinoColors.tertiaryLabel.resolveFrom(context),
      ),
    },
  );
}
