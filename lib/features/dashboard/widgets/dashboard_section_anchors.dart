import 'package:flutter/widgets.dart';
import 'package:trainlog_app/features/dashboard/dashboard_controller.dart';

/// The scroll side of the section pill bar, shared by both views: one key per
/// section, a tap on a pill scrolls to its section, and scrolling moves the
/// active pill to the last section whose top has passed the top of the list
/// (as on the trip edit page).
class DashboardSectionAnchors {
  DashboardSectionAnchors(this._controller) {
    scrollController.addListener(_sync);
  }

  final DashboardController _controller;
  final ScrollController scrollController = ScrollController();

  /// Put on the scroll view, to measure the sections against it.
  final GlobalKey viewportKey = GlobalKey();

  final Map<DashboardSection, GlobalKey> _keys = {
    for (final s in DashboardSection.values) s: GlobalKey(),
  };

  /// True while a tap animates the list, so the pill asked for is not
  /// overridden by the sections scrolled past on the way.
  bool _anchorScrolling = false;

  GlobalKey keyOf(DashboardSection section) => _keys[section]!;

  Future<void> scrollTo(DashboardSection section) async {
    final target = _keys[section]?.currentContext;
    _controller.activeSection = section;
    if (target == null) return;
    _anchorScrolling = true;
    try {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } finally {
      _anchorScrolling = false;
    }
  }

  void _sync() {
    if (_anchorScrolling || !scrollController.hasClients) return;
    final viewport =
        viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null || !viewport.attached) return;

    DashboardSection? active;
    for (final entry in _keys.entries) {
      final box = entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      if (box.localToGlobal(Offset.zero, ancestor: viewport).dy <= 24) {
        active = entry.key;
      }
    }
    final position = scrollController.position;
    // The last section rarely reaches the top: the end of the list counts.
    if (position.pixels >= position.maxScrollExtent - 8 &&
        position.maxScrollExtent > 0) {
      active = DashboardSection.values.last;
    }
    _controller.activeSection = active ?? DashboardSection.values.first;
  }

  void dispose() => scrollController.dispose();
}
