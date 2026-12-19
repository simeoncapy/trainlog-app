import 'package:flutter/widgets.dart';
import 'package:trainlog_app/features/trips_edit_copy/edit_trip_section.dart';

/// The section chips of a trip form page, as anchors: a tap scrolls the form
/// to a section, and scrolling selects the section the user reached.
///
/// The page gives its scroll view [anchorScrollKey] and [anchorScroll], and
/// wraps each block in [anchorSection].
mixin SectionAnchors<T extends StatefulWidget> on State<T> {
  /// The sections of the page, in the order they appear.
  List<EditTripSection> get anchorSections;

  final ScrollController anchorScroll = ScrollController();
  final GlobalKey anchorScrollKey = GlobalKey();
  late final Map<EditTripSection, GlobalKey> _keys = {
    for (final section in anchorSections) section: GlobalKey(),
  };

  late EditTripSection activeSection = anchorSections.first;

  /// True while a chip tap animates the scroll view, so the chip asked for
  /// is not overridden by the sections scrolled past on the way.
  bool _anchorScrolling = false;

  @override
  void initState() {
    super.initState();
    anchorScroll.addListener(_syncActiveSection);
  }

  @override
  void dispose() {
    anchorScroll.dispose();
    super.dispose();
  }

  /// [child], keyed so the chips can scroll to it.
  Widget anchorSection(EditTripSection section, Widget child) =>
      KeyedSubtree(key: _keys[section], child: child);

  Future<void> scrollToSection(EditTripSection section) async {
    final target = _keys[section]?.currentContext;
    if (target == null) return;

    setState(() {
      activeSection = section;
      _anchorScrolling = true;
    });

    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );

    if (!mounted) return;
    setState(() => _anchorScrolling = false);
  }

  /// The active section is the last one whose top has passed the top of the
  /// form; the end of the form counts as reaching the last one.
  void _syncActiveSection() {
    if (_anchorScrolling || !anchorScroll.hasClients) return;

    final viewport =
        anchorScrollKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null) return;

    EditTripSection? active;
    for (final entry in _keys.entries) {
      final box = entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null) continue;
      if (box.localToGlobal(Offset.zero, ancestor: viewport).dy <= 24) {
        active = entry.key;
      }
    }

    final position = anchorScroll.position;
    if (position.pixels >= position.maxScrollExtent - 8) {
      active = anchorSections.last;
    }

    if (active != null && active != activeSection) {
      setState(() => activeSection = active!);
    }
  }
}
