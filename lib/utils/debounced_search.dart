import 'dart:async';

/// Runs a search once the query has stopped changing for [delay], so that
/// typing does not send one request per letter.
///
/// Every call resolves: a call replaced by a newer one, a search that
/// throws and a disposed debouncer all give an empty list, so a caller
/// awaiting the result (a spinner) is never left waiting.
class DebouncedSearch<T> {
  DebouncedSearch({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  Timer? _timer;
  Completer<List<T>>? _pending;

  /// Schedules [search]; the previous call still waiting resolves to an
  /// empty list.
  Future<List<T>> run(Future<List<T>> Function() search) {
    cancel();
    final done = Completer<List<T>>();
    _pending = done;
    _timer = Timer(delay, () async {
      var results = <T>[];
      try {
        results = await search();
      } catch (_) {
        // A failed search finds nothing.
      }
      if (!done.isCompleted) done.complete(results);
    });
    return done.future;
  }

  /// Drops the search still waiting for its pause; its call resolves to an
  /// empty list.
  void cancel() {
    _timer?.cancel();
    _timer = null;
    final pending = _pending;
    _pending = null;
    if (pending != null && !pending.isCompleted) pending.complete(<T>[]);
  }

  void dispose() => cancel();
}
