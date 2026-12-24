import 'package:flutter/material.dart';
import 'package:trainlog_app/widgets/trip_form/trip_form_card.dart';

/// A [TripFormCard] of list tiles: they need a Material of their own for
/// their ripples to show over the card's colour.
class TileCard extends StatelessWidget {
  const TileCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => TripFormCard(
    children: [
      for (final child in children)
        Material(type: MaterialType.transparency, child: child),
    ],
  );
}
