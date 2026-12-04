import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show MaterialLocalizations, MaterialType, Material, Theme;
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/data/models/news_model.dart';
import 'package:trainlog_app/features/inbox/cupertino/news_author_chip.dart';
import 'package:trainlog_app/features/inbox/cupertino/news_detail_cupertino_page.dart';
import 'package:trainlog_app/features/inbox/inbox_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/utils/date_utils.dart';

/// The inbox on iOS, laid out like Mail: its own header (glass back button,
/// large title), then the news in an inset grouped list, the unread ones
/// with an amber dot and a semibold title. A tap pushes the whole news
/// ([NewsDetailCupertinoPage]); pull to refresh.
class InboxCupertinoView extends StatefulWidget {
  const InboxCupertinoView({super.key});

  @override
  State<InboxCupertinoView> createState() => _InboxCupertinoViewState();
}

class _InboxCupertinoViewState extends State<InboxCupertinoView> {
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

  /// A failed refresh keeps the list and says so in a toast; a failed first
  /// load says it in the page instead.
  void _onChanged() {
    if (_controller.failures > _failuresShown) {
      _failuresShown = _controller.failures;
      if (_controller.news.isNotEmpty) {
        AdaptiveInformationMessage.showInfo(
          AppLocalizations.of(context)!.inboxLoadFailed,
        );
      }
    }
  }

  void _open(NewsModel news) {
    _controller.markRead(news);
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => Material(
          type: MaterialType.transparency,
          child: NewsDetailCupertinoPage(news: news),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final inbox = context.watch<InboxController>();
    final media = MediaQuery.of(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final text = Theme.of(context).textTheme;
    final notInLanguage = Localizations.localeOf(context).languageCode != 'en';

    Widget body;
    if (inbox.isLoading) {
      body = const Center(child: CupertinoActivityIndicator());
    } else {
      final news = inbox.news;
      body = CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverRefreshControl(onRefresh: inbox.load),
          if (news.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  32,
                  0,
                  32,
                  media.padding.bottom + 40,
                ),
                child: Center(
                  child: Text(
                    inbox.loadFailed ? loc.inboxLoadFailed : loc.noData,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(
                      color: secondary,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                media.padding.bottom + 12,
              ),
              sliver: SliverToBoxAdapter(
                child: AppGroupedSection(
                  // Under the title, past the unread dot's column.
                  dividerIndent: 34,
                  children: [
                    for (final n in news)
                      _NewsRow(
                        key: ValueKey(n.id),
                        news: n,
                        onTap: () => _open(n),
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
    }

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
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 16, 6),
            child: Text(
              loc.inboxPageTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CupertinoTheme.of(
                context,
              ).textTheme.navLargeTitleTextStyle,
            ),
          ),
          if (notInLanguage)
            // The news are written in English: a footnote rather than a
            // banner, as iOS does for such notes.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      CupertinoIcons.globe,
                      size: 16,
                      color: secondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      InboxController.plainText(
                        loc.pageNotAvailableInUserLanguage,
                      ),
                      style: text.bodySmall?.copyWith(
                        color: secondary,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 6),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// One news, as a Mail row: the unread dot, the title and its date, then
/// the author and two lines of the text.
class _NewsRow extends StatelessWidget {
  const _NewsRow({super.key, required this.news, required this.onTap});

  final NewsModel news;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final modified = InboxController.isModified(news);

    return AppListTile(
      boldTitle: news.isNew,
      onTap: onTap,
      trailing: AppListTile.chevron,
      title: Row(
        children: [
          SizedBox(
            width: 18,
            child: news.isNew
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Semantics(
                      label: loc.newBadge,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: CupertinoTheme.of(context).primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  )
                : null,
          ),
          Expanded(
            child: Text(
              news.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatDateShort(context, news.created),
            style: text.bodySmall?.copyWith(color: secondary, letterSpacing: 0),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(left: 18, top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                NewsAuthorChip(
                  author: news.author,
                  isAdmin: InboxController.isAdmin(news),
                ),
                if (modified) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      loc.inboxModified,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: secondary,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              InboxController.plainText(news.content),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
