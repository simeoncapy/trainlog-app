import 'dart:async';
import 'dart:ui' show Locale;

import 'package:country_picker/country_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/data/trips_repository.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/services/api/session_expiry.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/core/services/api/trips_api.dart';
import 'package:trainlog_app/utils/date_utils.dart';
import 'package:trainlog_app/utils/debug_log.dart';

/// Outcome of [TripsProvider.loadNecessaryTripsData].
enum TripsSyncResult {
  success,

  /// The server could not be reached (no network, timeout).
  offline,

  /// The server sent the user to its login page.
  sessionExpired,

  /// Any other error (server error, unexpected answer...).
  failed,
}

class TripsProvider extends ChangeNotifier {
  TripsRepository? _repository;
  TripsApi? _service;
  SettingsProvider? _settings;
  String? _username;
  bool _hasLoadedForUser = false;
  // For localized country names
  Locale? _locale;

  bool _loading = true;
  bool get isLoading => _loading;

  /// True while an incremental background sync with the server is running,
  /// after the local DB has already been presented to the UI.
  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;
  TripsRepository? get repository => _repository;

  List<VehicleType> _vehicleTypes = const [VehicleType.unknown];
  List<VehicleType> get vehicleTypes => _vehicleTypes;
  List<VehicleType> get vehicleTypesWithoutPoi => _vehicleTypes.where((v) => v != VehicleType.poi).toList();

  List<int> _years = const [];
  List<int> get years => _years;
  List<int> get yearsWithUnknown {
    final y = _years;
    y.add(unknownPast.year);
    y.add(unknownFuture.year);
    return y;
  }

  List<String> _operators = const [];
  List<String> get operators => _operators;

  List<String> _countryCodes = const [];
  List<String> get countryCodes => _countryCodes;
  Future<List<String>> getCountryCodesSafe() async {
    final repo = _repository;
    if(_countryCodes.isNotEmpty) return _countryCodes;
    if(repo == null || await repo.count() == 0) return _countryCodes;

    await refreshCountryCodes();
    return _countryCodes;
  }

  Map<String, String> _mapCountryCodes = const {};
  Map<String, String> get mapCountryCodes => _mapCountryCodes;
  Future<Map<String, String>> getMapCountryCodesSafe({Locale? locale}) async {
    final repo = _repository;
    if(_mapCountryCodes.isNotEmpty) return _mapCountryCodes;
    if(repo == null || await repo.count() == 0) return _mapCountryCodes;

    await refreshMapCountryCodes(locale: locale);
    return _mapCountryCodes;
  }

  List<Trips>? _modificatedTrips;
  List<Trips>? get modificatedTrips {
    final data = _modificatedTrips;
    _modificatedTrips = null;
    return data;
  }

  /// Trip IDs removed server-side and detected via the incremental sync's
  /// id list. Consume-once, like [modificatedTrips], so the polyline layer can
  /// drop their polylines.
  List<int>? _deletedTripIds;
  List<int>? get deletedTripIds {
    final data = _deletedTripIds;
    _deletedTripIds = null;
    return data;
  }

  int _revision = 0;
  int get revision => _revision;
  int _polylineRevision = 0;
  int get polylineRevision => _polylineRevision;

  void updateDeps({
    required TripsApi service,
    required SettingsProvider settings,
    required String? username,
  }) {
    _service = service;
    _settings = settings;

    final userChanged = username != null && username != _username;
    debugPrint("Old username: $_username, New username: $username");
    _username = username;

    if (userChanged) {
      debugPrint("TripsProvider: user changed → auto loading trips");
      _hasLoadedForUser = false;
      // Automatic sync: an expired session must not pop up the login sheet.
      unawaited(runInBackground(_autoLoadForUser));
    }
  }

  /// Update locale from UI when needed (safe).
  void updateLocale(Locale locale) {
    _locale = locale;
  }

  Future<void> _autoLoadForUser() async {
    if (_service == null || _username == null || _settings == null) return;
    if (_hasLoadedForUser) return;

    _hasLoadedForUser = true;

    final lastFetch = _settings!.lastFetchingTrips;
    final isFirstLoad = lastFetch == null || lastFetch == forceRefreshDate.toUtc();

    if (isFirstLoad) {
      // No prior data: fetch everything from the server (full hard refresh).
      debugLog("TripsProvider: first load for $_username → hard refresh");
      await loadNecessaryTripsData(locale: _locale, hardRefresh: true);
    } else {
      // Returning user: show local DB data immediately, then sync in background.
      debugLog("TripsProvider: returning user $_username → local DB + background sync");
      await _loadFromLocalDb();
      unawaited(_backgroundSync());
    }
  }

  /// Loads the repository directly from the local SQLite DB and refreshes all
  /// derived lists.  Fast — no network access.
  Future<void> _loadFromLocalDb() async {
    _loading = true;
    notifyListeners();
    try {
      _repository = await TripsRepository.loadFromDatabase();
      // Expose the repository as soon as it is open so the polyline load can
      // start in parallel with the derived-list aggregation below, instead of
      // waiting for it as a separate step.
      notifyListeners();
      await _refreshDerivedLists();
      _revision++;
      _polylineRevision++;
      final count = await _repository!.count();
      debugLog("Loaded $count trips from local DB");
    } catch (e, stack) {
      debugLog("_loadFromLocalDb failed: $e", level: LogLevel.error);
      debugPrintStack(stackTrace: stack);
      _vehicleTypes = const [VehicleType.unknown];
      _years = const [];
      _operators = const [];
      _countryCodes = const [];
      _mapCountryCodes = const {};
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Incremental sync started by the app rather than the user (e.g. after
  /// logging back in): never opens the login sheet.
  Future<void> syncInBackground() {
    if (_service == null || _settings == null || _username == null) return Future.value();
    return runInBackground(_backgroundSync);
  }

  /// Runs an incremental network sync without touching the loading state
  /// (the UI is already showing local data).  Sets [isSyncing] = true for
  /// the duration so the progress bar overlay can react.
  Future<void> _backgroundSync() async {
    _isSyncing = true;
    notifyListeners();
    try {
      await loadNecessaryTripsData(locale: _locale, hardRefresh: false, silentSync: true);
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // ------------------------
  // Public API
  // ------------------------

  /// Loads (or refreshes) trips data.
  ///
  /// [hardRefresh] — if true, re-downloads everything from the server;
  ///   otherwise only fetches trips modified since [SettingsProvider.lastFetchingTrips].
  ///
  /// [silentSync] — if true, the [isLoading] flag is NOT toggled.  Use this
  ///   when calling from a background context where the UI is already showing
  ///   data from the local DB (e.g. [_backgroundSync]).
  ///
  /// A failed sync never touches the local data, and the result says why it
  /// failed so the UI can tell the user.
  Future<TripsSyncResult> loadNecessaryTripsData({Locale? locale, bool hardRefresh = false, bool silentSync = false}) async {
    if (!silentSync) {
      _loading = true;
      notifyListeners();
    }
    if (locale != null) _locale = locale;
    debugLog('TripsProvider: sync start (hardRefresh=$hardRefresh, silent=$silentSync)');

    // A user-scoped fetch needs a username (e.g. `/u/<user>/export`). If the
    // session came back authenticated but without a recoverable username, do
    // not hammer the server with an empty-user request — fall back on whatever
    // the local database already holds so the UI is never left empty.
    final username = _username;
    if (username == null || username.isEmpty) {
      debugPrint('🛑 loadNecessaryTripsData: no username — skipping server sync');
      _loading = false;
      notifyListeners();
      if (_repository == null) await _loadLocalDbAfterFailedSync();
      return TripsSyncResult.failed;
    }

    DateTime? lastRefresh = hardRefresh ? null : _settings!.lastFetchingTrips;
    if(lastRefresh == forceRefreshDate.toUtc()) lastRefresh = null; // treat forceRefreshDate as hard refresh

    // If doing incremental refresh, check if new DB columns were added - force hard refresh to fill them
    DateTime? originalLastRefresh = lastRefresh;
    if (lastRefresh != null && await TripsRepository.needsSchemaUpdate()) {
      debugLog("Schema update detected, forcing hard refresh to fill new columns");
      // Persisted before the download so an interrupted refresh is picked up
      // again on the next launch instead of leaving the new column empty.
      _settings!.setLastFetchingTrips(forceRefreshDate.toUtc());
      lastRefresh = null;
    }

    try {
      // Cursor persisted after the sync. The incremental path overrides this
      // with the server's own `lastLocal` timestamp when one is provided.
      DateTime cursorToPersist = DateTime.now().toUtc();

      if (lastRefresh == null) {
        debugLog("Hard refreshing all trips data");
        final content = await _service!.fetchAllTripsData(_username ?? "");
        _settings!.setShouldLoadTripsFromApi(false);
        _repository = await TripsRepository.loadFromCsv(
          content,
          replace: true,
          path: false,
        );
        // Every row has just been rewritten, so any column added this run now
        // holds whatever the export carries for it.
        TripsRepository.schemaUpdateHandled();
        // The repository is complete and exposes all paths: let the polyline
        // load run alongside the derived-list aggregation below.
        notifyListeners();
      } else {
        debugLog("Refreshing only necessary $_username's trips from ${lastRefresh.toIso8601String()}");
        final result = await _service!.fetchLastUpdatedTripsData(_username??"", lastRefresh);

        final hadRepo = _repository != null;
        _repository ??= await TripsRepository.loadFromDatabase();
        if (!hadRepo) notifyListeners();

        // Merge the getTripsPaths payload onto existing rows, writing only the
        // fields it actually carried so omitted fields keep their values.
        if (result.updates.isNotEmpty) {
          await _repository!.mergeTripUpdates(result.updates);
          _modificatedTrips = [...?_modificatedTrips, ...result.trips];
        }

        // Deletion detection: drop local trips the server no longer lists.
        // Guarded on a non-empty id list so an absent/empty list — e.g. while
        // the backend endpoint is incomplete — can never wipe the local DB.
        List<int> deleted = const [];
        if (result.serverTripIds.isNotEmpty) {
          deleted = await _repository!.deleteTripsNotIn(result.serverTripIds.toSet());
          if (deleted.isNotEmpty) {
            _deletedTripIds = [...?_deletedTripIds, ...deleted];
            debugLog("Removed ${deleted.length} trip(s) deleted server-side");
          }
        }

        // Advance the cursor to the server's own timestamp when provided.
        if (result.lastLocal != null) cursorToPersist = result.lastLocal!;

        if (result.updates.isEmpty && deleted.isEmpty) {
          debugLog("Nothing to update.");
          _settings!.setLastFetchingTrips(cursorToPersist);
          return TripsSyncResult.success; // finally block handles notifyListeners
        }

        debugLog("Finished updating ${result.updates.length} trip(s), removed ${deleted.length}");
      }

      await _refreshDerivedLists();

      // Skip polyline refresh for schema-triggered hard refreshes, unless trips were
      // also modified since the last update (which may include path changes)
      final hadModifications = originalLastRefresh == null
          || await _repository!.hasTripsModifiedSince(originalLastRefresh);
      if (hadModifications) _polylineRevision++;
      _revision++;
      final count = await _repository!.count();
      debugLog("Finished loading trips. Total $count rows");
      _settings!.setLastFetchingTrips(cursorToPersist);
      return TripsSyncResult.success;
    } catch (e, stack) {
      debugLog("loadTrips failed: $e", level: LogLevel.error);
      debugPrintStack(stackTrace: stack);
      debugLog('TripsProvider: sync failed → ${_syncFailure(e).name}');
      // A failed full refresh (first load, schema update) leaves no
      // repository: show what the local database has rather than nothing.
      if (_repository == null) await _loadLocalDbAfterFailedSync();
      return _syncFailure(e);
    } finally {
      if (!silentSync) _loading = false;
      notifyListeners();
    }
  }

  /// Falls back on the local database when a sync failed before any data
  /// was loaded. The derived lists stay those of the local data.
  Future<void> _loadLocalDbAfterFailedSync() async {
    try {
      _repository = await TripsRepository.loadFromDatabase();
      await _refreshDerivedLists();
      _revision++;
      _polylineRevision++;
    } catch (e) {
      debugLog("_loadLocalDbAfterFailedSync failed: $e", level: LogLevel.error);
      _vehicleTypes = const [VehicleType.unknown];
      _years = const [];
      _operators = const [];
      _countryCodes = const [];
      _mapCountryCodes = const {};
    }
  }

  /// Reads a single trip from the local cache. Null when the repository has
  /// not been loaded yet or the trip is unknown locally.
  Future<Trips?> getTripById(int tripId) async {
    final repo = _repository;
    if (repo == null) return null;
    return repo.getTripById(tripId);
  }

  /// Inserts [trip], replacing any row that already carries the same uid — so
  /// this doubles as the "refresh one cached trip" entry point.
  static TripsSyncResult _syncFailure(Object error) {
    if (error is DioException && error.error is SessionExpiredException) {
      return TripsSyncResult.sessionExpired;
    }
    if (isServerUnreachable(error)) return TripsSyncResult.offline;
    return TripsSyncResult.failed;
  }

  Future<void> insertTrip(Trips trip, {bool setLoading = false}) async {
    if(_repository == null) return;
    debugLog('TripsProvider: inserting trip ${trip.uid}');
    await _repository!.insertTrip(trip);
    await _refreshDerivedLists();

    _modificatedTrips = [...?_modificatedTrips, trip];
    
    _polylineRevision++;
    _revision++;
    _loading = setLoading;
    notifyListeners();
  }

  Future<void> clearAll({bool setLoading = false}) async {
    if(_repository == null) return;
    await _repository!.clearAllTrips();

    _vehicleTypes = const [VehicleType.unknown];
    _years = const [];
    _operators = const [];
    _countryCodes = const [];
    _mapCountryCodes = const {};
    _revision++;
    _polylineRevision++;
    _loading = setLoading;
    notifyListeners();
  }

  Future<void> deleteTrip(int tripId) async {
    if(_repository == null) return;
    debugLog('TripsProvider: deleting trip $tripId');
    await _repository!.deleteTripById(tripId.toString());
    await _refreshDerivedLists();

    _revision++;
    _loading = false;
    notifyListeners();
  }

  /// Refresh everything (safe to call anytime).
  Future<void> refreshAll(Locale? locale) async {
    if (locale != null) _locale = locale;
    if (_repository == null) {
      // await loadTrips(locale: locale);
      await loadNecessaryTripsData(locale: locale, hardRefresh: true);
      return;
    }
    await _refreshDerivedLists();
    notifyListeners();
  }

  // Optional: keep granular refreshers but ensure repo is loaded
  Future<void> refreshVehicleTypes() async {
    // if (_repository == null) { await loadTrips(); return; }
    if (_repository == null) { await loadNecessaryTripsData(hardRefresh: true); return; }
    _vehicleTypes = await _repository!.fetchListOfTypes();
    notifyListeners();
  }

  Future<void> refreshYears() async {
    // if (_repository == null) { await loadTrips(); return; }
    if (_repository == null) { await loadNecessaryTripsData(hardRefresh: true); return; }
    final yrs = await _repository!.fetchListOfYears();
    yrs.sort((a, b) => b.compareTo(a)); // descending
    _years = yrs;
    notifyListeners();
  }

  Future<void> refreshOperators() async {
    // if (_repository == null) { await loadTrips(); return; }
    if (_repository == null) { await loadNecessaryTripsData(hardRefresh: true); return; }
    _operators = await _repository!.fetchListOfOperators();
    notifyListeners();
  }

  Future<void> refreshCountryCodes() async {
    // if (_repository == null) { await loadTrips(); return; }
    if (_repository == null) { await loadNecessaryTripsData(hardRefresh: true); return; }
    _countryCodes = await _repository!.fetchListOfCountryCode();
    notifyListeners();
  }

  Future<void> refreshMapCountryCodes({Locale? locale}) async {
    if (locale != null) _locale = locale;
    // if (_repository == null) { await loadTrips(locale: locale); return; }
    if (_repository == null) { await loadNecessaryTripsData(locale: locale, hardRefresh: true); return; }
    //_mapCountryCodes = await _repository!.fetchMapOfCountries(context);
    await _refreshCountryNames();
    notifyListeners();
  }

  // ------------------------
  // Internals
  // ------------------------

  Future<void> _refreshDerivedLists() async {
    final repo = _repository;
    if (repo == null) return;

    try {
      // All four lists are built in one pass on a background isolate (see
      // TripsRepository.fetchAllDerivedLists) so the per-row scan does not
      // block the UI thread at startup.
      final derived = await repo.fetchAllDerivedLists();
      _vehicleTypes = derived.types;
      final yrs = derived.years;
      yrs.sort((a, b) => b.compareTo(a)); // descending
      _years = yrs;
      _operators = derived.operators;
      _countryCodes = derived.countryCodes;
      debugLog(
        "Derived lists loaded (${derived.types.length} types, "
        "${derived.years.length} years, ${derived.operators.length} "
        "operators, ${derived.countryCodes.length} countries)",
      );
    } catch (e) { debugLog("_refreshDerivedLists failed: $e", level: LogLevel.error); }

    try {
      await _refreshCountryNames();
      debugLog("_refreshCountryNames OK");
    } catch (e) { debugLog("_refreshCountryNames failed: $e", level: LogLevel.error); }
  }

  Future<void> _refreshCountryNames() async {
    final repo = _repository;
    final locale = _locale;
    if (repo == null || locale == null) {
      _mapCountryCodes = const {};
      return;
    }

    final details = await CountryLocalizations.delegate.load(locale);
    _mapCountryCodes = await repo.fetchMapOfCountries(details);
  }
}
