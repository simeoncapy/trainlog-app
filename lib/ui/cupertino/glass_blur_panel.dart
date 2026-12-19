import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';

/// The blurred surface of the iOS searches (the map's place search, the
/// trip form's pickers): what is behind it is blurred and washed with the
/// system background, so the results read as plain text on a soft page.
///
/// Hand-made: the package's `GlassContainer` refracts what is behind it and
/// hardly blurs it, so the page stays readable through the glass and the
/// results lose their contrast (tried over a striped page, light and dark);
/// its `GlassFullScreenCover` is a modal page with its own bar and
/// transition, not a surface to lay results on.
///
/// [radius] rounds the panel (a card above the keyboard); null covers its
/// box edge to edge (the full-screen results), with a denser wash since
/// nothing frames it.
class GlassBlurPanel extends StatelessWidget {
  const GlassBlurPanel({super.key, required this.child, this.radius});

  /// The rounded card of the map's results.
  const GlassBlurPanel.card({super.key, required this.child})
    : radius = cardRadius;

  final Widget child;
  final double? radius;

  static const double cardRadius = 26;
  static const double _blurSigma = 28;
  static const double _cardWash = 0.72;
  static const double _pageWash = 0.85;

  @override
  Widget build(BuildContext context) {
    final radius = this.radius;
    return ClipRSuperellipse(
      borderRadius: BorderRadius.circular(radius ?? 0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
        child: ColoredBox(
          color: CupertinoColors.systemBackground
              .resolveFrom(context)
              .withValues(alpha: radius == null ? _pageWash : _cardWash),
          child: child,
        ),
      ),
    );
  }
}
