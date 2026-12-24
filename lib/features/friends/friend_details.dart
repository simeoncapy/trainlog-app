import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:trainlog_app/core/data/models/friend.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/number_formatter.dart';

/// What is under a friend's name: on a trip right now, their trips, and since
/// when. Drawn in the style of the row's subtitle.
class FriendDetails extends StatelessWidget {
  const FriendDetails(this.friend, {super.key});

  final Friend friend;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final since = friend.since;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final live = isDark ? AppColors.successDark : AppColors.successLight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (friend.isTravelling)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(color: live, shape: BoxShape.circle),
              ),
              Flexible(
                child: Text(
                  loc.friendOnTrip,
                  style: TextStyle(color: live, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        if (friend.trips > 0)
          Text(
            '${loc.addTripOperatorTripCount(friend.trips)} · '
            '${formatNumber(context, friend.km)} km',
          ),
        if (since != null)
          Text(
            loc.friendsSince(
              DateFormat.yMMMM(
                Localizations.localeOf(context).toString(),
              ).format(since),
            ),
          ),
      ],
    );
  }
}

/// The day a pending request was sent; null when it is not known.
String? friendRequestText(BuildContext context, Friend request) {
  final since = request.since;
  if (since == null) return null;
  return AppLocalizations.of(
    context,
  )!.friendRequestDate(formatDateShort(context, since));
}
