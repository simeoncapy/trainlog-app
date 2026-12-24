import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/tickets_provider.dart';
import 'package:trainlog_app/features/tickets/cupertino/tickets_cupertino_view.dart';
import 'package:trainlog_app/features/tickets/material/tickets_material_view.dart';
import 'package:trainlog_app/features/tickets/tickets_page_controller.dart';
import 'package:trainlog_app/navigation/nav_models.dart';
import 'package:trainlog_app/ui/design.dart';

/// The user's tickets: a row per ticket and its renewals, the current ones
/// first.
class TicketsPage extends StatelessWidget {
  const TicketsPage({super.key, required this.onPrimaryActionsReady});

  /// Gives the Material shell its FAB; the iOS view has its own button.
  final SetPrimaryActions onPrimaryActionsReady;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        TicketsPageController(context.read<TicketsProvider>())..refresh(),
    child: PlatformView(
      material: (_) =>
          TicketsMaterialView(onPrimaryActionsReady: onPrimaryActionsReady),
      cupertino: (_) => const TicketsCupertinoView(),
    ),
  );
}
