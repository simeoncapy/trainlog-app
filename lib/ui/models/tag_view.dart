import 'package:flutter/widgets.dart';
import 'package:trainlog_app/core/data/models/tag.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';

/// The colour of a tag, which the server keeps as `#rrggbb`; grey when it is
/// written in another way.
Color tagColour(String hex) {
  final digits = hex.startsWith('#') ? hex.substring(1) : hex;
  final value = digits.length == 6 ? int.tryParse(digits, radix: 16) : null;
  if (value == null) return AppColors.modeWalk;
  return Color.fromARGB(
    255,
    (value >> 16) & 0xFF,
    (value >> 8) & 0xFF,
    value & 0xFF,
  );
}

String tagColourCode(Color colour) {
  String two(double channel) =>
      (channel * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${two(colour.r)}${two(colour.g)}${two(colour.b)}';
}

/// Dark or light text, whichever reads better on [background].
Color onTagColour(Color background) {
  final luminance = background.computeLuminance();
  final onDark = 1.05 / (luminance + 0.05);
  final onLight =
      (luminance + 0.05) / (AppColors.navy.computeLuminance() + 0.05);
  return onDark > onLight ? AppColors.lightBg : AppColors.navy;
}

extension TagTypeView on TagType {
  String label(AppLocalizations loc) => switch (this) {
    TagType.voyage => loc.tagTypeVoyage,
    TagType.collection => loc.tagTypeCollection,
  };

  String help(AppLocalizations loc) => switch (this) {
    TagType.voyage => loc.tagTypeVoyageHelp,
    TagType.collection => loc.tagTypeCollectionHelp,
  };
}

extension TagView on Tag {
  /// "Voyage · 12 trips", and whose it is when it is someone else's.
  String summary(AppLocalizations loc) => [
    type.label(loc),
    loc.addTripOperatorTripCount(tripCount),
    if (!isOwner) loc.tagSharedBy(owner),
  ].join(' · ');
}
