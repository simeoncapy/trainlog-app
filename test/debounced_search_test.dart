import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/utils/debounced_search.dart';

void main() {
  const pause = Duration(milliseconds: 30);
  const timeout = Timeout(Duration(seconds: 5));

  DebouncedSearch<String> make() => DebouncedSearch<String>(delay: pause);

  test('searches once the pause has passed', () async {
    final search = make();
    var calls = 0;
    final found = search.run(() async {
      calls++;
      return ['Lyon'];
    });
    await Future<void>.delayed(Duration.zero);
    expect(calls, 0);
    expect(await found, ['Lyon']);
    expect(calls, 1);
  }, timeout: timeout);

  test('a search that throws finds nothing instead of never ending', () async {
    final search = make();
    final found = await search.run(() async => throw StateError('offline'));
    expect(found, isEmpty);
  }, timeout: timeout);

  test(
    'a search replaced by a newer one resolves too, without running',
    () async {
      final search = make();
      var firstRan = false;
      final first = search.run(() async {
        firstRan = true;
        return ['Ly'];
      });
      final second = search.run(() async => ['Lyon']);
      expect(await first, isEmpty);
      expect(await second, ['Lyon']);
      expect(firstRan, isFalse);
    },
    timeout: timeout,
  );

  test('cancel and dispose resolve the search still waiting', () async {
    final search = make();
    var ran = false;
    final found = search.run(() async {
      ran = true;
      return ['Lyon'];
    });
    search.dispose();
    expect(await found, isEmpty);
    await Future<void>.delayed(pause * 2);
    expect(ran, isFalse);
  }, timeout: timeout);
}
