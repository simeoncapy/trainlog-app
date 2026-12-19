import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/user/cupertino/signup_cupertino_view.dart';
import 'package:trainlog_app/features/user/material/signup_material_view.dart';
import 'package:trainlog_app/features/user/signup_controller.dart';
import 'package:trainlog_app/ui/design.dart';

/// The sign-up page, pushed from the login page. The state lives in
/// [SignupController]; each design has its own view.
class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SignupController(
        auth: context.read<TrainlogProvider>(),
        settings: context.read<SettingsProvider>(),
      ),
      child: PlatformView(
        material: (_) => const SignupMaterialView(),
        cupertino: (_) => const SignupCupertinoView(),
      ),
    );
  }
}
