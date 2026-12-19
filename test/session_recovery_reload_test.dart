import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/models/news_model.dart';
import 'package:trainlog_app/core/data/models/ranking_model.dart';
import 'package:trainlog_app/core/providers/railway_coverage_provider.dart';
import 'package:trainlog_app/core/providers/ranking_provider.dart';
import 'package:trainlog_app/core/providers/trainlog_provider.dart';
import 'package:trainlog_app/core/services/api/session_expiry.dart';
import 'package:trainlog_app/features/inbox/inbox_controller.dart';

/// A [TrainlogProvider] whose session can expire and recover: while
/// [sessionExpired], the fetches throw a [SessionExpiredException]; once the
/// session is restored they succeed, so a provider has something to reload.
class _RecoveringAuth extends ChangeNotifier implements TrainlogProvider {
  _RecoveringAuth({required this.expired});

  bool expired;

  List<LeaderboardEntry>? ranking;
  RailPercentageResult? coverage;

  int rankingCalls = 0;
  int coverageCalls = 0;

  @override
  bool get sessionExpired => expired;

  @override
  Future<RankingResult<LeaderboardEntry>> fetchRankingAll() async {
    rankingCalls++;
    final entries = ranking;
    if (expired || entries == null) throw const SessionExpiredException();
    return RankingResult(entries);
  }

  @override
  Future<RailPercentageResult> fetchRankingForRailPercentage() async {
    coverageCalls++;
    final result = coverage;
    if (expired || result == null) throw const SessionExpiredException();
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

LeaderboardEntry _leader(String name) => LeaderboardEntry(
      username: name,
      lastModified: null,
      trips: 10,
      length: 1000.0,
    );

RailPercentageResult _coverage() => RailPercentageResult(
      countries: [RailPercentageEntry(code: 'JP', data: const [])],
      subdivisions: const [],
    );

void main() {
  test('RankingProvider reloads once the session recovers', () async {
    final auth = _RecoveringAuth(expired: true)
      ..ranking = [_leader('lea.voyage')];
    final provider = RankingProvider(auth);
    addTearDown(provider.dispose);
    await provider.load();

    // Expired session: the fetch failed, nothing to show.
    expect(provider.error, isNotNull);
    expect(provider.entries, isEmpty);

    // The re-auth sheet logs the user back in → the session recovers.
    auth.expired = false;
    auth.notifyListeners();
    await pumpEventQueue();

    expect(provider.error, isNull);
    expect(provider.entries, isNotEmpty);
    expect(auth.rankingCalls, greaterThan(1));
  });

  test('RailwayCoverageProvider reloads once the session recovers', () async {
    final auth = _RecoveringAuth(expired: true)..coverage = _coverage();
    final provider = RailwayCoverageProvider(auth);
    addTearDown(provider.dispose);
    await provider.load();

    expect(provider.error, isNotNull);
    expect(provider.hasData, isFalse);

    auth.expired = false;
    auth.notifyListeners();
    await pumpEventQueue();

    expect(provider.error, isNull);
    expect(provider.hasData, isTrue);
    expect(auth.coverageCalls, greaterThan(1));
  });

  test('InboxController reloads once the session recovers', () async {
    final auth = _RecoveringAuth(expired: true);
    final now = DateTime(2026, 12, 1);
    final controller = InboxController(
      () async {
        if (auth.expired) throw const SessionExpiredException();
        return [
          NewsModel(
            id: 1,
            title: 'News',
            content: 'Hello',
            author: 'lea',
            created: now,
            lastModified: now,
            isNew: true,
          ),
        ];
      },
      auth: auth,
    );
    addTearDown(controller.dispose);
    await pumpEventQueue();

    expect(controller.loadFailed, isTrue);

    auth.expired = false;
    auth.notifyListeners();
    await pumpEventQueue();

    expect(controller.loadFailed, isFalse);
    expect(controller.news, isNotEmpty);
  });
}