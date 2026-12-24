import 'package:flutter/material.dart';
import 'package:trainlog_app/ui/models/tag_view.dart';

/// A tag as a capsule of its own colour, the same on both designs: the
/// colour is the user's, not the theme's.
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.name,
    required this.colour,
    this.onTap,
    this.onRemove,
  });

  final String name;

  /// `#rrggbb`.
  final String colour;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final background = tagColour(colour);
    final foreground = onTagColour(background);
    return Semantics(
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.only(left: 12, right: onRemove == null ? 12 : 4),
          constraints: const BoxConstraints(minHeight: 32),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                ),
              ),
              if (onRemove != null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onRemove,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.close,
                      size: 18,
                      color: foreground,
                      semanticLabel: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The colour of a tag in front of its name in a list.
class TagDot extends StatelessWidget {
  const TagDot({super.key, required this.colour, this.size = 16});

  final String colour;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: tagColour(colour),
      shape: BoxShape.circle,
    ),
  );
}
