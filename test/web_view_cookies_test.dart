import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/services/api/auth_api.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';

void main() {
  for (final (url, secure) in [
    (TrainlogHttpClient.urlLegacy, true),
    (TrainlogHttpClient.urlLocalhost, false),
  ]) {
    test('the web view gets the session cookie of $url', () async {
      final client = TrainlogHttpClient()..baseUrl = url;
      await client.cookieJar.saveFromResponse(Uri.parse(url), [
        Cookie('session', 'abc')
          ..path = '/'
          ..httpOnly = true
          ..secure = true,
      ]);
      final cookie = (await AuthApi(client).getCookiesForWebView()).single;
      expect(cookie.value, 'abc');
      expect(cookie.httpOnly, isTrue);
      expect(cookie.path, '/');
      expect(cookie.secure, secure);
    });
  }
}
