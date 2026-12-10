import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trainlog_app/core/providers/settings_provider.dart';
import 'package:trainlog_app/core/providers/trips_provider.dart';
import 'package:trainlog_app/core/services/api/trainlog_http_client.dart';
import 'package:trainlog_app/core/services/api/trips_api.dart';

/// A [TripsApi] that records whether a user-scoped fetch was attempted. Used to
/// prove that an empty/missing username short-circuits before any network call.
class _RecordingTripsApi extends TripsApi {
  _RecordingTripsApi() : super(TrainlogHttpClient());

  bool fullFetchCalled = false;

  @override
  Future<String> fetchAllTripsData(String username) async {
    fullFetchCalled = true;
    return '';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  late SettingsProvider settings;
  late TripsProvider trips;

  setUp(() async {
    settings = SettingsProvider();
    await settings.ready;
    trips = TripsProvider();
  });

  tearDown(() {
    trips.dispose();
    settings.dispose();
  });

  test('does not fetch /u//export when the username is null', () async {
    final api = _RecordingTripsApi();
    trips.updateDeps(service: api, settings: settings, username: null);

    final result = await trips.loadNecessaryTripsData(hardRefresh: true);

    expect(result, TripsSyncResult.failed);
    expect(api.fullFetchCalled, isFalse,
        reason: 'a null username must not build a user-scoped request');
  });

  test('does not fetch /u//export when the username is empty', () async {
    final api = _RecordingTripsApi();
    trips.updateDeps(service: api, settings: settings, username: '');

    final result = await trips.loadNecessaryTripsData(hardRefresh: true);

    expect(result, TripsSyncResult.failed);
    expect(api.fullFetchCalled, isFalse,
        reason: 'an empty username must not build a user-scoped request');
  });
}