import 'dart:io';

import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:trainlog_app/core/services/api/session_expiry.dart';
import 'package:trainlog_app/core/services/secure_cookie_storage.dart';
import 'package:trainlog_app/utils/app_user_agent.dart';
import 'package:trainlog_app/utils/debug_log.dart';

/// True when [error] means the server never answered (no network, DNS
/// failure, timeout), as opposed to an error the server returned.
bool isServerUnreachable(Object error) {
  if (error is! DioException) return false;
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return true;
    case DioExceptionType.unknown:
      return error.error is SocketException;
    default:
      return false;
  }
}

/// Shared transport layer for all Trainlog API domains.
///
/// Owns the [Dio] instance, the cookie jar (persistent or in-memory) and the
/// low-level request helpers (`get` / `post` passthroughs, plus the retrying
/// `safeGet` / `safePost`). Each API domain (`AuthApi`, `TripsApi`, …) takes
/// one of these in its constructor and shares the same authenticated session.
class TrainlogHttpClient {
  static const String urlLocalhost = 'http://localhost:5000';
  static const String urlLegacy = 'https://trainlog.me';
  static const String urlDev = 'https://dev.trainlog.me';

  /// Upper bound for opening a connection (DNS + TCP + TLS). Without it Dio
  /// waits for the OS to give up, which can take minutes on a phone whose
  /// network is still waking up. Only the connection is bounded: slow but
  /// alive downloads (e.g. a full trips export) are left untouched.
  static const Duration connectTimeout = Duration(seconds: 10);

  final Dio dio;
  final CookieJar cookieJar;

  /// Called when a response shows the session has expired (see
  /// [SessionExpiryInterceptor]). Set by the owner of the session.
  void Function({required bool background})? onSessionExpired;

  TrainlogHttpClient._(this.dio, this.cookieJar) {
    dio.interceptors.add(SessionExpiryInterceptor(
      ({required bool background}) =>
          onSessionExpired?.call(background: background),
    ));
  }

  String get baseUrl => dio.options.baseUrl;
  set baseUrl(String url) {
    debugLog('baseUrl → $url');
    dio.options.baseUrl = url;
  }

  String get logoPath => '$baseUrl/static/';

  /// Non-persistent cookies (useful for tests)
  factory TrainlogHttpClient({String baseUrl = TrainlogHttpClient.urlLegacy}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        followRedirects: false,
        validateStatus: (s) => s != null && s >= 200 && s < 400, // general
        headers: {'User-Agent': AppUserAgent.http},
      ),
    );
    final jar = CookieJar();
    dio.interceptors.add(CookieManager(jar));
    return TrainlogHttpClient._(dio, jar);
  }

  /// Persistent cookies (survive app restarts), encrypted at rest via the
  /// platform keychain/keystore when available.
  static Future<TrainlogHttpClient> persistent({String baseUrl = TrainlogHttpClient.urlLegacy}) async {
    final dir = await getApplicationSupportDirectory();
    final cookieDir = p.join(dir.path, 'cookies');

    Storage cookieStorage;
    if (await SecureCookieStorage.isAvailable()) {
      debugLog('Using secure cookie storage');
      final secure = SecureCookieStorage();
      // Imports any plaintext cookies from previous versions, then removes
      // them, so existing sessions survive the switch.
      await secure.migrateFromFileStorage(cookieDir);
      cookieStorage = secure;
    } else {
      debugLog('Secure storage unavailable — falling back to file cookies');
      // No usable keychain on this platform (macOS, or Linux without a
      // Secret Service keyring): keep the legacy plaintext file storage
      // rather than breaking login persistence.
      cookieStorage = FileStorage(cookieDir);
    }

    final jar = PersistCookieJar(
      storage: cookieStorage,
      persistSession: true, // keep session cookies without Expires
    );
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        followRedirects: false,
        validateStatus: (s) => s != null && s >= 200 && s < 400,
        headers: {'User-Agent': AppUserAgent.http},
      ),
    );
    dio.interceptors.add(CookieManager(jar));
    return TrainlogHttpClient._(dio, jar);
  }

  // Expose authenticated requests
  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? query}) {
    debugLog('GET $path');
    return dio.get(path, queryParameters: query);
  }

  Future<Response<T>> post<T>(String path, Map<String, dynamic> data) {
    debugLog('POST $path');
    return dio.post(
      path,
      data: data,
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
  }

  Future<Response<T>> safeGet<T>(
    String path, {
    Map<String, dynamic>? query,
    ResponseType responseType = ResponseType.json,
    bool followRedirects = true,
    int maxRedirects = 5,
    Map<String, dynamic>? headers,
    ValidateStatus? validate,
  }) {
    debugLog('safeGet $path (${responseType.name})');
    return safeGetWithRetry(() {
      return dio.get<T>(
        path,
        queryParameters: query,
        options: Options(
          followRedirects: followRedirects,
          maxRedirects: maxRedirects,
          responseType: responseType,
          headers: headers,
          validateStatus: validate ??
              (s) => s != null && s >= 200 && s < 400,
        ),
      );
    });
  }

  Future<Response<T>> safeGetWithRetry<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      final res = await request();
      debugLog('response ${res.statusCode}');
      return res;
    } on DioException catch (e) {
      if (e.response?.statusCode == 500) {
        debugPrint("Error - retry $e");
        await Future.delayed(const Duration(milliseconds: 300));
        final res = await request(); // retry once
        debugLog('retry response ${res.statusCode}');
        return res;
      }
      debugLog('safeGet failed: ${e.type} ${e.message}', level: LogLevel.error);
      rethrow;
    }
  }

  Future<Response<T>> safePost<T>(
    String path, {
    Map<String, dynamic>? query,
    Object? data,
    String contentType = Headers.formUrlEncodedContentType,
    Map<String, dynamic>? headers,
    bool followRedirects = false,
    int maxRedirects = 5,
    ValidateStatus? validateStatus,
  }) {
    debugLog('safePost $path');
    return dio.post<T>(
      path,
      queryParameters: query,
      data: data,
      options: Options(
        contentType: contentType,
        headers: headers,
        followRedirects: followRedirects,
        maxRedirects: maxRedirects,
        validateStatus: validateStatus ?? (s) => s != null && s >= 200 && s < 500,
      ),
    );
  }
}
