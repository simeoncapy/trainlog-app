import 'package:flutter/foundation.dart';

import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';

/// What applying the chosen instance did.
enum InstanceApplyResult {
  applied,

  /// "Custom" is chosen but its address is empty.
  customUrlMissing,

  /// The server could not be switched to.
  failed,
}

/// State of the "Change instance" sheet: the preset instances, which one is
/// chosen (or a custom address), and applying it.
class InstanceController extends ChangeNotifier {
  InstanceController({required this.auth, required this.settings}) {
    final match = instances.entries.where((e) => e.value == auth.instanceUrl);
    _selected = match.isEmpty ? InstanceType.user : match.first.key;
  }

  final TrainlogProvider auth;
  final SettingsProvider settings;

  late InstanceType _selected;
  bool _loading = false;
  bool _disposed = false;

  /// Every instance, the custom one ([InstanceType.user]) included.
  Map<InstanceType, String> get instances =>
      auth.getListOfInstances(settings: settings);

  /// The preset instances, without the custom one.
  Iterable<MapEntry<InstanceType, String>> get presets =>
      instances.entries.where((e) => e.key != InstanceType.user);

  /// The custom address last saved.
  String get savedCustomUrl => settings.userInstanceUrl;

  InstanceType get selected => _selected;
  bool get loading => _loading;

  void select(InstanceType type) {
    if (type == _selected) return;
    _selected = type;
    notifyListeners();
  }

  /// Switches to the chosen instance; [customUrl] is the typed address,
  /// used when the custom instance is chosen.
  Future<InstanceApplyResult> apply(String customUrl) async {
    final userUrl = customUrl.trim();
    final isCustom = _selected == InstanceType.user;
    if (isCustom && userUrl.isEmpty) {
      return InstanceApplyResult.customUrlMissing;
    }

    final newUrl = isCustom ? userUrl : instances[_selected]!;
    _loading = true;
    notifyListeners();
    final success = await auth.setInstanceUrl(newUrl);
    settings.setLastUsedInstanceUrl(newUrl);
    _loading = false;
    if (!_disposed) notifyListeners();

    if (!success) return InstanceApplyResult.failed;
    if (isCustom) settings.setUserInstanceUrl(userUrl);
    return InstanceApplyResult.applied;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
