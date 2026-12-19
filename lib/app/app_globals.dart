import 'package:trainlog_app/ui/app_keys.dart';

export 'package:trainlog_app/ui/app_keys.dart';

class AppNavigator {
  static void pop<T extends Object?>([T? result]) {
    rootNavigatorKey.currentState?.pop(result);
  }
}
