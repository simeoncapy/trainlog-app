import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

/// A small ⓘ button opening a Liquid Glass popover that morphs out of it, as
/// a menu does; tapping outside closes it. For a short explanation (e.g. the
/// units of a figure), where an alert would be too heavy.
///
/// The popover is given its height, measured here offstage: in
/// liquid_glass_widgets 1.20.0, a popover measuring its own content opens
/// only once (after the first close, its measurement pass waits on a closing
/// flag that never clears), while one with a `popoverHeight` reopens fine.
class GlassInfoButton extends StatefulWidget {
  const GlassInfoButton({
    super.key,
    required this.semanticLabel,
    required this.child,
    this.width = 240,
    this.iconSize = 18,
    this.icon = CupertinoIcons.info_circle,
    this.iconColor,
    this.padding = const EdgeInsets.only(left: 6),
    this.maxHeight,
    this.overPlatformView = false,
  });

  /// The popover opens over a platform view (a web view, a native map),
  /// which the glass shader cannot read: it then blurs it with the live
  /// backdrop filter instead (the package's `platformViewBackdrop`).
  final bool overPlatformView;

  final String semanticLabel;

  /// The popover's content, padded by the popover.
  final Widget child;
  final double width;
  final double iconSize;
  final IconData icon;

  /// The icon's colour; the theme's primary colour (amber) by default. A
  /// toolbar button ([GlassButtonGroup]) takes the label colour.
  final Color? iconColor;

  /// Around the icon: a little space before it next to a figure, the
  /// toolbar items' padding in a [GlassButtonGroup].
  final EdgeInsetsGeometry padding;

  /// Caps the popover's height; longer content scrolls inside it.
  final double? maxHeight;

  static const _padding = EdgeInsets.fromLTRB(16, 14, 16, 14);

  @override
  State<GlassInfoButton> createState() => _GlassInfoButtonState();
}

class _GlassInfoButtonState extends State<GlassInfoButton> {
  final _measureKey = GlobalKey();
  double? _height;

  void _measure() {
    final box = _measureKey.currentContext?.findRenderObject() as RenderBox?;
    if (!mounted || box == null || !box.hasSize) return;
    if (box.size.height != _height) setState(() => _height = box.size.height);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final content = Padding(
      padding: GlassInfoButton._padding,
      child: widget.child,
    );
    return Stack(
      clipBehavior: Clip.none,
      // Centred in the space it is given (e.g. a toolbar capsule's height).
      alignment: Alignment.center,
      children: [
        // The content laid out offstage at the popover's width, for its height.
        Offstage(
          child: SizedBox.shrink(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: widget.width,
              maxWidth: widget.width,
              maxHeight: double.infinity,
              child: KeyedSubtree(key: _measureKey, child: content),
            ),
          ),
        ),
        lg.GlassPopover(
          popoverWidth: widget.width,
          platformViewBackdrop: widget.overPlatformView,
          // Over a platform view the plain blur leaves the text hard to
          // read: a stronger blur and a frosted tint of the page colour.
          settings: widget.overPlatformView
              ? lg.LiquidGlassSettings(
                  blur: 30,
                  thickness: 10,
                  glassColor: CupertinoColors.systemBackground
                      .resolveFrom(context)
                      .withValues(alpha: 0.72),
                )
              : null,
          popoverHeight: _height == null || widget.maxHeight == null
              ? _height
              : _height!.clamp(0, widget.maxHeight!).toDouble(),
          semanticLabel: widget.semanticLabel,
          triggerBuilder: (context, toggle) => CupertinoButton(
            padding: widget.padding,
            minimumSize: const Size(28, 28),
            onPressed: toggle,
            child: Icon(
              widget.icon,
              size: widget.iconSize,
              color:
                  widget.iconColor ?? CupertinoTheme.of(context).primaryColor,
              semanticLabel: widget.semanticLabel,
            ),
          ),
          contentBuilder: (context, close) => widget.maxHeight == null
              ? content
              : SingleChildScrollView(child: content),
        ),
      ],
    );
  }
}
