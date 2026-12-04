import 'package:flutter/foundation.dart';

import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/services/geo_permission_service.dart';

/// State of the first-launch introduction: which page shows, and the last
/// page's choice about the location.
class OnboardingController extends ChangeNotifier {
  OnboardingController({
    required this.settings,
    this.geo = const GeoPermissionService(),
  });

  final SettingsProvider settings;
  final GeoPermissionService geo;

  /// Four introduction pages, then the location page.
  static const pageCount = 5;

  /// The location page is the last step and carries its own actions
  /// instead of the shared "Next" button.
  static const locationPageIndex = pageCount - 1;

  int _page = 0;
  bool _disposed = false;

  int get page => _page;
  bool get isLast => _page == pageCount - 1;
  bool get onLocationPage => _page == locationPageIndex;

  /// The page view moved to [page].
  set page(int page) {
    if (page == _page) return;
    _page = page;
    notifyListeners();
  }

  /// Ends the introduction (after the last page).
  void complete() => settings.completeOnboarding();

  /// Explicit user action: ask the OS for permission, then proceed
  /// regardless of the outcome (the service records a refusal).
  Future<void> activateLocation() async {
    final granted = await geo.requestPermission(settings);
    if (granted) settings.setMapDisplayUserLocationMarker(true);
    if (_disposed) return;
    await settings.completeOnboarding();
  }

  /// Bypasses the system prompt entirely and remembers the refusal.
  void skipLocation() {
    settings.setRefusedToSharePosition(true);
    settings.completeOnboarding();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
