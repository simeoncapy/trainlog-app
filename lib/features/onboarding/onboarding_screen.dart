import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/features/onboarding/cupertino/onboarding_cupertino_view.dart';
import 'package:trainlog_app/features/onboarding/material/onboarding_material_view.dart';
import 'package:trainlog_app/features/onboarding/onboarding_controller.dart';
import 'package:trainlog_app/ui/design.dart';

/// The first-launch introduction. The state lives in
/// [OnboardingController]; each design has its own view.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          OnboardingController(settings: context.read<SettingsProvider>()),
      child: PlatformView(
        material: (_) => const OnboardingMaterialView(),
        cupertino: (_) => const OnboardingCupertinoView(),
      ),
    );
  }
}
