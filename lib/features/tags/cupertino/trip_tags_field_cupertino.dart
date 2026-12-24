import 'package:flutter/cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';

/// The tags of a trip form on iOS: a titled inset group.
class TripTagsFieldCupertino extends StatelessWidget {
  const TripTagsFieldCupertino({super.key, required this.chips});

  final Widget chips;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AddTripSectionTitle(AppLocalizations.of(context)!.menuTagsTitle),
      AppGroupedSection(
        children: [
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: chips,
            ),
          ),
        ],
      ),
    ],
  );
}
