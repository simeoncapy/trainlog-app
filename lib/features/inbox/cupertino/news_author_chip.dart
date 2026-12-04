import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:material_symbols_icons/symbols.dart';

import 'package:trainlog_app/ui/tokens/app_colors.dart';

/// A news' author as a small capsule: amber with a crown for Trainlog's
/// admin, a grey fill for the others.
class NewsAuthorChip extends StatelessWidget {
  const NewsAuthorChip({
    super.key,
    required this.author,
    required this.isAdmin,
  });

  final String author;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final foreground = isAdmin
        ? AppColors.navy
        : CupertinoColors.secondaryLabel.resolveFrom(context);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: foreground,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: isAdmin
            ? CupertinoTheme.of(context).primaryColor
            : CupertinoColors.tertiarySystemFill.resolveFrom(context),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAdmin) ...[
              Icon(Symbols.crown, size: 14, color: foreground, fill: 1),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
