import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/cupertino/add_trip_step_page.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/check_route_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/details_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/operator_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/route_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/ticket_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/vehicle_type_step_cupertino.dart';
import 'package:trainlog_app/features/trips_add/open_add_trip_wizard.dart';
import 'package:trainlog_app/features/trips_add/cupertino/steps/when_step_cupertino.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_dialog.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/app_action_tile.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_colors.dart';

const double _barPadding = 6;

/// Height of [AppActionTile].
const double _actionTileHeight = 64;

/// The "Add Trip" wizard, iOS (Liquid Glass): a glass back button, the
/// amber progress segments and a glass ✕ at the top; one page per
/// [AddTripStep] with its large title; a floating glass bar with Continue
/// (solid amber) and, on optional steps, Skip. On the last step the bar
/// holds "Save and continue the journey" (glass) above Save (solid amber).
class AddTripWizardCupertinoView extends StatefulWidget {
  const AddTripWizardCupertinoView({super.key});

  @override
  State<AddTripWizardCupertinoView> createState() =>
      _AddTripWizardCupertinoViewState();
}

class _AddTripWizardCupertinoViewState
    extends State<AddTripWizardCupertinoView> {
  late final AddTripWizardController _controller;
  late final PageController _pages;

  @override
  void initState() {
    super.initState();
    _controller = context.read<AddTripWizardController>();
    _pages = PageController(initialPage: _controller.currentStep);
    _controller.addListener(_followStep);
  }

  @override
  void dispose() {
    _controller.removeListener(_followStep);
    _pages.dispose();
    super.dispose();
  }

  void _followStep() {
    if (!_pages.hasClients) return;
    if (_pages.page?.round() == _controller.currentStep) return;
    _pages.animateToPage(
      _controller.currentStep,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
    );
  }

  Widget _stepPage(AddTripStep step) => switch (step) {
    AddTripStep.vehicleType => const VehicleTypeStepCupertino(),
    AddTripStep.route => const RouteStepCupertino(),
    AddTripStep.operator => const OperatorStepCupertino(),
    AddTripStep.when => const WhenStepCupertino(),
    AddTripStep.details => const DetailsStepCupertino(),
    AddTripStep.ticket => const TicketStepCupertino(),
    AddTripStep.checkRoute => CheckRouteStepCupertino(
      routingController: _controller.routingController,
      onLoading: (value) {
        if (mounted) _controller.isRouterLoading = value;
      },
      onRoutingError: (value) {
        if (mounted) _controller.hasRoutingError = value;
      },
    ),
  };

  void _closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  void _next() {
    _closeKeyboard();
    switch (_controller.next()) {
      case AddTripNextResult.invalid:
        AdaptiveInformationMessage.showInfo(
          AppLocalizations.of(context)!.fillRequiredFields,
        );
      case AddTripNextResult.moved:
        break;
      case AddTripNextResult.isLastStep:
        _save();
    }
  }

  void _back() {
    if (_controller.isSubmitting) return;
    _closeKeyboard();
    if (!_controller.back()) _close();
  }

  Future<void> _close() async {
    if (_controller.isSubmitting) return;
    _closeKeyboard();
    if (!_controller.needsExitConfirmation) {
      Navigator.pop(context);
      return;
    }
    final loc = AppLocalizations.of(context)!;
    final result = await AdaptiveDialog.show(
      context: context,
      title: loc.addTripExitConfirmationDialogueTitle,
      message: loc.addTripExitConfirmationDialogueContent,
      skipWhenRootCanPop: false,
      actions: [
        AdaptiveDialogAction.cancel(context),
        AdaptiveDialogAction(
          label: MaterialLocalizations.of(context).okButtonLabel,
          result: AdaptiveDialogResult.primary,
          isDestructive: true,
        ),
      ],
    );
    if (mounted && result == AdaptiveDialogResult.primary) {
      Navigator.pop(context);
    }
  }

  Future<void> _save({bool continueTrip = false}) async {
    final loc = AppLocalizations.of(context)!;
    final result = await _controller.submit();
    if (!mounted) return;
    switch (result) {
      case AddTripBusy():
        return;
      case AddTripFailed(:final errorCode):
        AdaptiveInformationMessage.showInfo(
          loc.addTripFinishErrorMsg(errorCode),
        );
      case AddTripSavedWithoutFeedback():
        AdaptiveInformationMessage.showInfo(loc.addTripFinishFeedbackWarning);
        Navigator.of(context).pop(true);
      case AddTripSaved():
        AdaptiveInformationMessage.showInfo(loc.addTripFinishMsg);
        if (continueTrip) {
          continueAddTripWizard(context, _controller.continuationModel());
        } else {
          Navigator.of(context).pop(true);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AddTripWizardController>();
    final media = MediaQuery.of(context);
    final background = CupertinoDynamicColor.resolve(
      CupertinoTheme.of(context).scaffoldBackgroundColor,
      context,
    );
    // The bar rides above the keyboard when one is open.
    final barBottom =
        (media.viewInsets.bottom > 0
            ? media.viewInsets.bottom
            : media.padding.bottom) +
        8;
    final showsBar = c.isLastStep || c.showsContinue;
    final barHeight = !showsBar
        ? 0.0
        : c.isLastStep
        ? _actionTileHeight
        : GlassPrimaryButton.height + 2 * _barPadding;

    return CupertinoPageScaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: background,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: media.padding.top),
              _Header(
                currentStep: c.currentStep,
                totalSteps: c.totalSteps,
                showBack: !c.isFirstStep,
                onBack: _back,
                onClose: _close,
              ),
              Expanded(
                child: AddTripBarInset(
                  height: barBottom + barHeight,
                  child: PageView(
                    controller: _pages,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (final step in AddTripWizardController.steps)
                        _stepPage(step),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // The page fades out under the bar.
          if (showsBar)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: barBottom + barHeight + 16,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        background.withValues(alpha: 0),
                        background.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (showsBar)
            Positioned(
              left: 16,
              right: 16,
              bottom: barBottom,
              child: _BottomBar(
                isLastStep: c.isLastStep,
                showsSkip: c.showsSkip,
                saveEnabled: c.saveActionsEnabled && !c.isSubmitting,
                onNext: _next,
                onSkip: () {
                  _closeKeyboard();
                  c.skip();
                },
                onSave: () => _save(),
                onSaveAndContinue: () => _save(continueTrip: true),
              ),
            ),
          if (c.isSubmitting) _SubmittingOverlay(background: background),
        ],
      ),
    );
  }
}

/// Back (hidden on the first step), the progress segments, ✕.
class _Header extends StatelessWidget {
  const _Header({
    required this.currentStep,
    required this.totalSteps,
    required this.showBack,
    required this.onBack,
    required this.onClose,
  });

  final int currentStep;
  final int totalSteps;
  final bool showBack;
  final VoidCallback onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final off = CupertinoColors.systemFill.resolveFrom(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 44,
            child: showBack
                ? GlassIconButton(
                    icon: CupertinoIcons.chevron_back,
                    tooltip: material.backButtonTooltip,
                    onPressed: onBack,
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Semantics(
              label: loc.addTripStepProgress(currentStep + 1, totalSteps),
              excludeSemantics: true,
              child: Row(
                children: [
                  for (int i = 0; i < totalSteps; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= currentStep ? AppColors.amber : off,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          GlassIconButton(
            icon: CupertinoIcons.xmark,
            iconSize: 17,
            tooltip: material.closeButtonTooltip,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

/// The floating bar. On the last step, two action tiles as in the trip
/// details sheet: "Save and continue" tinted amber and "Save" filled amber.
/// Otherwise one glass button with an amber label (not solid amber, as on
/// the Geolog page): "Skip" on an optional step left as it was, "Continue"
/// once the user changed it, or on a step that cannot be skipped.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.isLastStep,
    required this.showsSkip,
    required this.saveEnabled,
    required this.onNext,
    required this.onSkip,
    required this.onSave,
    required this.onSaveAndContinue,
  });

  final bool isLastStep;
  final bool showsSkip;
  final bool saveEnabled;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onSave;
  final VoidCallback onSaveAndContinue;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (isLastStep) {
      final accent = CupertinoTheme.of(context).primaryColor;
      return Row(
        children: [
          Expanded(
            child: AppActionTile(
              key: const ValueKey('add-trip-save-continue'),
              icon: CupertinoIcons.arrow_turn_down_right,
              label: loc.continueTripButton,
              background: accent.withValues(alpha: 0.16),
              foreground: accent,
              onTap: saveEnabled ? onSaveAndContinue : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppActionTile(
              key: const ValueKey('add-trip-save'),
              icon: CupertinoIcons.checkmark,
              label: loc.validateButton,
              background: accent,
              foreground: AppColors.navy,
              onTap: saveEnabled ? onSave : null,
            ),
          ),
        ],
      );
    }
    return LiquidGlass(
      padding: const EdgeInsets.all(_barPadding),
      child: showsSkip
          ? GlassPrimaryButton(
              key: const ValueKey('add-trip-skip'),
              label: loc.addTripSkipShort,
              icon: CupertinoIcons.forward_end,
              filled: false,
              onPressed: onSkip,
            )
          : GlassPrimaryButton(
              key: const ValueKey('add-trip-continue'),
              label: loc.continueButton,
              icon: CupertinoIcons.arrow_right,
              filled: false,
              onPressed: onNext,
            ),
    );
  }
}

/// Covers the wizard while the trip is saved.
class _SubmittingOverlay extends StatelessWidget {
  const _SubmittingOverlay({required this.background});

  final Color background;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Positioned.fill(
      child: ColoredBox(
        color: background,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Lottie.asset(
                    'assets/animations/new_trip_cropped.json',
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  loc.addTripRecordingMsg,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: CupertinoColors.label.resolveFrom(context),
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
