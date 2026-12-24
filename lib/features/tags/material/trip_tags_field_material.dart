import 'package:flutter/material.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';

/// The tags of a trip form on Android: a labelled card.
class TripTagsFieldMaterial extends StatelessWidget {
  const TripTagsFieldMaterial({super.key, required this.chips});

  final Widget chips;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 20),
      TripFormSectionLabel(AppLocalizations.of(context)!.menuTagsTitle),
      const SizedBox(height: 8),
      TripFormCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [chips],
      ),
    ],
  );
}
