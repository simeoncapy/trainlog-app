import 'package:flutter/material.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_search_field.dart';
import 'package:trainlog_app/ui/cupertino/glass_search_page.dart';
import 'package:trainlog_app/ui/design.dart';

/// Picks one item by searching: a bottom sheet with its search field on top
/// on Android, the glass search page on iOS. [ownLabel] offers the text typed
/// itself (e.g. an operator the app does not know); [ownValue] makes an item
/// of it.
Future<T?> showAdaptiveSearchPick<T>(
  BuildContext context, {
  required String placeholder,
  required List<T> Function(String query) search,
  required String Function(T item) title,
  Widget Function(T item)? leading,
  String? ownLabel,
  T Function(String text)? ownValue,
}) {
  T? own(String query) => ownValue == null || query.trim().isEmpty
      ? null
      : ownValue(query.trim());
  return byDesign(
    context,
    material: () => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _MaterialSearchPick<T>(
        placeholder: placeholder,
        search: search,
        title: title,
        leading: leading,
        ownLabel: ownLabel,
        own: own,
      ),
    ),
    cupertino: () => showGlassSearchPage<T>(
      context,
      placeholder: placeholder,
      search: search,
      title: title,
      leading: leading,
      extraRow: ownLabel == null
          ? null
          : GlassSearchExtraRow(
              label: (_) => ownLabel,
              icon: Icons.add_circle,
              value: own,
            ),
      // Return takes the first result; the typed text only from its row.
      pickOnSubmit: ownLabel == null,
    ),
  );
}

class _MaterialSearchPick<T> extends StatefulWidget {
  const _MaterialSearchPick({
    required this.placeholder,
    required this.search,
    required this.title,
    required this.leading,
    required this.ownLabel,
    required this.own,
  });

  final String placeholder;
  final List<T> Function(String query) search;
  final String Function(T item) title;
  final Widget Function(T item)? leading;
  final String? ownLabel;
  final T? Function(String query) own;

  @override
  State<_MaterialSearchPick<T>> createState() => _MaterialSearchPickState<T>();
}

class _MaterialSearchPickState<T> extends State<_MaterialSearchPick<T>> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: AdaptiveSearchField(
                controller: _text,
                placeholder: widget.placeholder,
                autofocus: true,
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _text,
                builder: (context, _) {
                  final items = widget.search(_text.text);
                  final own = widget.own(_text.text);
                  final hasOwn = widget.ownLabel != null && own != null;
                  return ListView.builder(
                    itemCount: items.length + (hasOwn ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (hasOwn && i == 0) {
                        return ListTile(
                          leading: const Icon(Icons.add_circle_outline),
                          title: Text(widget.ownLabel!),
                          onTap: () => Navigator.of(context).pop(own),
                        );
                      }
                      final item = items[i - (hasOwn ? 1 : 0)];
                      return ListTile(
                        leading: widget.leading?.call(item),
                        title: Text(widget.title(item)),
                        onTap: () => Navigator.of(context).pop(item),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
