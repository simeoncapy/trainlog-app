import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/features/tags/cupertino/tags_cupertino_view.dart';
import 'package:trainlog_app/features/tags/material/tags_material_view.dart';
import 'package:trainlog_app/features/tags/tags_page_controller.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/design.dart';

/// The user's tags, with the invitations to the tags of their friends.
class TagsPage extends StatelessWidget {
  const TagsPage({super.key, required this.onPrimaryActionsReady});

  /// Gives the Material shell its FAB; the iOS view has its own button.
  final SetPrimaryActions onPrimaryActionsReady;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        TagsPageController(context.read<TagsProvider>())..refresh(),
    child: PlatformView(
      material: (_) =>
          TagsMaterialView(onPrimaryActionsReady: onPrimaryActionsReady),
      cupertino: (_) => const TagsCupertinoView(),
    ),
  );
}
