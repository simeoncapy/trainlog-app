import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/core/providers/pre_record_provider.dart';
import 'package:trainlog_app/features/spr/geolog_station_search_controller.dart';

const _stations = <StationCandidate>[
  ('Lyon Part-Dieu', 'Boulevard Vivier-Merle', VehicleType.train, 480.0),
  ('Gare Part-Dieu Villette', 'Rue de la Villette', VehicleType.tram, 120.0),
  ('Brotteaux', null, VehicleType.metro, 950.0),
  (null, 'Place Jules Ferry', VehicleType.bus, 700.0),
];

void main() {
  final radii = <int>[];
  var calls = 0;
  var failures = 0;
  var radiusSetting = 500;

  GeologStationSearchController controller() => GeologStationSearchController(
    lat: 45.76,
    long: 4.86,
    lookup: (lat, long, {required distanceLimitMeters}) async {
      calls++;
      radii.add(distanceLimitMeters);
      if (failures > 0) {
        failures--;
        throw Exception('offline');
      }
      return List.of(_stations);
    },
    radiusSetting: () => radiusSetting,
  );

  setUp(() {
    radii.clear();
    calls = 0;
    failures = 0;
    radiusSetting = 500;
  });

  test('loads the stations around, nearest first', () async {
    final c = controller();
    var notified = 0;
    c.addListener(() => notified++);
    expect(c.isLoading, isTrue);
    expect(c.results, isEmpty);

    await c.load();
    expect(c.isLoading, isFalse);
    expect(c.failed, isFalse);
    expect(c.results.map((s) => s.$4), [120.0, 480.0, 700.0, 950.0]);
    expect(notified, 1);
  });

  test('reaches 1000 m at least, further with the radius setting', () async {
    await controller().load();
    radiusSetting = 2500;
    await controller().load();
    expect(radii, [1000, 2500]);
  });

  test('filters by name or address, whatever the case', () async {
    final c = controller();
    await c.load();
    var notified = 0;
    c.addListener(() => notified++);

    c.query = ' part-DIEU ';
    expect(c.results.map((s) => s.$1), [
      'Gare Part-Dieu Villette',
      'Lyon Part-Dieu',
    ]);
    c.query = 'jules';
    expect(c.results.single.$2, 'Place Jules Ferry');
    c.query = 'nowhere';
    expect(c.results, isEmpty);
    c.query = 'nowhere';
    expect(notified, 3);
    c.query = '';
    expect(c.results.length, 4);
    // `matching` filters without touching the page's query.
    expect(c.matching('brot').single.$1, 'Brotteaux');
    expect(c.query, '');
  });

  test('the stations are looked up once', () async {
    final c = controller();
    await Future.wait([c.load(), c.load()]);
    await c.load();
    expect((await c.search('lyon')).single.$1, 'Lyon Part-Dieu');
    expect(calls, 1);
  });

  test('a failed lookup is not kept: the next one asks again', () async {
    failures = 1;
    final c = controller();
    await c.load();
    expect(c.failed, isTrue);
    expect(c.isLoading, isFalse);
    expect(c.results, isEmpty);

    expect((await c.search('')).length, 4);
    expect(c.failed, isFalse);
    expect(calls, 2);
  });

  test('disposed while loading: no notification', () async {
    final c = controller();
    final loading = c.load();
    c.dispose();
    await loading;
  });
}
