import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/user/cupertino/login_cupertino_view.dart';
import 'package:trainlog_app/features/user/login_controller.dart';
import 'package:trainlog_app/features/user/material/login_material_view.dart';
import 'package:trainlog_app/ui/design.dart';

/// The login page, shown while nobody is signed in. The state lives in
/// [LoginController]; each design has its own view.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginController(
        auth: context.read<TrainlogProvider>(),
        settings: context.read<SettingsProvider>(),
      ),
      child: PlatformView(
        material: (_) => const LoginMaterialView(),
        cupertino: (_) => const LoginCupertinoView(),
      ),
    );
  }
}
