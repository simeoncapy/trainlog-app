import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/user/cupertino/instance_selector_cupertino.dart';
import 'package:trainlog_app/features/user/instance_controller.dart';
import 'package:trainlog_app/features/user/material/instance_selector_material.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet.dart';
import 'package:trainlog_app/ui/design.dart';

/// The login page's instance row, opening the "Change instance" sheet. The
/// sheet's state lives in [InstanceController]; each design draws the row
/// and the sheet its own way.
class InstanceSelectorWidget extends StatelessWidget {
  const InstanceSelectorWidget({super.key});

  void _showSheet(BuildContext context) {
    final auth = context.read<TrainlogProvider>();
    final settings = context.read<SettingsProvider>();
    showAdaptiveContentSheet<void>(
      context: context,
      // The iOS sheet's ✕ and title sit level with the grab handle.
      appleHeaderBesideGrabber: true,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => InstanceController(auth: auth, settings: settings),
        child: PlatformView(
          material: (_) => const InstanceSheetMaterial(),
          cupertino: (_) => const InstanceSheetCupertino(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PlatformView(
      material: (_) =>
          InstanceSelectorMaterial(onTap: () => _showSheet(context)),
      cupertino: (_) =>
          InstanceSelectorCupertino(onTap: () => _showSheet(context)),
    );
  }
}
