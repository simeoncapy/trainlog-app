import 'package:flutter/cupertino.dart';

/// The large title of an iOS page: the page's name in the Trainlog display
/// font (Space Grotesk bold, the Cupertino theme's large title style).
///
/// Only the text: each page places it (beside its glass buttons, above a
/// form, centred on the login page).
///
/// Hand-made: the package's `GlassLargeTitle` takes a size and a weight but
/// no font family, so its title would be in the body font where the app's
/// titles are Space Grotesk; it is also a whole collapsing header driving
/// the page's scroll, which these pages do not have.
class AppLargeTitle extends StatelessWidget {
  const AppLargeTitle(
    this.title, {
    super.key,
    this.singleLine = true,
    this.textAlign,
  });

  final String title;

  /// One line, cut with an ellipsis (a title beside buttons). False lets a
  /// long title wrap (a title alone above its content).
  final bool singleLine;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      maxLines: singleLine ? 1 : null,
      overflow: singleLine ? TextOverflow.ellipsis : null,
      textAlign: textAlign,
      style: CupertinoTheme.of(context).textTheme.navLargeTitleTextStyle,
    );
  }
}
