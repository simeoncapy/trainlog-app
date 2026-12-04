import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/data/models/trips.dart';

/// Trip deletions that can still be undone (the full swipe of the iOS trips
/// list, which does not ask first).
///
/// A trip is deleted on the server, where nothing is undone. So the row is
/// only hidden at first ([isHidden]), and the server is asked once [delay]
/// has passed without an [undo]: the time the "Undo" message stays on
/// screen. A refusal brings the row back and is reported to [onFailed].
///
/// Only the last deletion can be undone, as only one message is on screen:
/// scheduling another one sends the earlier ones. [flush] sends what is
/// waiting at once, for when the page goes away or the app is paused;
/// [dispose] does it too, so nothing scheduled is ever dropped.
class PendingTripDeletesController extends ChangeNotifier {
  PendingTripDeletesController({
    required Future<bool> Function(Trips trip) deleteTrip,
    this.delay = const Duration(seconds: 5),
    this.onFailed,
  }) : _deleteTrip = deleteTrip;

  /// Deletes [trip] on the server and locally; true once it is deleted.
  final Future<bool> Function(Trips trip) _deleteTrip;

  /// How long a deletion can be undone.
  final Duration delay;

  /// The server refused to delete this trip, whose row is back. The view
  /// says so.
  void Function(Trips trip)? onFailed;

  /// Waiting for [delay], by trip uid.
  final Map<String, ({Trips trip, Timer timer})> _waiting = {};

  /// Being deleted, or deleted: the row stays hidden until the list is read
  /// again without it.
  final Set<String> _gone = {};
  bool _disposed = false;

  /// Whether the trip's row is hidden: its deletion is waiting, running or
  /// done.
  bool isHidden(String uid) => _waiting.containsKey(uid) || _gone.contains(uid);

  /// Whether [undo] can still bring this trip back.
  bool canUndo(String uid) => _waiting.containsKey(uid);

  /// Hides [trip] and deletes it after [delay], unless [undo] is called
  /// first. The deletions already waiting are sent now.
  void schedule(Trips trip) {
    if (_disposed || isHidden(trip.uid)) return;
    unawaited(flush());
    _waiting[trip.uid] = (
      trip: trip,
      timer: Timer(delay, () => _send(trip.uid)),
    );
    _notify();
  }

  /// Brings the trip back; false when it is too late (already sent).
  bool undo(String uid) {
    final waiting = _waiting.remove(uid);
    if (waiting == null) return false;
    waiting.timer.cancel();
    _notify();
    return true;
  }

  /// Sends every waiting deletion now; completes once the server answered.
  Future<void> flush() =>
      Future.wait([for (final uid in _waiting.keys.toList()) _send(uid)]);

  Future<void> _send(String uid) async {
    final waiting = _waiting.remove(uid);
    if (waiting == null) return;
    waiting.timer.cancel();
    _gone.add(uid);

    var deleted = false;
    try {
      deleted = await _deleteTrip(waiting.trip);
    } catch (e) {
      debugPrint('PendingTripDeletesController: deleting $uid failed: $e');
    }
    if (deleted) return;

    _gone.remove(uid);
    _notify();
    onFailed?.call(waiting.trip);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    unawaited(flush());
    _disposed = true;
    super.dispose();
  }
}
