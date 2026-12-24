import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/utils/date_utils.dart';

/// How a trip reads in the list of a tag's or a ticket's trips.
extension LinkedTripText on Trips {
  String get routeText => '$originStation → $destinationStation';

  /// Its day, unless its date is unknown.
  String? dayText(BuildContext context) =>
      startDatetime.year == unknownPast.year ||
          startDatetime.year == unknownFuture.year
      ? null
      : formatDateShort(context, startDatetime);
}
