import 'package:flutter/material.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_sheet_handle.dart';
import 'package:provider/provider.dart';
import 'package:trainlog_app/ui/tokens/app_theme.dart';
import 'package:trainlog_app/l10n/app_localizations.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_button.dart';
import 'package:trainlog_app/ui/adaptive/adaptive_information_message.dart';
import 'package:trainlog_app/features/user/instance_controller.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';

/// The instance row of the login page on Android: an outlined card with
/// the current address, opening the sheet on a tap.
class InstanceSelectorMaterial extends StatelessWidget {
  const InstanceSelectorMaterial({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<TrainlogProvider>();
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final loc = AppLocalizations.of(context)!;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.language_outlined, color: cs.secondary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.instanceSelectorLabel.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      auth.instanceUrl,
                      style: theme.textTheme.bodyMedium?.merge(AppTheme.monoFont),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// The "Change instance" sheet on Android: the instances as radio tiles,
/// the custom one with its address field, then the Change button.
class InstanceSheetMaterial extends StatefulWidget {
  const InstanceSheetMaterial({super.key});

  @override
  State<InstanceSheetMaterial> createState() => _InstanceSheetMaterialState();
}

class _InstanceSheetMaterialState extends State<InstanceSheetMaterial> {
  late final InstanceController _instance = context.read<InstanceController>();
  late final TextEditingController _controller =
      TextEditingController(text: _instance.savedCustomUrl);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final loc = AppLocalizations.of(context)!;
    final result = await _instance.apply(_controller.text);
    if (!mounted) return;
    switch (result) {
      case InstanceApplyResult.customUrlMissing:
        AdaptiveInformationMessage.showInfo(loc.dialogueChangeInstanceCustomLabel);
      case InstanceApplyResult.failed:
        AdaptiveInformationMessage.showInfo(loc.instanceChangeFailed);
      case InstanceApplyResult.applied:
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final instance = context.watch<InstanceController>();
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final instances = instance.instances;
    final selectedType = instance.selected;
    final loading = instance.loading;

    // Pad for keyboard so content shifts up
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle (the iOS glass sheet draws its own).
              const AdaptiveSheetHandle(margin: EdgeInsets.only(bottom: 20)),

              Text(
                loc.dialogueChangeInstanceTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 20),

              // Preset instance tiles
              for (final e in instances.entries)
                if (e.key != InstanceType.user)
                  RadioListTile<InstanceType>(
                    value: e.key,
                    groupValue: selectedType,
                    onChanged: (v) => instance.select(v!),
                    title: Text(
                      e.value,
                      style: theme.textTheme.bodyMedium?.merge(AppTheme.monoFont),
                    ),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),

              // Custom URL tile
              RadioListTile<InstanceType>(
                value: InstanceType.user,
                groupValue: selectedType,
                onChanged: (v) => instance.select(v!),
                title: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: loc.dialogueChangeInstanceCustomLabel,
                    isDense: true,
                  ),
                  style: AppTheme.monoFont.copyWith(
                    fontSize: theme.textTheme.bodyMedium?.fontSize,
                  ),
                  onTap: () => instance.select(InstanceType.user),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _apply(),
                ),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),

              const SizedBox(height: 24),

              AdaptiveButton.build(
                context: context,
                onPressed: loading ? null : _apply,
                label: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(loc.dialogueChangeInstanceButton),
                type: AdaptiveButtonType.primary,
                minimumSize: const Size(double.infinity, 52),
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
