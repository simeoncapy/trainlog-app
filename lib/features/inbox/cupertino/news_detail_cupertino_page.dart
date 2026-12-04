import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:markdown_widget/markdown_widget.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:trainlog_app/core/data/models/news_model.dart';
import 'package:trainlog_app/features/inbox/cupertino/news_author_chip.dart';
import 'package:trainlog_app/features/inbox/inbox_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/utils/date_utils.dart';

/// One news on iOS, pushed from the inbox like a Mail message: a glass back
/// button, the title in Space Grotesk, the author and the dates, then the
/// text, with Space Grotesk headings and amber links.
class NewsDetailCupertinoPage extends StatelessWidget {
  const NewsDetailCupertinoPage({super.key, required this.news});

  final NewsModel news;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final media = MediaQuery.of(context);
    final text = Theme.of(context).textTheme;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final caption = text.bodySmall?.copyWith(
      color: secondary,
      letterSpacing: 0,
    );

    return ColoredBox(
      color: CupertinoDynamicColor.resolve(
        CupertinoTheme.of(context).scaffoldBackgroundColor,
        context,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: media.padding.top),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(
              children: [
                GlassIconButton(
                  icon: CupertinoIcons.chevron_back,
                  shadow: false,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                media.padding.bottom + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    news.title,
                    style: AppTheme.displayFont.copyWith(
                      fontSize: text.headlineMedium?.fontSize,
                      color: label,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      NewsAuthorChip(
                        author: news.author,
                        isAdmin: InboxController.isAdmin(news),
                      ),
                      Text(
                        formatDateTime(context, news.created),
                        style: caption,
                      ),
                    ],
                  ),
                  if (InboxController.isModified(news)) ...[
                    const SizedBox(height: 4),
                    Text(
                      loc.inboxModifiedIndication(
                        formatDateTime(context, news.lastModified),
                      ),
                      style: caption,
                    ),
                  ],
                  const SizedBox(height: 16),
                  MarkdownBlock(
                    data: news.content,
                    selectable: true,
                    config: _markdownConfig(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  MarkdownConfig _markdownConfig(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final amber = CupertinoTheme.of(context).primaryColor;
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final base = dark
        ? MarkdownConfig.darkConfig
        : MarkdownConfig.defaultConfig;
    TextStyle heading(double? size) =>
        AppTheme.displayFont.copyWith(fontSize: size, color: label);

    return base.copy(
      configs: [
        PConfig(
          textStyle: text.bodyLarge!.copyWith(color: label, letterSpacing: 0),
        ),
        H1Config(style: heading(text.titleLarge?.fontSize)),
        H2Config(style: heading(text.titleMedium?.fontSize)),
        H3Config(style: heading(text.titleSmall?.fontSize)),
        BlockquoteConfig(sideColor: amber, textColor: secondary, sideWith: 3),
        LinkConfig(
          style: TextStyle(color: amber, decoration: TextDecoration.underline),
          onTap: (url) {
            final uri = Uri.tryParse(url);
            if (uri != null) {
              launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
        ),
      ],
    );
  }
}
