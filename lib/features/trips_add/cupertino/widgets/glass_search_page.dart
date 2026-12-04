import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:trainlog_app/ui/cupertino/glass_search_bar.dart';

/// A row the search offers above its results whatever was found, built
/// from the query (e.g. "Add as a custom operator").
class GlassSearchExtraRow<T> {
  const GlassSearchExtraRow({
    required this.label,
    required this.icon,
    required this.value,
  });

  final String Function(String query) label;
  final IconData icon;

  /// The value picked from the query; null hides the row (e.g. blank query).
  final T? Function(String query) value;
}

/// iOS search of the trip wizard, like the map's: a Liquid Glass search
/// bar just above the keyboard, the results on a blurred page covering the
/// screen behind it. Resolves to the picked result, or null on ✕ or a swipe
/// down.
Future<T?> showGlassSearchPage<T>(
  BuildContext context, {
  required String placeholder,
  required FutureOr<List<T>> Function(String query) search,
  required String Function(T item) title,
  String? Function(T item)? subtitle,
  Widget Function(T item)? leading,
  GlassSearchExtraRow<T>? extraRow,
  String? emptyHint,
  bool pickOnSubmit = true,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: false,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (_, __, ___) => _GlassSearchPage<T>(
        placeholder: placeholder,
        search: search,
        title: title,
        subtitle: subtitle,
        leading: leading,
        extraRow: extraRow,
        emptyHint: emptyHint,
        pickOnSubmit: pickOnSubmit,
      ),
    ),
  );
}

class _GlassSearchPage<T> extends StatefulWidget {
  const _GlassSearchPage({
    required this.placeholder,
    required this.search,
    required this.title,
    this.subtitle,
    this.leading,
    this.extraRow,
    this.emptyHint,
    this.pickOnSubmit = true,
  });

  final String placeholder;
  final FutureOr<List<T>> Function(String query) search;
  final String Function(T item) title;
  final String? Function(T item)? subtitle;
  final Widget Function(T item)? leading;
  final GlassSearchExtraRow<T>? extraRow;
  final String? emptyHint;

  /// Whether Return picks the extra row, else the first result; false
  /// makes Return only close the keyboard.
  final bool pickOnSubmit;

  @override
  State<_GlassSearchPage<T>> createState() => _GlassSearchPageState<T>();
}

class _GlassSearchPageState<T> extends State<_GlassSearchPage<T>> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  List<T> _results = const [];
  bool _searching = false;

  /// A search has not answered yet (the first one included, which
  /// [_searching] leaves out as nothing is typed).
  bool _pending = true;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    // What the search offers before anything is typed (e.g. every
    // currency); nothing for the searches that need a query.
    _onChanged('');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _onChanged(String query) async {
    final request = ++_request;
    setState(() {
      _searching = query.trim().isNotEmpty;
      _pending = true;
    });
    final results = await widget.search(query);
    if (!mounted || request != _request) return;
    setState(() {
      _results = results;
      _searching = false;
      _pending = false;
    });
  }

  void _close([T? value]) {
    _focus.unfocus();
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final bottom = (keyboard > 0 ? keyboard : media.padding.bottom) + 8;
    final query = _text.text;
    final extra = widget.extraRow;
    final extraValue = extra?.value(query);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final text = Theme.of(context).textTheme;
    // The hint says nothing was found: only once a search has answered
    // with no result, never above results or while one is running.
    final emptyHint = !_pending && _results.isEmpty ? widget.emptyHint : null;

    return CupertinoPageScaffold(
      backgroundColor: const Color(0x00000000),
      resizeToAvoidBottomInset: false,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onVerticalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) > 250) _close();
              },
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                child: ColoredBox(
                  color: CupertinoColors.systemBackground
                      .resolveFrom(context)
                      .withValues(alpha: 0.85),
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(
                      top: media.padding.top + 8,
                      bottom: bottom + AppGlassSearchBar.height + 16,
                    ),
                    children: [
                      if (emptyHint != null ||
                          _searching) // the hint, or the spinner
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                          child: Row(
                            children: [
                              if (emptyHint != null) ...[
                                Icon(
                                  CupertinoIcons.info_circle,
                                  size: 16,
                                  color: secondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    emptyHint,
                                    style: text.bodySmall?.copyWith(
                                      color: secondary,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ),
                              ] else
                                const Spacer(),
                              if (_searching)
                                const Padding(
                                  padding: EdgeInsets.only(left: 8),
                                  child: CupertinoActivityIndicator(radius: 8),
                                ),
                            ],
                          ),
                        ),
                      if (extra != null && extraValue != null)
                        _ResultRow(
                          key: const ValueKey('glass-search-extra'),
                          leading: Icon(
                            extra.icon,
                            color: CupertinoTheme.of(context).primaryColor,
                          ),
                          title: extra.label(query),
                          accent: true,
                          onTap: () => _close(extraValue),
                        ),
                      for (final item in _results)
                        _ResultRow(
                          leading: widget.leading?.call(item),
                          title: widget.title(item),
                          subtitle: widget.subtitle?.call(item),
                          onTap: () => _close(item),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            left: 12,
            right: 12,
            bottom: bottom,
            child: AppGlassSearchBar(
              controller: _text,
              focusNode: _focus,
              placeholder: widget.placeholder,
              onChanged: _onChanged,
              onSubmitted: (q) {
                if (!widget.pickOnSubmit) return;
                if (extraValue != null) {
                  _close(extraValue);
                } else if (_results.isNotEmpty) {
                  _close(_results.first);
                }
              },
              onCancel: _close,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatefulWidget {
  const _ResultRow({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.accent = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool accent;
  final VoidCallback onTap;

  @override
  State<_ResultRow> createState() => _ResultRowState();
}

class _ResultRowState extends State<_ResultRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: Container(
        color: _pressed
            ? CupertinoColors.systemFill.resolveFrom(context)
            : null,
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            if (widget.leading != null) ...[
              SizedBox(width: 36, child: Center(child: widget.leading)),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                      color: widget.accent
                          ? CupertinoTheme.of(context).primaryColor
                          : CupertinoColors.label.resolveFrom(context),
                    ),
                  ),
                  if (widget.subtitle != null)
                    Text(
                      widget.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        letterSpacing: 0,
                        color: CupertinoColors.secondaryLabel.resolveFrom(
                          context,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
