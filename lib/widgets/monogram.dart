import 'package:flutter/material.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';

class Monogram extends StatelessWidget {
  final String username;
  final bool highlight;

  final double size;

  const Monogram({
    super.key,
    required this.username,
    required this.highlight,
    this.size = 44,
  });

  static const _palette = <Color>[
    AppColors.blue,
    AppColors.modeBus,
    AppColors.modeTram,
    AppColors.modeAir,
    AppColors.modeFerry,
    AppColors.violet,
    AppColors.amberDk,
  ];

  @override
  Widget build(BuildContext context) {
    final letter =
        username.isEmpty ? '?' : username.substring(0, 1).toUpperCase();
    final color = _palette[username.hashCode.abs() % _palette.length];

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border:
            highlight ? Border.all(color: AppColors.amber, width: 2) : null,
      ),
      child: Text(
        letter,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 18 / 44,
          fontWeight: FontWeight.bold,
          // The iOS search page has no Material to give them.
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}