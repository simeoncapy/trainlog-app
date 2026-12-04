import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';

/// A routing page that answers what the test scripts.
class FakeRoutingPage extends TrainlogWebPageController {
  Map<String, dynamic>? route;
  bool? newRouter = true;
  bool accepts = true;
  final calls = <String>[];

  @override
  Future<Map<String, dynamic>?> readRoute() async => route;

  @override
  Future<bool?> readNewRouter() async => newRouter;

  @override
  Future<bool> setNewRouter(bool value) async {
    calls.add('router:$value');
    return accepts;
  }

  @override
  Future<bool> setFreehand(bool value) async {
    calls.add('freehand:$value');
    return accepts;
  }
}

Map<String, dynamic> routeVia(String name, {double length = 1000}) => {
  'ok': true,
  'path': [
    [48.8, 2.3],
    [45.7, 4.8],
  ],
  'waypoints': [
    {'name': name, 'lat': 47.0, 'lng': 3.0},
    {'name': '', 'lat': 46.0, 'lng': 4.0},
  ],
  'trip_length': length,
  'estimated_trip_duration': 7200,
};
