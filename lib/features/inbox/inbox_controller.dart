import 'package:flutter/foundation.dart';
import 'package:markdown/markdown.dart' as md;

import 'package:trainlog_app/core/data/models/news_model.dart';
import 'package:trainlog_app/core/providers/session_recovery_reload.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';

/// State of the inbox (Trainlog's news): the news list, loading and failure,
/// and which news are still unread.
///
/// The news come from [fetch], which also moves the "last visit" date to now:
/// a second fetch would see every news as read. A reload (pull to refresh)
/// therefore keeps the news that were new and not opened yet as new.
class InboxController extends ChangeNotifier with SessionRecoveryReload {
  InboxController(this.fetch, {TrainlogProvider? auth}) {
    if (auth != null) initSessionRecovery(auth, load);
    load();
  }

  /// Fetches the news, the newest first.
  final Future<List<NewsModel>> Function() fetch;

  bool _isLoading = true;
  List<NewsModel> _news = const [];
  int _failures = 0;
  bool _disposed = false;

  /// True during the first load (a reload keeps the list shown).
  bool get isLoading => _isLoading;

  List<NewsModel> get news => _news;

  /// How many loads failed so far: a view shows a message when it grows.
  int get failures => _failures;

  /// The last load failed and there is nothing to show.
  bool get loadFailed => _failures > 0 && _news.isEmpty && !_isLoading;

  int get unreadCount => _news.where((n) => n.isNew).length;

  /// Loads the news; the first time shows the loading state, later calls
  /// (pull to refresh) keep the current list until the new one arrives.
  Future<void> load() async {
    final unread = {
      for (final n in _news)
        if (n.isNew) n.id,
    };
    try {
      final list = await fetch();
      debugPrint('Fetched ${list.length} news items');
      for (final n in list) {
        if (unread.contains(n.id)) n.isNew = true;
      }
      _news = list;
    } catch (e) {
      debugPrint('Error fetching news: $e');
      _failures++;
    }
    _isLoading = false;
    if (!_disposed) notifyListeners();
  }

  /// [news] was opened.
  void markRead(NewsModel news) {
    if (!news.isNew) return;
    news.haveBeenRead();
    notifyListeners();
  }

  /// The news was edited after it was published.
  static bool isModified(NewsModel news) => news.created != news.lastModified;

  /// Written by Trainlog's admin (shown with a crown).
  static bool isAdmin(NewsModel news) => news.author == 'admin';

  /// [markdown] as plain text on one line, for a preview cut after a few
  /// lines (rendered Markdown cannot be cut).
  static String plainText(String markdown) {
    final nodes = md.Document().parseLines(markdown.split('\n'));
    return nodes
        .map((node) => node.textContent.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((text) => text.isNotEmpty)
        .join(' ');
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
