import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:http/http.dart' as http;

class _HtmlCache {
  static final Map<Uri, String> _cache = {};

  static String? get(Uri url) => _cache[url];

  static void put(Uri url, String html) {
    _cache[url] = html;
  }

  static void remove(Uri url) {
    _cache.remove(url);
  }

  static void clear() => _cache.clear();
}


class PrivacyHtmlTab extends StatefulWidget {
  final Uri url;
  const PrivacyHtmlTab({super.key, required this.url});

  @override
  State<PrivacyHtmlTab> createState() => _PrivacyHtmlTabState();
}

class _PrivacyHtmlTabState extends State<PrivacyHtmlTab> {
  late Future<String> _htmlFuture;

  @override
  void initState() {
    super.initState();
    _htmlFuture = _fetchHtml();
  }

  @override
  void didUpdateWidget(covariant PrivacyHtmlTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 🔁 Reload only if URL changed (language change)
    if (oldWidget.url != widget.url) {
      _htmlFuture = _fetchHtml();
    }
  }

  Future<String> _fetchHtml() async {
    // Try cache first
    final cached = _HtmlCache.get(widget.url);
    if (cached != null) {
      return cached;
    }

    // Fetch from network
    final res = await http.get(widget.url);
    if (res.statusCode != 200) {
      throw Exception('Failed to load: ${res.statusCode}');
    }

    // Save to cache
    _HtmlCache.put(widget.url, res.body);

    return res.body;
  }

  Future<void> _forceReload() async {
    // Clear cache for this URL
    _HtmlCache.remove(widget.url);

    // Recreate the future
    setState(() {
      _htmlFuture = _fetchHtml();
    });

    // Await completion so RefreshIndicator knows when to stop
    await _htmlFuture;
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final surfaceContainerHigh = colorScheme.surfaceContainerHigh;
    final onSurface = colorScheme.onSurface;
    final primary = colorScheme.primary;

    return FutureBuilder<String>(
      future: _htmlFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.only(
              top: 0, left: 8, right: 8, bottom: 16),
            child: Text('Error: ${snap.error}'),
          );
        }

        return RefreshIndicator(
          onRefresh: _forceReload,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(
              top: 0, left: 8, right: 8, bottom: 16),
            child: SelectionArea(
              child: HtmlWidget(
                snap.data!,
                customStylesBuilder: (element) {
                  // The website's navigation bar (logo, sign up and log in
                  // links) is page chrome, not part of the policy.
                  if (element.localName == 'nav') {
                    return {'display': 'none'};
                  }
                  // Like the website's dark theme: a subtly raised surface,
                  // with the primary colour only on the left accent bar.
                  if (element.classes.contains('tldr')) {
                    if (!isDark) return null;
                    return {
                      'background-color': _cssColor(surfaceContainerHigh),
                      'color': _cssColor(onSurface),
                      'border-left': '5px solid ${_cssColor(primary)}',
                    };
                  }
                  if (element.classes.contains('content-wrapper')) {
                    return {'padding': '0', 'margin': '0'};
                  }
                  return null;
                },
                onTapUrl: (url) async {
                  final uri = Uri.parse(url);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(
                      uri,
                      mode: LaunchMode.externalApplication,
                    );
                    return true;
                  }
                  return false;
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Serializes a [Color] to a CSS `#rrggbb` hex string.
String _cssColor(Color color) {
  final value = color.toARGB32() & 0xFFFFFF;
  return '#${value.toRadixString(16).padLeft(6, '0')}';
}

