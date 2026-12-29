import 'package:flutter/material.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_app_bar.dart';
import 'package:trainlog_app/widgets/trainlog_web_page.dart';

/// A friend's trip, on its public page of the website (as the web
/// dashboard links it).
class DashboardWebTripPage extends StatelessWidget {
  const DashboardWebTripPage({super.key, required this.tripId});

  final int tripId;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AdaptiveAppBar(title: loc.dashboardSectionFriends),
      body: SafeArea(
        top: false,
        child: TrainlogWebPage(
          trainlogPage: 'public/trip/$tripId',
          publicPage: true,
        ),
      ),
    );
  }
}
