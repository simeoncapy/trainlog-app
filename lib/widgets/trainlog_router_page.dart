import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview_forge/flutter_inappwebview_forge.dart' hide debugLog;
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';
import 'package:trainlog_app/features/user/session_expiry_host.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/utils/app_user_agent.dart';
import 'package:trainlog_app/utils/debug_log.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';

class TripRoutingData{
  String? text;
  final double? distanceM;
  final double? durationS;

  TripRoutingData({
    this.text,
    this.distanceM,
    this.durationS,
  });
}

class TrainlogRouterPage extends StatefulWidget {
  final String tripData;
  final VehicleType vehicleType;

  /// Drives the page's router choice when it changes; null leaves the choice
  /// to whoever drives it through [controller].
  final bool? isNewRouter;
  final TrainlogWebPageController controller;
  final ValueChanged<TripRoutingData>? onRouteInfoChanged;
  final ValueChanged<bool>? onLoading;
  final ValueChanged<bool>? onRoutingError;

  const TrainlogRouterPage({
    super.key,
    required this.tripData,
    required this.vehicleType,
    this.isNewRouter,
    required this.controller,
    this.onRouteInfoChanged,
    this.onLoading,
    this.onRoutingError,
  });

  @override
  State<TrainlogRouterPage> createState() => _TrainlogRouterPageState();
}

class _TrainlogRouterPageState extends State<TrainlogRouterPage> {
  InAppWebViewController? _webController;
  TrainlogProvider? _provider;

  Uri? _uri;
  String? _allowedHost;
  WebUri? _cookieWebUri;

  bool _cookiesInjected = false;
  bool _injecting = false;
  int? _injectedGeneration;

  bool _lastLoadingState = false;
  bool _lastRoutingErrorState = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_provider != null) return;

    _provider = context.read<TrainlogProvider>();

    final baseUrl = _provider!.generateUserUrl(
      widget.vehicleType.isAir() ? 'air_routing/${widget.vehicleType.toShortString()}' : 'routing',
      publicPage: false,
    );

    final parsed = Uri.parse(baseUrl);
    _uri = parsed.replace(queryParameters: {
      ...parsed.queryParameters,
      'type': widget.vehicleType.toShortString(),
      'fromApp': 'true',
    });

    _allowedHost = _uri!.host;
    _cookieWebUri = WebUri(
      '${_uri!.scheme}://${_uri!.host}${_uri!.hasPort ? ':${_uri!.port}' : ''}',
    );
    debugLog('Router page: uri=$_uri', level: LogLevel.info);

    _injectCookies();
    // Opening the router is an action needing the session.
    if (_provider!.sessionExpired) {
      final provider = _provider!;
      WidgetsBinding.instance.addPostFrameCallback((_) => provider.requestLogin());
    }
  }

  @override
  void didUpdateWidget(covariant TrainlogRouterPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isNewRouter = widget.isNewRouter;
    if (isNewRouter != null && isNewRouter != oldWidget.isNewRouter) {
      _lastRoutingErrorState = false;
      _setRouterToggle(isNewRouter);
    }
  }

  @override
  void dispose() {
    _webController = null;
    super.dispose();
  }

  Future<void> _injectCookies() async {
    if (_injecting) return;
    _injecting = true;

    final provider = _provider;
    final cookieWebUri = _cookieWebUri;
    if (provider == null || cookieWebUri == null) return;

    try {
      final generation = provider.sessionGeneration;
      final cookies = await provider.getCookiesForWebView();
      debugLog('Router page: injecting ${cookies.length} cookie(s) for WebView', level: LogLevel.info);
      if (!mounted) return;

      final cookieManager = CookieManager.instance();
      for (final c in cookies) {
        if (!mounted) return;
        await cookieManager.setCookie(
          url: cookieWebUri,
          name: c.name,
          value: c.value,
          domain: c.domain,
          path: c.path ?? '/',
          isHttpOnly: c.httpOnly,
          isSecure: c.secure,
        );
      }

      if (!mounted) return;
      setState(() {
        _cookiesInjected = true;
        _injectedGeneration = generation;
      });
    } finally {
      _injecting = false;
    }
  }

  URLRequest _buildInitialRequest() {
    final uri = _uri;
    if (uri == null) return URLRequest(url: WebUri('about:blank'));

    final body = Uri(queryParameters: {'trip_data': widget.tripData}).query;
    return URLRequest(
      url: WebUri(uri.toString()),
      method: 'POST',
      body: Uint8List.fromList(utf8.encode(body)),
      headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
    );
  }

  Future<void> _setRouterToggle(bool value) async {
    final c = _webController;
    if (c == null) return;

    await c.evaluateJavascript(source: """
      (function () {
        const cb = document.getElementById('newRouterToggle');
        if (!cb || cb.checked === $value) return;
        cb.checked = $value;
        switchRouter();
      })();
    """);
  }

  void _setLoading(bool v) {
    if (v == _lastLoadingState) return;
    _lastLoadingState = v;
    widget.onLoading?.call(v);
  }

  void _setRoutingError(bool v) {
    if (v == _lastRoutingErrorState) return;
    _lastRoutingErrorState = v;
    widget.onRoutingError?.call(v);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TrainlogProvider>();

    if (!provider.isAuthenticated || provider.username == null) {
      return const Center(child: Text('You must be logged in to view this page'));
    }

    if (provider.sessionExpired) {
      return const SessionExpiredPlaceholder();
    }

    // Logged back in since the cookies were copied: copy the new ones.
    if (_injectedGeneration != null &&
        _injectedGeneration != provider.sessionGeneration) {
      _injectedGeneration = null;
      _cookiesInjected = false;
      _injectCookies();
    }

    if (!_cookiesInjected) {
      return const Center(child: CircularProgressIndicator());
    }

    return InAppWebView(
      initialUrlRequest: _buildInitialRequest(),
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        domStorageEnabled: true,
        useShouldOverrideUrlLoading: true,
        mediaPlaybackRequiresUserGesture: false,
        allowsInlineMediaPlayback: true,
        transparentBackground: false,
        applicationNameForUserAgent: AppUserAgent.token,
        isInspectable: kDebugMode,
      ),
      onConsoleMessage: (_, msg) => debugLog('JS: ${msg.message}', level: LogLevel.info),
      onLoadStart: (_, __) {
        debugLog('Router page: load start', level: LogLevel.info);
        _setLoading(true);
        _setRoutingError(false);
      },
      onWebViewCreated: (controller) {
        _webController = controller;
        widget.controller.attach(controller);

        controller.addJavaScriptHandler(
          handlerName: 'routingEvent',
          callback: (args) {
            if (args.isEmpty || args.first is! Map) return null;
            final payload = Map<String, dynamic>.from(args.first as Map);

            switch (payload['event'] as String?) {
              case 'loading':
                final isLoading = payload['isLoading'] == true;
                // A new routing attempt (e.g. after the user moved a peg to
                // fix the route) clears any previous routing error.
                if (isLoading) _setRoutingError(false);
                _setLoading(isLoading);

              case 'routeInfo':
                // A successfully computed route means the error is resolved.
                _setRoutingError(false);
                widget.onRouteInfoChanged?.call(TripRoutingData(
                  text: payload['text']?.toString() ?? '',
                  distanceM: num.tryParse(payload['distanceM'].toString())?.toDouble(),
                  durationS: num.tryParse(payload['durationS'].toString())?.toDouble(),
                ));

              case 'routingError':
                _setRoutingError(true);
                _setLoading(false);

              case 'saveTripDone':
                debugLog('Save trip done: ${payload['ok']}, data: ${payload['trip']}', level: LogLevel.info);
                widget.controller.onSaveTripDone(
                  payload['ok'] == true,
                  payload['trip'],
                );

              case 'saveError':
                debugLog('Router save error: ${payload['message']}', level: LogLevel.error);
                widget.controller.onSaveTripDone(false, payload['message']);
            }

            return null;
          },
        );
      },
      onLoadStop: (controller, loadedUrl) async {
        if (!mounted) return;
        debugLog('Router page: load stop → ${loadedUrl?.path}', level: LogLevel.info);
        if (loadedUrl?.path == '/login') provider.reportSessionExpired();
        widget.controller.markReady();
      },
      onReceivedError: (_, __, ___) {
        debugLog('Router page: received error', level: LogLevel.error);
        _setLoading(false);
      },
      onReceivedHttpError: (_, __, ___) {
        debugLog('Router page: received HTTP error', level: LogLevel.error);
        _setLoading(false);
      },
      shouldOverrideUrlLoading: (_, action) async {
        if (!mounted) return NavigationActionPolicy.CANCEL;
        final uri = action.request.url;
        if (uri == null) return NavigationActionPolicy.CANCEL;
        if (_allowedHost != null && uri.host == _allowedHost) {
          return NavigationActionPolicy.ALLOW;
        }
        return NavigationActionPolicy.CANCEL;
      },
    );
  }
}