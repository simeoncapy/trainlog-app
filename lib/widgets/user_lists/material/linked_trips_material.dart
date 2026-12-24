import 'package:flutter/material.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/trips/detail_sheet/show_trip_details_sheet.dart';
import 'package:trainlog_app/ui/models/vehicle_type_view.dart';
import 'package:trainlog_app/widgets/user_lists/linked_trip_text.dart';

/// A trip of a tag or a ticket, on Android; [amount] is its share of the
/// ticket's price.
class LinkedTripTile extends StatelessWidget {
  const LinkedTripTile({super.key, required this.trip, this.amount});

  final Trips trip;
  final String? amount;

  @override
  Widget build(BuildContext context) {
    final day = trip.dayText(context);
    return ListTile(
      leading: trip.type.icon(),
      title: Text(
        trip.routeText,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: day == null ? null : Text(day),
      trailing: amount == null
          ? const Icon(Icons.chevron_right)
          : Text(amount!, style: Theme.of(context).textTheme.labelLarge),
      onTap: () => showAdaptiveTripBottomSheet(context, trip: trip),
    );
  }
}
