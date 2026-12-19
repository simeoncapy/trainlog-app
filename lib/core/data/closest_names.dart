/// Finds the names closest to a typed query: first those that contain it,
/// then the nearest by Levenshtein distance.
///
/// Built once per list of names (the lower-case forms are kept), so a search
/// per keystroke does not lower-case thousands of names each time. The
/// distance is computed on two rows and given up as soon as it cannot beat
/// the names already kept, so a long query no longer costs a full table for
/// every name.
class ClosestNames {
  ClosestNames(Iterable<String> names)
      : _names = List.unmodifiable(names),
        _lower = List.unmodifiable(names.map((n) => n.toLowerCase()));

  final List<String> _names;
  final List<String> _lower;

  bool get isEmpty => _names.isEmpty;

  /// Up to [limit] names for [query]: those containing it, then the nearest
  /// others by edit distance (smallest first; ties keep the list order).
  List<String> search(String query, {int limit = 10}) {
    if (query.isEmpty || _names.isEmpty || limit <= 0) return const [];
    final q = query.toLowerCase();

    // 1) Substring matches, in list order.
    final substring = <int>[];
    for (var i = 0; i < _names.length; i++) {
      if (_lower[i].contains(q)) substring.add(i);
    }

    if (substring.length >= limit) {
      // Earliest match position first, then list order.
      final pos = {for (final i in substring) i: _lower[i].indexOf(q)};
      final sorted = [...substring]
        ..sort((a, b) {
          final c = pos[a]!.compareTo(pos[b]!);
          return c != 0 ? c : a.compareTo(b);
        });
      return [for (final i in sorted.take(limit)) _names[i]];
    }

    // 2) The nearest others, keeping only the best `need` as we go.
    final need = limit - substring.length;
    final inSubstring = substring.toSet();
    final best = <(int, int)>[]; // (distance, index), sorted by distance
    for (var i = 0; i < _names.length; i++) {
      if (inSubstring.contains(i)) continue;
      // A name must beat the worst kept one; an equal one keeps the earlier.
      final bound = best.length < need ? null : best.last.$1 - 1;
      if (bound != null && bound < 0) break;
      final d = _distance(q, _lower[i], bound);
      if (d == null) continue;
      var at = best.length;
      while (at > 0 && best[at - 1].$1 > d) {
        at--;
      }
      best.insert(at, (d, i));
      if (best.length > need) best.removeLast();
    }

    return [
      for (final i in substring) _names[i],
      for (final (_, i) in best) _names[i],
    ];
  }

  /// Levenshtein distance between [s] and [t], or null when it is above
  /// [max] (no limit when [max] is null).
  static int? _distance(String s, String t, int? max) {
    final m = s.length;
    final n = t.length;
    if (max != null && (m - n).abs() > max) return null;
    if (m == 0) return n;
    if (n == 0) return m;

    var prev = List<int>.generate(n + 1, (j) => j);
    var cur = List<int>.filled(n + 1, 0);
    for (var i = 1; i <= m; i++) {
      cur[0] = i;
      var rowMin = i;
      final si = s.codeUnitAt(i - 1);
      for (var j = 1; j <= n; j++) {
        final cost = si == t.codeUnitAt(j - 1) ? 0 : 1;
        var v = prev[j - 1] + cost;
        if (prev[j] + 1 < v) v = prev[j] + 1;
        if (cur[j - 1] + 1 < v) v = cur[j - 1] + 1;
        cur[j] = v;
        if (v < rowMin) rowMin = v;
      }
      // Every later row is at least this row's minimum.
      if (max != null && rowMin > max) return null;
      final tmp = prev;
      prev = cur;
      cur = tmp;
    }
    final d = prev[n];
    return (max != null && d > max) ? null : d;
  }
}
