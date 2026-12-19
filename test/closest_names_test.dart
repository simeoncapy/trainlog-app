import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/closest_names.dart';

/// The search as it was written before (full table per name), kept here as
/// the reference: the new one must give the same distances.
int _naive(String s, String t) {
  final m = s.length, n = t.length;
  final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));
  for (var i = 0; i <= m; i++) {
    dp[i][0] = i;
  }
  for (var j = 0; j <= n; j++) {
    dp[0][j] = j;
  }
  for (var i = 1; i <= m; i++) {
    for (var j = 1; j <= n; j++) {
      final c = s[i - 1] == t[j - 1] ? 0 : 1;
      dp[i][j] = [dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + c]
          .reduce(min);
    }
  }
  return dp[m][n];
}

void main() {
  const names = [
    'SNCF',
    'SNCB',
    'Deutsche Bahn',
    'JR East',
    'JR West',
    'JR Central',
    'Trenitalia',
    'Renfe',
    'Eurostar',
    'ÖBB',
    'SBB',
    'Air France',
  ];

  test('substring matches come first, then the nearest names', () {
    final r = ClosestNames(names).search('jr', limit: 5);
    expect(r.take(3), ['JR East', 'JR West', 'JR Central']);
    expect(r, hasLength(5));
  });

  test('enough substring matches: earliest position first', () {
    final r = ClosestNames(names).search('r', limit: 3);
    expect(r, hasLength(3));
    for (final n in r) {
      expect(n.toLowerCase().contains('r'), isTrue);
    }
    expect(r.first, 'Renfe'); // "r" at position 0
  });

  test('case does not matter and an empty query finds nothing', () {
    final c = ClosestNames(names);
    expect(c.search('sncf', limit: 1), ['SNCF']);
    expect(c.search(''), isEmpty);
    expect(ClosestNames(const []).search('x'), isEmpty);
  });

  test('fuzzy part gives the same distances as a full table', () {
    final rnd = Random(7);
    String word(int len) => String.fromCharCodes(
        List.generate(len, (_) => 97 + rnd.nextInt(6)));
    final pool = List.generate(400, (_) => word(3 + rnd.nextInt(12)));
    final c = ClosestNames(pool);
    for (var k = 0; k < 60; k++) {
      final q = word(1 + rnd.nextInt(14));
      final got = c.search(q, limit: 10);
      final substring = [for (final n in pool) if (n.contains(q)) n];
      if (substring.length >= 10) continue;

      // Same names count, and the fuzzy ones have the smallest distances.
      expect(got, hasLength(min(10, pool.length)));
      final fuzzy = got.skip(substring.length).toList();
      final others = [
        for (final n in pool)
          if (!n.contains(q)) _naive(q, n)
      ]..sort();
      expect(
        [for (final n in fuzzy) _naive(q, n)],
        others.take(fuzzy.length).toList(),
        reason: 'query "$q"',
      );
    }
  });

  test('a long query over many names stays fast', () {
    final rnd = Random(1);
    final pool = List.generate(
      5000,
      (_) => String.fromCharCodes(
          List.generate(8 + rnd.nextInt(20), (_) => 97 + rnd.nextInt(26))),
    );
    final c = ClosestNames(pool);
    final sw = Stopwatch()..start();
    for (var i = 0; i < 20; i++) {
      c.search('compagnie des transports $i', limit: 10);
    }
    // 20 searches; a frame is 16 ms, keep well under one each.
    expect(sw.elapsedMilliseconds, lessThan(20 * 16));
  });
}
