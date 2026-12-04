import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:trainlog_app/core/services/html_page_service.dart';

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

  Future<String> _fetchHtml({bool forceReload = false}) =>
      HtmlPageService.shared.fetch(widget.url, forceReload: forceReload);

  Future<void> _forceReload() async {
    // Fetch again, past the cache
    setState(() {
      _htmlFuture = _fetchHtml(forceReload: true);
    });

    // Await completion so RefreshIndicator knows when to stop
    await _htmlFuture;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
              child: Html(
                data: snap.data!,
                style: {
                  // The website's navigation bar (logo, sign up and log in
                  // links) is page chrome, not part of the policy.
                  "nav": Style(display: Display.none),
                  // Like the website's dark theme: a subtly raised surface,
                  // with the primary colour only on the left accent bar.
                  ".tldr": isDark
                      ? Style(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHigh,
                          color: Theme.of(context).colorScheme.onSurface,
                          border: Border(
                            left: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 5,
                            ),
                          ),
                        )
                      : Style(),
                  ".content-wrapper": Style(
                    padding: HtmlPaddings.zero,
                    margin: Margins.zero,
                  ),
                },
                onLinkTap: (url, _, __) async {
                  if (url == null) return;
                  final uri = Uri.parse(url);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(
                      uri,
                      mode: LaunchMode.externalApplication,
                    );
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

