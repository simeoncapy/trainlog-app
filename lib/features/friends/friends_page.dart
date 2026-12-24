import 'package:flutter/material.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_app_bar.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_page_route.dart';
import 'package:trainlog_app/ui/cupertino/glass_bare_page.dart';
import 'package:trainlog_app/ui/design.dart';
import 'package:trainlog_app/widgets/trainlog_web_page.dart';

/// The user's friends: the website's own page, until the app has one.
class FriendsPage extends StatelessWidget {
  const FriendsPage({super.key});

  /// Opens the page over the current one; completes once it is closed.
  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(AdaptivePageRoute.route<void>((_) => const _PushedFriendsPage()));

  @override
  Widget build(BuildContext context) =>
      const TrainlogWebPage(trainlogPage: 'friends');
}

class _PushedFriendsPage extends StatelessWidget {
  const _PushedFriendsPage();

  @override
  Widget build(BuildContext context) {
    final title = AppLocalizations.of(context)!.menuFriendsTitle;
    return PlatformView(
      material: (context) => Scaffold(
        appBar: AdaptiveAppBar(
          title: title,
          onBack: () => Navigator.of(context).pop(),
        ),
        body: const SafeArea(top: false, child: FriendsPage()),
      ),
      cupertino: (_) => Material(
        type: MaterialType.transparency,
        child: GlassBarePage(
          title: title,
          slivers: const [SliverFillRemaining(child: FriendsPage())],
        ),
      ),
    );
  }
}
