import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/friends_provider.dart';
import 'package:trainlog_app/core/providers/tags_provider.dart';
import 'package:trainlog_app/features/friends/cupertino/friends_cupertino_view.dart';
import 'package:trainlog_app/features/friends/friends_page_controller.dart';
import 'package:trainlog_app/features/friends/material/friends_material_view.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/ui/design.dart';

/// The user's friends, with the friend requests received and sent.
class FriendsPage extends StatelessWidget {
  const FriendsPage({super.key, required this.onPrimaryActionsReady});

  /// Gives the Material shell its FAB; the iOS view has its own button.
  final SetPrimaryActions onPrimaryActionsReady;

  /// Opens the page over the current one, outside the shell's menu; completes
  /// once it is closed.
  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    AdaptivePageRoute.route<void>(
      (_) => PlatformView(
        material: (_) => const FriendsMaterialPage(),
        cupertino: (_) => Material(
          type: MaterialType.transparency,
          child: FriendsPage(onPrimaryActionsReady: (_) {}),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => FriendsPageController(
      context.read<FriendsProvider>(),
      onFriendsChanged: context.read<TagsProvider>().refresh,
    )..refresh(),
    child: PlatformView(
      material: (_) =>
          FriendsMaterialView(onPrimaryActionsReady: onPrimaryActionsReady),
      cupertino: (_) => const FriendsCupertinoView(),
    ),
  );
}
