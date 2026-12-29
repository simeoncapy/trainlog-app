import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/features/dashboard/cupertino/dashboard_cupertino_view.dart';
import 'package:trainlog_app/features/dashboard/dashboard_controller.dart';
import 'package:trainlog_app/features/dashboard/material/dashboard_material_view.dart';
import 'package:trainlog_app/ui/design.dart';

/// The user's dashboard: all-time totals, the trip in progress, upcoming and
/// recent trips, the friends' trips, then the summary of a chosen year
/// (ranking, highlights, records, money, modes). The state lives in
/// [DashboardController]; each design has its own view.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final trainlog = context.read<TrainlogProvider>();
    final trips = context.read<TripsProvider>();
    return ChangeNotifierProvider(
      create: (_) => DashboardController(
        api: trainlog.dashboardApi,
        username: trainlog.username ?? '',
        findLocalTrip: trips.getTripById,
      ),
      child: PlatformView(
        material: (_) => const DashboardMaterialView(),
        cupertino: (_) => const DashboardCupertinoView(),
      ),
    );
  }
}
