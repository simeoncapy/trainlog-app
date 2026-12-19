import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/utils/platform_utils.dart';

/// How the views name and draw a [TripVisibility]: the model in `lib/core`
/// knows neither the translations nor the icons.
extension TripVisibilityView on TripVisibility {
  String label(AppLocalizations loc) {
    switch (this) {
      case TripVisibility.public:
        return loc.visibilityPublic;
      case TripVisibility.friends:
        return loc.visibilityFriends;
      case TripVisibility.private:
        return loc.visibilityPrivate;
    }
  }

  String longLabel(AppLocalizations loc) {
    switch (this) {
      case TripVisibility.public:
        return loc.visibilityPublicLong;
      case TripVisibility.friends:
        return loc.visibilityFriendsLong;
      case TripVisibility.private:
        return loc.visibilityPrivateLong;
    }
  }

  IconData icon() {
    switch (this) {
      case TripVisibility.public:
        return AdaptiveIcons.visibilityPublic;
      case TripVisibility.friends:
        return AdaptiveIcons.visibilityFriends;
      case TripVisibility.private:
        return AdaptiveIcons.visibilityPrivate;
    }
  }
}
