import 'package:http/http.dart' as http;
import 'package:trainlog_app/utils/app_user_agent.dart';

/// Fetches the HTML pages the app shows as they are (the privacy policy of
/// the instance), with the app's user agent, and keeps them for the session.
class HtmlPageService {
  HtmlPageService({http.Client? client}) : _client = client;

  /// The one the app uses: its pages stay cached while the app runs.
  static final HtmlPageService shared = HtmlPageService();

  final http.Client? _client;
  final Map<Uri, String> _cache = {};

  /// The page at [url], from the cache when it was fetched before. With
  /// [forceReload] it is fetched again. Throws when the server does not
  /// answer 200.
  Future<String> fetch(Uri url, {bool forceReload = false}) async {
    if (forceReload) {
      _cache.remove(url);
    } else {
      final cached = _cache[url];
      if (cached != null) return cached;
    }

    final headers = {'User-Agent': AppUserAgent.http};
    final client = _client;
    final res = client == null
        ? await http.get(url, headers: headers)
        : await client.get(url, headers: headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load: ${res.statusCode}');
    }

    _cache[url] = res.body;
    return res.body;
  }
}
