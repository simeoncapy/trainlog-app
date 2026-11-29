import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/features/trips_add/add_trip_wizard_controller.dart';
import 'package:trainlog_app/features/trips_add/open_add_trip_wizard.dart';
import 'package:trainlog_app/features/trips_add/steps/add_trip_check_route_step.dart';
import 'package:trainlog_app/features/trips_add/steps/add_trip_details_step.dart';
import 'package:trainlog_app/features/trips_add/steps/add_trip_operator_step.dart';
import 'package:trainlog_app/features/trips_add/steps/add_trip_route_step.dart';
import 'package:trainlog_app/features/trips_add/steps/add_trip_ticket_step.dart';
import 'package:trainlog_app/features/trips_add/steps/add_trip_vehicle_type_step.dart';
import 'package:trainlog_app/features/trips_add/steps/add_trip_when_step.dart';
import 'package:trainlog_app/features/trips_add/widgets/wizard_step_indicator.dart';
import 'package:trainlog_app/ui/adaptive/widget/adaptive_app_bar_square_button.dart';
import 'package:trainlog_app/widgets/primary_action_button.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';

/// The "Add Trip" wizard, Material view (Android): a step indicator with
/// back and close buttons, one page per [AddTripStep], and a sticky footer
/// with the progression button(s). State and actions are in
/// [AddTripWizardController].
class AddTripWizardMaterialView extends StatefulWidget {
  const AddTripWizardMaterialView({super.key});

  @override
  State<AddTripWizardMaterialView> createState() =>
      _AddTripWizardMaterialViewState();
}

class _AddTripWizardMaterialViewState extends State<AddTripWizardMaterialView> {
  late final AddTripWizardController _controller;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _controller = context.read<AddTripWizardController>();
    _pageController = PageController(initialPage: _controller.currentStep);
    _controller.addListener(_followStep);
  }

  @override
  void dispose() {
    _controller.removeListener(_followStep);
    _pageController.dispose();
    super.dispose();
  }

  /// Slides the page view to the controller's step when it changes.
  void _followStep() {
    if (!_pageController.hasClients) return;
    if (_pageController.page?.round() == _controller.currentStep) return;
    _pageController.animateToPage(
      _controller.currentStep,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _stepPage(AddTripStep step) => switch (step) {
    AddTripStep.vehicleType => const AddTripVehicleTypeStep(),
    AddTripStep.route => const AddTripRouteStep(),
    AddTripStep.operator => const AddTripOperatorStep(),
    AddTripStep.when => const AddTripWhenStep(),
    AddTripStep.details => const AddTripDetailsStep(),
    AddTripStep.ticket => const AddTripTicketStep(),
    AddTripStep.checkRoute => AddTripCheckRouteStep(
      routingController: _controller.routingController,
      onLoading: (value) {
        if (!mounted) return;
        _controller.isRouterLoading = value;
      },
      onRoutingError: (value) {
        if (!mounted) return;
        _controller.hasRoutingError = value;
      },
    ),
  };

  void _showSnackBarMessage() {
    AdaptiveInformationMessage.showInfo(
      AppLocalizations.of(context)!.fillRequiredFields,
    );
  }

  /// Dismisses the on-screen keyboard if a text field had focus.
  void _closeKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _nextStep() {
    _closeKeyboard();
    switch (_controller.next()) {
      case AddTripNextResult.invalid:
        _showSnackBarMessage();
      case AddTripNextResult.moved:
        break;
      case AddTripNextResult.isLastStep:
        _validateTrip();
    }
  }

  void _previousStepOrExit() {
    _closeKeyboard();
    if (!_controller.back()) _cancelWizard();
  }

  void _cancelWizard() async {
    if (!_controller.needsExitConfirmation) {
      Navigator.pop(context);
      return;
    }
    final bool? confirmed = await _showExitConfirmationDialog(context);
    if (mounted && confirmed == true) Navigator.pop(context);
  }

  Future<void> _validateTrip({bool continueTrip = false}) async {
    final loc = AppLocalizations.of(context)!;
    final result = await _controller.submit();
    if (!mounted) return;
    switch (result) {
      case AddTripBusy():
        return;
      case AddTripFailed(:final errorCode):
        AdaptiveInformationMessage.showInfo(loc.addTripFinishErrorMsg(errorCode));
        return;
      case AddTripSavedWithoutFeedback():
        AdaptiveInformationMessage.showInfo(loc.addTripFinishFeedbackWarning);
        Navigator.of(context).pop(true);
        return;
      case AddTripSaved():
        AdaptiveInformationMessage.showInfo(loc.addTripFinishMsg);
        if (continueTrip) {
          continueAddTripWizard(context, _controller.continuationModel());
        } else {
          Navigator.of(context).pop(true);
        }
    }
  }

  /// TEST — new design of the last-step footer buttons: a single row of
  /// taller buttons with the icon stacked above the label (same style as the
  /// trip details sheet actions). Set to false to revert to the previous
  /// stacked full-width layout.
  static const bool _useTallFooterButtons = true;

  Widget _stickyFooter() {
    final loc = AppLocalizations.of(context)!;

    if (_controller.isLastStep) {
      final bool actionsDisabled = !_controller.saveActionsEnabled;

      if (!_useTallFooterButtons) {
        return Column(
          children: [
            PrimaryActionButton(
              icon: Icons.check,
              label: loc.validateButton,
              onPressed: actionsDisabled ? null : _validateTrip,
            ),
            const SizedBox(height: 8),
            PrimaryActionButton(
              icon: Icons.subdirectory_arrow_right,
              label: loc.continueTripButton,
              variant: PrimaryActionButtonVariant.outlined,
              onPressed: actionsDisabled
                  ? null
                  : () => _validateTrip(continueTrip: true),
            ),
          ],
        );
      }

      // The continue button keeps the secondary (outlined) design and gets
      // the wider slot for its longer label; the main Validate button sits
      // on the right.
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: _TallFooterButton(
                icon: Icons.subdirectory_arrow_right,
                label: loc.continueTripButton,
                primary: false,
                onPressed: actionsDisabled
                    ? null
                    : () => _validateTrip(continueTrip: true),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: _TallFooterButton(
                icon: Icons.check,
                label: loc.validateButton,
                primary: true,
                onPressed: actionsDisabled ? null : _validateTrip,
              ),
            ),
          ],
        ),
      );
    }

    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Optional-step hint: skipping is redundant with Continue (which
        // already progresses without input) but makes it explicit.
        if (_controller.canSkip) ...[
          TextButton(
            onPressed: () {
              _closeKeyboard();
              _controller.skip();
            },
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.onSurfaceVariant,
              minimumSize: Size.zero,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              loc.addTripSkipButton,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        PrimaryActionButton(
          label: loc.continueButton,
          onPressed: _nextStep,
        ),
      ],
    );
  }

  Future<bool?> _showExitConfirmationDialog(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(loc.addTripExitConfirmationDialogueTitle),
          content: Text(loc.addTripExitConfirmationDialogueContent),
          actions: <Widget>[
            // The "Cancel" button
            TextButton(
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            // The "CONFIRM" button
            TextButton(
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    context.watch<AddTripWizardController>();

    // The Scaffold must stay above the SafeArea so its background extends
    // behind the status bar; the other way round the status bar strip shows
    // the black window background, hiding the dark icons in light mode.
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: WizardStepIndicator(
                    currentStep: _controller.currentStep,
                    totalSteps: _controller.totalSteps,
                    leading: AdaptiveAppBarSquareButton(
                      icon: Icons.chevron_left,
                      iconSize: 24,
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () {
                        if (_controller.isSubmitting) return;
                        _previousStepOrExit();
                      },
                    ),
                    trailing: AdaptiveAppBarSquareButton(
                      icon: Icons.close,
                      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                      onPressed: () {
                        if (_controller.isSubmitting) return;
                        _cancelWizard();
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (final step in AddTripWizardController.steps)
                        _stepPage(step),
                    ],
                  ),
                ),

                // Sticky footer with the page progression button(s)
                if (_controller.isLastStep || _controller.showsContinue)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: _stickyFooter(),
                  ),
              ],
            ),

            // Overlay shown on top while submitting
            if (_controller.isSubmitting) ...[
              ModalBarrier(
                dismissible: false,
                color: theme.colorScheme.surfaceContainer,
              ),
              Center(
                child: Container( // Useless container now but could be useful later
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(child: Lottie.asset('assets/animations/new_trip_cropped.json')),
                      SizedBox(height: 20),
                      Text(
                        loc.addTripRecordingMsg,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// TEST — taller footer action button of the last wizard step: icon stacked
/// above the label, same style as the trip details sheet action buttons.
/// Filled with the primary colour for the main action, outlined for the
/// secondary one. Only used when [_AddTripWizardMaterialViewState._useTallFooterButtons]
/// is on; delete together with the flag once the test is settled.
class _TallFooterButton extends StatelessWidget {
  const _TallFooterButton({
    required this.icon,
    required this.label,
    required this.primary,
    required this.onPressed,
  });

  final IconData icon;
  final String label;

  /// Filled main action when true, outlined secondary action when false.
  final bool primary;

  /// Null renders the disabled state.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final disabled = onPressed == null;

    final Color background;
    final Color foreground;
    Color? border;
    if (primary) {
      background =
          disabled ? cs.onSurface.withValues(alpha: 0.12) : cs.primary;
      foreground =
          disabled ? cs.onSurface.withValues(alpha: 0.38) : cs.onPrimary;
    } else {
      background = Colors.transparent;
      foreground =
          disabled ? cs.onSurface.withValues(alpha: 0.38) : cs.onSurface;
      border = disabled ? cs.onSurface.withValues(alpha: 0.12) : cs.outline;
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: border != null ? Border.all(color: border) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: foreground),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
