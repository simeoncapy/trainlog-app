import 'package:flutter/material.dart';
import 'package:trainlog_app/ui/cupertino/section_chip.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/widgets/selector_pill.dart';

/// Horizontal pill bar anchoring the sections of a long page (the trip edit
/// form, the dashboard): a [SelectorPill] per section on Android, a
/// [CupertinoSectionChip] on iOS.
///
/// Tapping a pill is handled by the host, which animates its scroll view to
/// the matching section; the bar itself only keeps the active pill visible.
class SectionPillBar<T> extends StatefulWidget {
  const SectionPillBar({
    super.key,
    required this.sections,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final List<T> sections;
  final String Function(T section) label;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  State<SectionPillBar<T>> createState() => _SectionPillBarState<T>();
}

class _SectionPillBarState<T> extends State<SectionPillBar<T>> {
  final ScrollController _controller = ScrollController();
  final Map<T, GlobalKey> _pillKeys = {};

  GlobalKey _keyOf(T section) => _pillKeys.putIfAbsent(section, GlobalKey.new);

  @override
  void didUpdateWidget(covariant SectionPillBar<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Following the scroll position must not push the active pill off-screen.
    if (oldWidget.selected != widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _revealSelected() {
    final context = _pillKeys[widget.selected]?.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      alignment: 0.5,
    );
  }

  /// The strip of chips, built with one design's [chip]; [clip] and [gap]
  /// are that design's.
  Widget _strip({
    required Clip clip,
    required double gap,
    required Widget Function({
      Key? key,
      required String label,
      required bool selected,
      required VoidCallback onTap,
    })
    chip,
  }) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        clipBehavior: clip,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: widget.sections.length,
        separatorBuilder: (_, __) => SizedBox(width: gap),
        itemBuilder: (context, i) {
          final section = widget.sections[i];
          return chip(
            key: _keyOf(section),
            label: widget.label(section),
            selected: section == widget.selected,
            onTap: () => widget.onSelected(section),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PlatformView(
    material: (context) =>
        _strip(clip: Clip.hardEdge, gap: 10, chip: SelectorPill.new),
    cupertino: (context) => _strip(
      // Let the active chip's shadow spill out of the strip.
      clip: Clip.none,
      gap: 8,
      chip: CupertinoSectionChip.new,
    ),
  );
}
