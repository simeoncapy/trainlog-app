import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/models/trip_visibility.dart';
import 'package:trainlog_app/core/data/models/trips.dart';
import 'package:trainlog_app/features/trips/pending_trip_deletes_controller.dart';

Trips _trip(int i) => Trips(
  uid: '$i',
  username: 'simtester',
  originStation: 'Origin $i',
  destinationStation: 'Destination $i',
  startDatetime: DateTime(2026, 11, i, 8),
  endDatetime: DateTime(2026, 11, i, 10),
  estimatedTripDuration: 7200,
  tripLength: 427000,
  operatorName: '',
  countries: '{"FR": 427000}',
  lineName: 'TGV',
  created: DateTime(2026, 10, 1),
  lastModified: DateTime(2026, 10, 1),
  type: VehicleType.train,
  path: '',
  visibility: TripVisibility.private,
);

/// The server: what it was asked to delete, and what it answers.
class _Server {
  final asked = <String>[];
  bool accepts = true;

  /// When set, the answer waits for it.
  Completer<void>? gate;

  Future<bool> delete(Trips trip) async {
    asked.add(trip.uid);
    await gate?.future;
    return accepts;
  }
}

// testWidgets for its fake clock: the timers run on `pump`.
void main() {
  const delay = Duration(seconds: 5);

  testWidgets('a scheduled trip is hidden, then deleted after the delay', (
    t,
  ) async {
    final server = _Server();
    final pending = PendingTripDeletesController(deleteTrip: server.delete);
    var changes = 0;
    pending.addListener(() => changes++);

    pending.schedule(_trip(1));
    expect(pending.isHidden('1'), isTrue);
    expect(pending.canUndo('1'), isTrue);
    expect(pending.isHidden('2'), isFalse);
    expect(changes, 1);

    await t.pump(delay - const Duration(milliseconds: 1));
    expect(server.asked, isEmpty);

    await t.pump(const Duration(milliseconds: 1));
    expect(server.asked, ['1']);
    // Deleted: it stays hidden until the list is read again without it.
    expect(pending.isHidden('1'), isTrue);
    expect(pending.canUndo('1'), isFalse);
    expect(pending.undo('1'), isFalse);
    pending.dispose();
  });

  testWidgets('undo brings the trip back and nothing is sent', (t) async {
    final server = _Server();
    final pending = PendingTripDeletesController(deleteTrip: server.delete);

    pending.schedule(_trip(1));
    await t.pump(const Duration(seconds: 4));
    expect(pending.undo('1'), isTrue);
    expect(pending.isHidden('1'), isFalse);

    await t.pump(const Duration(seconds: 10));
    expect(server.asked, isEmpty);
    // Too late to undo twice.
    expect(pending.undo('1'), isFalse);
    pending.dispose();
    expect(server.asked, isEmpty);
  });

  testWidgets('a refusal brings the row back and is reported', (t) async {
    final server = _Server()..accepts = false;
    final failed = <String>[];
    final pending = PendingTripDeletesController(
      deleteTrip: server.delete,
      onFailed: (trip) => failed.add(trip.uid),
    );

    pending.schedule(_trip(1));
    await t.pump(delay);
    expect(server.asked, ['1']);
    expect(pending.isHidden('1'), isFalse);
    expect(failed, ['1']);

    // It can be deleted again.
    server.accepts = true;
    pending.schedule(_trip(1));
    await t.pump(delay);
    expect(server.asked, ['1', '1']);
    expect(pending.isHidden('1'), isTrue);
    expect(failed, ['1']);
    pending.dispose();
  });

  testWidgets('an error while deleting is a refusal', (t) async {
    final failed = <String>[];
    final pending = PendingTripDeletesController(
      deleteTrip: (_) async => throw Exception('offline'),
      onFailed: (trip) => failed.add(trip.uid),
    );
    pending.schedule(_trip(1));
    await t.pump(delay);
    expect(pending.isHidden('1'), isFalse);
    expect(failed, ['1']);
    pending.dispose();
  });

  testWidgets('the row stays hidden while the server answers', (t) async {
    final server = _Server()..gate = Completer<void>();
    final pending = PendingTripDeletesController(deleteTrip: server.delete);
    pending.schedule(_trip(1));
    await t.pump(delay);
    expect(server.asked, ['1']);
    expect(pending.isHidden('1'), isTrue);
    expect(pending.canUndo('1'), isFalse);
    server.gate!.complete();
    await t.pump();
    expect(pending.isHidden('1'), isTrue);
    pending.dispose();
  });

  testWidgets('only the last deletion can be undone', (t) async {
    final server = _Server();
    final pending = PendingTripDeletesController(deleteTrip: server.delete);

    pending.schedule(_trip(1));
    await t.pump(const Duration(seconds: 1));
    pending.schedule(_trip(2));
    // The first one was sent when the second took its place.
    expect(server.asked, ['1']);
    expect(pending.canUndo('1'), isFalse);
    expect(pending.canUndo('2'), isTrue);

    expect(pending.undo('2'), isTrue);
    await t.pump(const Duration(seconds: 10));
    expect(server.asked, ['1']);
    pending.dispose();
  });

  testWidgets('flush sends what is waiting at once (app paused)', (t) async {
    final server = _Server();
    final pending = PendingTripDeletesController(deleteTrip: server.delete);

    pending.schedule(_trip(1));
    await pending.flush();
    expect(server.asked, ['1']);
    expect(pending.isHidden('1'), isTrue);

    // The timer does not send it a second time.
    await t.pump(const Duration(seconds: 10));
    expect(server.asked, ['1']);
    pending.dispose();
  });

  testWidgets('dispose sends what is waiting (page closed)', (t) async {
    final server = _Server();
    final failed = <String>[];
    final pending = PendingTripDeletesController(
      deleteTrip: server.delete,
      onFailed: (trip) => failed.add(trip.uid),
    );
    var changes = 0;
    pending.addListener(() => changes++);

    pending.schedule(_trip(1));
    expect(changes, 1);
    pending.dispose();
    expect(server.asked, ['1']);

    // No timer is left, and nobody is notified any more.
    await t.pump(const Duration(seconds: 10));
    expect(server.asked, ['1']);
    expect(changes, 1);
    expect(failed, isEmpty);
  });
}
