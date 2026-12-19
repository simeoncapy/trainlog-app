import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/features/onboarding/onboarding_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';

/// The first-launch introduction on iOS: each page shows a symbol in a
/// tinted circle, a Space Grotesk title and a grey line. Under the pages,
/// iOS page dots and "Next" as a glass capsule with an amber icon and
/// label. The last page asks for the location: "Activate location" as the
/// same capsule, "Not now" as a plain text button under it.
class OnboardingCupertinoView extends StatefulWidget {
  const OnboardingCupertinoView({super.key});

  @override
  State<OnboardingCupertinoView> createState() =>
      _OnboardingCupertinoViewState();
}

class _OnboardingCupertinoViewState extends State<OnboardingCupertinoView> {
  final _pages = PageController();
  late final OnboardingController _onboarding = context
      .read<OnboardingController>();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 350),
    curve: Curves.easeInOut,
  );

  void _next() {
    if (_onboarding.isLast) {
      _onboarding.complete();
    } else {
      _goTo(_onboarding.page + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final onboarding = context.watch<OnboardingController>();

    final pages = [
      _Page(
        icon: CupertinoIcons.map,
        tint: AppColors.amber,
        title: loc.onboardingPage1Title,
        subtitle: loc.onboardingPage1Subtitle,
      ),
      _Page(
        icon: CupertinoIcons.chart_bar_alt_fill,
        tint: AppColors.blue,
        title: loc.onboardingPage2Title,
        subtitle: loc.onboardingPage2Subtitle,
      ),
      _Page(
        icon: CupertinoIcons.share,
        tint: AppColors.modeTram,
        title: loc.onboardingPage3Title,
        subtitle: loc.onboardingPage3Subtitle,
      ),
      _Page(
        icon: CupertinoIcons.rosette,
        tint: AppColors.violet,
        title: loc.onboardingPage4Title,
        subtitle: loc.onboardingPage4Subtitle,
      ),
      _Page(
        icon: CupertinoIcons.location_fill,
        tint: AppColors.amber,
        title: loc.onboardingLocationTitle,
        subtitle: loc.onboardingLocationSubtitle,
      ),
    ];

    return CupertinoPageScaffold(
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => onboarding.page = i,
                children: pages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilterPageDots(
                      count: OnboardingController.pageCount,
                      current: onboarding.page,
                      onSelect: _goTo,
                    ),
                    const SizedBox(height: 16),
                    LiquidGlass(
                      padding: const EdgeInsets.all(4),
                      child: onboarding.onLocationPage
                          ? GlassPrimaryButton(
                              key: const ValueKey('onboarding-location'),
                              label: loc.onboardingLocationActivate,
                              icon: CupertinoIcons.location_fill,
                              filled: false,
                              onPressed: onboarding.activateLocation,
                            )
                          : GlassPrimaryButton(
                              key: const ValueKey('onboarding-next'),
                              label: onboarding.isLast
                                  ? loc.onboardingGetStarted
                                  : loc.nextButton,
                              icon: CupertinoIcons.arrow_right,
                              filled: false,
                              onPressed: _next,
                            ),
                    ),
                    // Same height on every page, so the dots don't jump.
                    SizedBox(
                      height: 48,
                      child: onboarding.onLocationPage
                          ? CupertinoButton(
                              key: const ValueKey('onboarding-skip'),
                              padding: EdgeInsets.zero,
                              onPressed: onboarding.skipLocation,
                              child: Text(
                                loc.onboardingLocationSkip,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: CupertinoColors.secondaryLabel
                                          .resolveFrom(context),
                                      letterSpacing: 0,
                                    ),
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One page: the symbol in a circle of its tint, the title, the line.
/// Centred when it fits, scrolling on small screens.
class _Page extends StatelessWidget {
  const _Page({
    required this.icon,
    required this.tint,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 32).clamp(0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 52, color: tint),
              ),
              const SizedBox(height: 36),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTheme.displayFont.copyWith(
                  fontSize: text.headlineMedium?.fontSize,
                  color: CupertinoColors.label.resolveFrom(context),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
