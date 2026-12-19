import 'package:flutter/material.dart';

/// The app's root `ScaffoldMessenger` and `Navigator`, given to the app
/// widget (lib/app). They live in lib/ui because the adaptive messages
/// (`AdaptiveInformationMessage`) show through them without a
/// `BuildContext`, and lib/ui does not depend on lib/app.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
