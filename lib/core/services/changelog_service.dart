import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import 'package:trainlog_app/core/data/models/changelog.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/utils/debug_log.dart';

/// The parsed content of a changelog asset file.
class ChangelogDocument {
  /// Entries sorted by version, newest first.
  final List<ChangelogEntry> entries;

  /// True when the English file was loaded because no file exists for the
  /// requested (non-English) language.
  final bool isFallback;

  const ChangelogDocument({
    required this.entries,
    required this.isFallback,
  });

  ChangelogEntry? get latest => entries.isEmpty ? null : entries.first;
}

/// Loads release notes from assets/changelog/changelog_<language>.yaml,
/// falling back to changelog_en.yaml for languages without a translation.
class ChangelogService {
  static const _assetDir = 'assets/changelog';

  static Future<ChangelogDocument> load(
    String languageCode, {
    AssetBundle? bundle,
  }) async {
    final effectiveBundle = bundle ?? rootBundle;

    String data;
    var isFallback = false;
    try {
      data = await effectiveBundle
          .loadString('$_assetDir/changelog_$languageCode.yaml');
    } catch (_) {
      try {
        data = await effectiveBundle.loadString('$_assetDir/changelog_en.yaml');
        isFallback = languageCode != 'en';
      } catch (e) {
        debugLog('ChangelogService: no changelog asset available: $e', level: LogLevel.warning);
        return const ChangelogDocument(entries: [], isFallback: false);
      }
    }

    return ChangelogDocument(entries: parse(data), isFallback: isFallback);
  }

  /// Decides, once per launch, which entries of [doc] the changelog modal
  /// must show, and records the newest version in [settings] so they never
  /// show again. Empty when there is nothing to show.
  ///
  /// - Fresh install (onboarding not completed yet): never show historical
  ///   changes, just remember the current version.
  /// - Existing user without a stored version (updated from an app version
  ///   that predates this feature): show only the latest entry.
  /// - Regular update: show every entry newer than the stored version.
  /// - Newer entries without any change item are recorded silently.
  ///
  /// Only the changes relevant to [os] are kept: items tagged "ios" on
  /// Apple devices, "android" on the others, and "all" (the default)
  /// everywhere.
  static Future<List<ChangelogEntry>> takeUnseenEntries({
    required ChangelogDocument doc,
    required SettingsProvider settings,
    required ChangelogOs os,
  }) async {
    final latest = doc.latest;
    if (latest == null) return const [];

    if (!settings.onboardingCompleted) {
      await settings.setLastSeenChangelog(
        version: latest.version,
        date: latest.date,
      );
      return const [];
    }

    final storedVersion = settings.lastSeenChangelogVersion;
    final List<ChangelogEntry> newEntries;
    if (storedVersion.isEmpty) {
      newEntries = [latest];
    } else {
      newEntries =
          doc.entries.where((e) => e.isNewerThan(storedVersion)).toList();
      if (newEntries.isEmpty) return const []; // Already up to date.
    }

    await settings.setLastSeenChangelog(
      version: latest.version,
      date: latest.date,
    );

    return newEntries
        .map((e) => e.forOs(os))
        .where((e) => e.hasChanges)
        .toList();
  }

  /// Parses the YAML source. The root is a map with a single
  /// changelog_<language> key holding the list of version entries; the key
  /// name is not checked so a copied file with a stale key still loads.
  @visibleForTesting
  static List<ChangelogEntry> parse(String yamlSource) {
    try {
      final root = loadYaml(yamlSource);
      if (root is! YamlMap || root.isEmpty) return const [];

      final listNode =
          root.values.firstWhere((v) => v is YamlList, orElse: () => null);
      if (listNode is! YamlList) return const [];

      final entries = listNode
          .whereType<YamlMap>()
          .map(ChangelogEntry.fromYaml)
          .where((e) => e.version.isNotEmpty)
          .toList()
        ..sort((a, b) => ChangelogEntry.compareVersions(b.version, a.version));
      return entries;
    } catch (e) {
      debugLog('ChangelogService: failed to parse changelog: $e', level: LogLevel.warning);
      return const [];
    }
  }
}
