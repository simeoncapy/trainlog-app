import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/features/tags/cupertino/tag_cupertino_view.dart';
import 'package:trainlog_app/features/tags/material/tag_material_view.dart';
import 'package:trainlog_app/features/tags/tag_page_controller.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/ui/design.dart';

/// One tag: its trips, and the people it is shared with.
class TagPage extends StatelessWidget {
  const TagPage({super.key, required this.tagId});

  final int tagId;

  static void open(BuildContext context, int tagId) =>
      AdaptivePageRoute.push(context, (_) => TagPage(tagId: tagId));

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) {
      final trips = context.read<TripsProvider>();
      return TagPageController(
        context.read<TagsProvider>(),
        tagId,
        loadTrips: (ids) async =>
            await trips.repository?.getTripsByIds(ids) ?? const <Trips>[],
      );
    },
    child: PlatformView(
      material: (_) => const TagMaterialView(),
      cupertino: (_) => const Material(
        type: MaterialType.transparency,
        child: TagCupertinoView(),
      ),
    ),
  );
}
