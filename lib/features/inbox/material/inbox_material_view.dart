import 'package:flutter/material.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:trainlog_app/core/data/models/news_model.dart';
import 'package:trainlog_app/features/inbox/inbox_controller.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/widgets/error_banner.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';

/// The inbox on Android: news cards, each opening the whole news in a
/// full-screen dialog. The shell gives the page its app bar.
class InboxMaterialView extends StatefulWidget {
  const InboxMaterialView({super.key});

  @override
  State<InboxMaterialView> createState() => _InboxMaterialViewState();
}

class _InboxMaterialViewState extends State<InboxMaterialView> {
  late final InboxController _controller;
  int _failuresShown = 0;

  @override
  void initState() {
    super.initState();
    _controller = context.read<InboxController>();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (_controller.failures > _failuresShown) {
      _failuresShown = _controller.failures;
      AdaptiveInformationMessage.showInfo(
        AppLocalizations.of(context)!.inboxLoadFailed,
      );
    }
  }

  Future<void> _newsDisplayDialog(NewsModel news) async {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasBeenModified = InboxController.isModified(news);
    final modificationDateLabel = hasBeenModified 
                                ? loc.inboxModifiedIndication(formatDateTime(context, news.lastModified)) 
                                : "";
    final isAdmin = InboxController.isAdmin(news);

    await showDialog(
      context: context,
      // The dialog is full screen: its app bar pads itself for the status bar
      // and the body for the home indicator. The default safe area would leave
      // the barrier showing as grey bands above and below it.
      useSafeArea: false,
      builder: (BuildContext context) {
        return Dialog.fullscreen(
          child: Scaffold(
            appBar: AppBar(
              title: Text(news.title),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0)
                  + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Author and date info
                  Row(
                    children: [
                      _authorBadgeHelper(isAdmin, theme, news.author),
                      const SizedBox(width: 8,),
                      Text(
                        formatDateTime(context, news.created),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  if(modificationDateLabel.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                        modificationDateLabel,
                        style: TextStyle(fontStyle: FontStyle.italic),
                      ),
                  ],
                  const SizedBox(height: 16),
                  // Content
                  MarkdownBlock(
                    data: news.content,
                    selectable: true,
                    config: _markdownConfig(theme),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _newsTile(
    NewsModel news,
    AppLocalizations loc, 
    ThemeData theme,
  ) {
    final hasBeenModified = InboxController.isModified(news);
    final modificationDateLabel = hasBeenModified ? " ${loc.inboxModified}" : "";
    final isAdmin = InboxController.isAdmin(news);

    return Card(
      child: ListTile(
        titleAlignment: ListTileTitleAlignment.center,
        title: Row(
          children: [
            Expanded(
              child: Text(
                news.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            if (news.isNew) ...[
              const SizedBox(width: 8),
              Badge(
                backgroundColor: Colors.red,
                label: Text(loc.newBadge),
                textColor: Colors.white,
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _authorBadgeHelper(isAdmin, theme, news.author),
                const SizedBox(width: 8,),
                Expanded(
                  child: Text(
                    "${formatDateTime(context, news.created)}$modificationDateLabel",
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            // Rendered Markdown cannot be cut at 3 lines, so the preview shows
            // the same text with the Markdown syntax removed.
            Text(
              InboxController.plainText(news.content),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            )
          ],
        ),
        isThreeLine: true,
        onTap: () {          
          _newsDisplayDialog(news);
          _controller.markRead(news);
        },
      ),
    );
  }

  MarkdownConfig _markdownConfig(ThemeData theme) {
    final base = theme.brightness == Brightness.dark
        ? MarkdownConfig.darkConfig
        : MarkdownConfig.defaultConfig;

    return base.copy(configs: [
      PConfig(textStyle: theme.textTheme.bodyLarge!),
      LinkConfig(
        style: TextStyle(
          color: theme.colorScheme.primary,
          decoration: TextDecoration.underline,
        ),
        onTap: (url) {
          final uri = Uri.tryParse(url);
          if (uri != null) launchUrl(uri, mode: LaunchMode.externalApplication);
        },
      ),
    ]);
  }

  Container _authorBadgeHelper(bool isAdmin, ThemeData theme, String author) {
    Color bkg = isAdmin ? Colors.orange : theme.colorScheme.secondaryContainer;
    Color frg = isAdmin ? Colors.black : theme.colorScheme.onSecondaryContainer;

    return Container(
      decoration: BoxDecoration(
        color: bkg, // Orange if isAdmin is true, dark blue otherwise
        borderRadius: BorderRadius.circular(2), // Rounded corners with a radius of 12
      ),
      padding: EdgeInsets.only(left:4, right: 4),
      margin: EdgeInsets.only(top:4),
      child: Row(
        children: [
          if (isAdmin) ... [ Icon(Symbols.crown, size: 16, color: frg), // Icon appears if isAdmin is true
          SizedBox(width: 4) ], // Space between the icon and the text
          Text(
            author,
            style: TextStyle(
              color: frg,
            ),
          ),
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);

    // The surrounding app bar (and back button) is provided by the shell, the
    // same way it is for the other pages — see material/cupertino shell.
    return _bodyHelper(context.watch<InboxController>(), locale, loc, theme);
  }

  Padding _bodyHelper(
    InboxController inbox,
    String locale,
    AppLocalizations loc,
    ThemeData theme,
  ) {
    return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            if (locale != "en") ...[
              ErrorBanner(
                severity: ErrorSeverity.info,
                compact: true,
                message: loc.pageNotAvailableInUserLanguage,
              ),
              SizedBox(height: 8,)
            ],
            Expanded(
              child: inbox.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                    //padding: const EdgeInsets.only(bottom: 80), // Avoid the last item to be hidden by the FAB
                    itemCount: inbox.news.length,
                    itemBuilder: (context, index) {
                      final record = inbox.news[index];

                      return _newsTile(record, loc, theme);
                    },
                  ),
            ),
          ],
        ),
      );
  }
}