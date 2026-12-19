import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/inbox/cupertino/inbox_cupertino_view.dart';
import 'package:trainlog_app/features/inbox/inbox_controller.dart';
import 'package:trainlog_app/features/inbox/material/inbox_material_view.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/design.dart';

/// Trainlog's news ("News & Updates"), opened from the menu's inbox. The
/// state lives in [InboxController]; each design has its own view.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  static String pageTitle(BuildContext context) =>
      AppLocalizations.of(context)!.inboxPageTitle;

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsProvider>();
    final trainlog = context.read<TrainlogProvider>();
    return ChangeNotifierProvider(
      create: (_) => InboxController(
        () => trainlog.fetchNews(settings),
        auth: trainlog,
      ),
      child: PlatformView(
        material: (_) => const InboxMaterialView(),
        cupertino: (_) => const InboxCupertinoView(),
      ),
    );
  }
}
