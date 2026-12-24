import 'package:flutter/material.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_app_bar.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/ui/cupertino/glass_bare_page.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/widgets/trainlog_web_page.dart';

/// What a friend shows of their trips: their profile on the website.
class FriendProfilePage extends StatelessWidget {
  const FriendProfilePage({super.key, required this.username});

  final String username;

  static Future<void> open(BuildContext context, String username) =>
      Navigator.of(context).push(
        AdaptivePageRoute.route<void>(
          (_) => FriendProfilePage(username: username),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final profile = TrainlogWebPage(
      trainlogPage: 'public/${Uri.encodeComponent(username)}',
      publicPage: true,
    );
    return PlatformView(
      material: (context) => Scaffold(
        appBar: AdaptiveAppBar(
          title: username,
          onBack: () => Navigator.of(context).pop(),
        ),
        body: SafeArea(top: false, child: profile),
      ),
      cupertino: (_) => Material(
        type: MaterialType.transparency,
        child: GlassBarePage(
          title: username,
          slivers: [SliverFillRemaining(child: profile)],
        ),
      ),
    );
  }
}
