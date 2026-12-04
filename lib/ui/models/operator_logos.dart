import 'package:flutter/material.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';

/// The operator logos as images: `TrainlogProvider` only knows their URLs.
extension OperatorLogos on TrainlogProvider {
  /// One image per operator of [operatorName] (operators joined by
  /// [separator]); the fallback logo for an operator without one.
  List<Image> getOperatorImages(
    String operatorName, {
    required double maxWidth,
    required double maxHeight,
    String separator = "&&",
  }) {
    ensureOperatorLogosLoaded();

    // Split multiple operators by &&
    final operators = operatorName.split(separator).map((s) => s.trim()).toList();

    // Return one image per operator
    return operators.map((op) {
      final url = operatorLogoUrl(op);

      if (url == null || url.trim().isEmpty) {
        return Image.asset(
          'assets/images/logo_fallback.png',
          width: maxWidth,
          height: maxHeight,
          fit: BoxFit.contain,
        );
      }

      return Image.network(
        url,
        width: maxWidth,
        height: maxHeight,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          final expected = progress.expectedTotalBytes;
          final loaded = progress.cumulativeBytesLoaded;
          final value = expected != null ? loaded / expected : null;

          return SizedBox(
            width: maxWidth,
            height: maxHeight,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                value: value,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stack) => Image.asset(
          'assets/images/logo_fallback.png',
          width: maxWidth,
          height: maxHeight,
          fit: BoxFit.contain,
        ),
      );
    }).toList();
  }

  /// The image of the first operator of [operatorName].
  Image getOperatorImage(
    String operatorName, {
    required double maxWidth,
    required double maxHeight,
  }) {
    final images = getOperatorImages(
      operatorName,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
    return images.first; // use first image only
  }
}
