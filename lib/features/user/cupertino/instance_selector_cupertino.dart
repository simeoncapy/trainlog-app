import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show MaterialLocalizations, Theme;
import 'package:provider/provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/features/user/instance_controller.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/ui/cupertino/app_grouped_list.dart';
import 'package:trainlog_app/ui/cupertino/glass_filter_parts.dart';
import 'package:trainlog_app/ui/cupertino/liquid_glass.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';

/// The instance row of the login page on iOS: a one-row inset group, the
/// current address in grey before the chevron.
class InstanceSelectorCupertino extends StatelessWidget {
  const InstanceSelectorCupertino({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final url = context.watch<TrainlogProvider>().instanceUrl;
    return AppGroupedSection(
      dividerIndent: 48,
      children: [
        AppListTile.form(
          title: loc.instanceSelectorLabel,
          leading: Icon(
            CupertinoIcons.globe,
            size: 20,
            color: CupertinoTheme.of(context).primaryColor,
          ),
          trailing: AppDisclosure(value: Uri.tryParse(url)?.host ?? url),
          onTap: onTap,
        ),
      ],
    );
  }
}

/// The "Change instance" sheet on iOS: ✕ and the title level with the grab
/// handle, the instances in an inset group with a checkmark on the chosen
/// one (the custom one with its address field), then Change as a glass
/// capsule with an amber icon and label.
class InstanceSheetCupertino extends StatefulWidget {
  const InstanceSheetCupertino({super.key});

  @override
  State<InstanceSheetCupertino> createState() => _InstanceSheetCupertinoState();
}

class _InstanceSheetCupertinoState extends State<InstanceSheetCupertino> {
  late final InstanceController _instance = context.read<InstanceController>();
  late final TextEditingController _url = TextEditingController(
    text: _instance.savedCustomUrl,
  );

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final loc = AppLocalizations.of(context)!;
    final result = await _instance.apply(_url.text);
    if (!mounted) return;
    switch (result) {
      case InstanceApplyResult.customUrlMissing:
        AdaptiveInformationMessage.showInfo(
          loc.dialogueChangeInstanceCustomLabel,
        );
      case InstanceApplyResult.failed:
        AdaptiveInformationMessage.showInfo(loc.instanceChangeFailed);
      case InstanceApplyResult.applied:
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final instance = context.watch<InstanceController>();
    final amber = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final mono = Theme.of(context).textTheme.bodyLarge
        ?.merge(AppTheme.monoFont)
        .copyWith(color: label, letterSpacing: 0);
    Widget check(bool on) => SizedBox(
      width: 22,
      child: on ? Icon(CupertinoIcons.checkmark, size: 18, color: amber) : null,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 16),
              child: Row(
                children: [
                  GlassIconButton(
                    icon: CupertinoIcons.xmark,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      loc.dialogueChangeInstanceTitle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: label,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  // Balances the ✕ so the title stays centred.
                  const SizedBox(width: 44),
                ],
              ),
            ),
            AppGroupedSection(
              children: [
                for (final e in instance.presets)
                  _InstanceRow(
                    onTap: () => instance.select(e.key),
                    trailing: check(instance.selected == e.key),
                    child: Text(e.value, style: mono),
                  ),
                _InstanceRow(
                  onTap: () => instance.select(InstanceType.user),
                  trailing: check(instance.selected == InstanceType.user),
                  child: CupertinoTextField.borderless(
                    controller: _url,
                    placeholder: loc.dialogueChangeInstanceCustomLabel,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    style: mono,
                    onTap: () => instance.select(InstanceType.user),
                    onSubmitted: (_) => _apply(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LiquidGlass(
              padding: const EdgeInsets.all(4),
              child: instance.loading
                  ? const SizedBox(
                      height: GlassPrimaryButton.height,
                      child: Center(child: CupertinoActivityIndicator()),
                    )
                  : GlassPrimaryButton(
                      key: const ValueKey('instance-apply'),
                      label: loc.dialogueChangeInstanceButton,
                      icon: CupertinoIcons.checkmark,
                      filled: false,
                      onPressed: _apply,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of the instance list: its content, then the checkmark slot.
class _InstanceRow extends StatelessWidget {
  const _InstanceRow({
    required this.child,
    required this.trailing,
    required this.onTap,
  });

  final Widget child;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(child: child),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
