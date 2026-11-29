import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;

/// One iOS action tile, as in the trip details sheet's action row (Apple
/// Maps' place actions): a rounded rectangle (continuous corners) with the
/// icon above the label, in the tile's colours.
class AppActionTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  /// Null disables the tile, which turns grey (opaque, not dimmed).
  final VoidCallback? onTap;

  const AppActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  @override
  State<AppActionTile> createState() => _AppActionTileState();
}

class _AppActionTileState extends State<AppActionTile> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final fg = enabled
        ? widget.foreground
        : CupertinoColors.tertiaryLabel.resolveFrom(context);
    final bg = enabled
        ? widget.background
        : CupertinoColors.systemGrey5.resolveFrom(context);
    // A plain tap recognizer (not CupertinoButton, which keeps the pointer):
    // a vertical drag starting on a tile must still move the sheet.
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedOpacity(
          opacity: _pressed ? 0.45 : 1,
          duration: Duration(milliseconds: _pressed ? 10 : 150),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: bg,
              shape: const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
            child: SizedBox(
              height: 64,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.icon, color: fg, size: 22),
                    const SizedBox(height: 4),
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
