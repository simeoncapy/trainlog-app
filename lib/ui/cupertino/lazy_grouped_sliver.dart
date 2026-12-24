import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';

/// A long inset grouped list built row by row as it scrolls, looking like an
/// [AppGroupedSection] (which builds all its rows at once).
class LazyGroupedSliver extends StatelessWidget {
  const LazyGroupedSliver({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.dividerIndent = 16,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    const corner = Radius.circular(AppGroupedSection.radius);
    final surface = Theme.of(context).colorScheme.surface;
    final separator = CupertinoColors.separator.resolveFrom(context);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      sliver: SliverList.builder(
        itemCount: itemCount,
        itemBuilder: (context, i) => ClipRSuperellipse(
          borderRadius: BorderRadius.vertical(
            top: i == 0 ? corner : Radius.zero,
            bottom: i == itemCount - 1 ? corner : Radius.zero,
          ),
          child: ColoredBox(
            color: surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (i > 0)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: dividerIndent,
                      end: 16,
                    ),
                    child: SizedBox(
                      height: 0.5,
                      width: double.infinity,
                      child: ColoredBox(color: separator),
                    ),
                  ),
                itemBuilder(context, i),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
