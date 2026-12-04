import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_button.dart';
import 'package:trainlog_app/features/onboarding/onboarding_controller.dart';

/// The first-launch introduction on Android: pages with a coloured
/// circle, page dots and a "Next" button; the last page asks for the
/// location.
class OnboardingMaterialView extends StatefulWidget {
  const OnboardingMaterialView({super.key});

  @override
  State<OnboardingMaterialView> createState() => _OnboardingMaterialViewState();
}

class _OnboardingMaterialViewState extends State<OnboardingMaterialView> {
  final _controller = PageController();
  late final OnboardingController _onboarding =
      context.read<OnboardingController>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (!_onboarding.isLast) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _onboarding.complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final onboarding = context.watch<OnboardingController>();

    final pages = [
      _OnboardingPage(
        icon: Icons.travel_explore,
        title: loc.onboardingPage1Title,
        subtitle: loc.onboardingPage1Subtitle,
        color: colorScheme.primaryContainer,
        iconColor: colorScheme.onPrimary,
      ),
      _OnboardingPage(
        icon: Icons.bar_chart_rounded,
        title: loc.onboardingPage2Title,
        subtitle: loc.onboardingPage2Subtitle,
        color: colorScheme.secondaryContainer,
        iconColor: colorScheme.onSecondary,
      ),
      _OnboardingPage(
        icon: Icons.share,
        title: loc.onboardingPage3Title,
        subtitle: loc.onboardingPage3Subtitle,
        color: colorScheme.tertiaryContainer,
        iconColor: colorScheme.onTertiary,
      ),
      _OnboardingPage(
        icon: Icons.emoji_events,
        title: loc.onboardingPage4Title,
        subtitle: loc.onboardingPage4Subtitle,
        color: colorScheme.errorContainer,
        iconColor: colorScheme.onError,
      ),
      _LocationOnboardingPage(
        title: loc.onboardingLocationTitle,
        subtitle: loc.onboardingLocationSubtitle,
        activateLabel: loc.onboardingLocationActivate,
        skipLabel: loc.onboardingLocationSkip,
        color: colorScheme.primaryContainer,
        iconColor: colorScheme.onPrimary,
        onActivate: _onboarding.activateLocation,
        onSkip: _onboarding.skipLocation,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => _onboarding.page = i,
                itemCount: pages.length,
                itemBuilder: (_, i) => pages[i],
              ),
            ),
            _BottomControls(
              currentPage: onboarding.page,
              pageCount: OnboardingController.pageCount,
              onNext: _next,
              isLast: onboarding.isLast,
              // The location page provides its own actions.
              showNextButton: !onboarding.onLocationPage,
              loc: AppLocalizations.of(context)!,
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconColor;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _ScrollablePageBody(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, size: 60, color: iconColor),
        ),
        const SizedBox(height: 40),
        Text(
          title,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          subtitle,
          style: textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Shared layout for onboarding pages: keeps the content vertically centered
/// when it fits, and becomes scrollable when the screen is too small for it.
class _ScrollablePageBody extends StatelessWidget {
  final List<Widget> children;

  const _ScrollablePageBody({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              // Fill the viewport (minus the vertical padding) so the content
              // stays centered, but never go negative on tiny screens.
              minHeight: (constraints.maxHeight - 32).clamp(0.0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: children,
            ),
          ),
        );
      },
    );
  }
}

class _BottomControls extends StatelessWidget {
  final int currentPage;
  final int pageCount;
  final VoidCallback onNext;
  final bool isLast;
  final bool showNextButton;
  final AppLocalizations loc;

  const _BottomControls({
    required this.currentPage,
    required this.pageCount,
    required this.onNext,
    required this.isLast,
    required this.showNextButton,
    required this.loc,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              pageCount,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == currentPage ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == currentPage
                      ? colorScheme.primary
                      : colorScheme.outline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          if (showNextButton) ...[
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                isLast ? loc.onboardingGetStarted : loc.nextButton,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The location-activation step of onboarding. Mirrors [_OnboardingPage]'s
/// icon/title/subtitle layout but adds a primary "Activate location" action
/// and a secondary outlined "Skip" action directly below it.
class _LocationOnboardingPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final String activateLabel;
  final String skipLabel;
  final Color color;
  final Color iconColor;
  final Future<void> Function() onActivate;
  final VoidCallback onSkip;

  const _LocationOnboardingPage({
    required this.title,
    required this.subtitle,
    required this.activateLabel,
    required this.skipLabel,
    required this.color,
    required this.iconColor,
    required this.onActivate,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _ScrollablePageBody(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(Icons.location_on, size: 60, color: iconColor),
        ),
        const SizedBox(height: 40),
        Text(
          title,
          style:
              textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          subtitle,
          style: textTheme.bodyLarge?.copyWith(
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          child: AdaptiveButton.build(
            context: context,
            type: AdaptiveButtonType.primary,
            minimumSize: const Size(double.infinity, 52),
            size: AdaptiveButton.large,
            onPressed: () => onActivate(),
            label: Text(activateLabel),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: AdaptiveButton.build(
            context: context,
            type: AdaptiveButtonType.outlined,
            minimumSize: const Size(double.infinity, 52),
            size: AdaptiveButton.large,
            onPressed: onSkip,
            label: Text(skipLabel),
          ),
        ),
      ],
    );
  }
}
