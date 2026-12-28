import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/player.dart';

Future<(AppDatabase, SessionRepository, PlayerRecord, PlayerRecord)>
    setup() async {
  final database = AppDatabase.forTesting(NativeDatabase.memory());
  final firstId = await database.playerDao.insertPlayer(
    PlayersCompanion.insert(firstName: 'Ada', createdAt: 1),
  );
  final secondId = await database.playerDao.insertPlayer(
    PlayersCompanion.insert(
      firstName: 'Bora',
      createdAt: 2,
      archived: const Value(true),
    ),
  );
  return (
    database,
    SessionRepository(database),
    PlayerRecord(id: firstId, firstName: 'Ada'),
    PlayerRecord(id: secondId, firstName: 'Bora', archived: true),
  );
}

void main() {
  test('creates a session atomically and snapshots archived players', () async {
    final (database, repository, first, archived) = await setup();
    addTearDown(database.close);

    final (sessionId, memberIds) = await repository.createSession(
      gameType: 'PISTI',
      playersSeatOrder: [first, archived],
      config: {'mode': 'single'},
      createdAt: 10,
    );
    final snapshot = await repository.loadSnapshot(sessionId);

    expect(memberIds.keys, [first.id, archived.id]);
    expect(snapshot?.playersSeatOrder.map((player) => player.id),
        [first.id, archived.id]);
    expect(snapshot?.playersSeatOrder.last.archived, isTrue);
    expect(snapshot?.config, {'mode': 'single'});
  });

  test('counts only scored rounds and totals scores plus penalties', () async {
    final (database, repository, first, second) = await setup();
    addTearDown(database.close);
    final (sessionId, memberIds) = await repository.createSession(
      gameType: 'PISTI',
      playersSeatOrder: [first, second],
      config: const {},
      createdAt: 10,
    );
    final scoredRound = await repository.createRound(
      sessionId: sessionId,
      roundIndex: 0,
      meta: {'one': '1'},
      createdAt: 11,
    );
    await repository.saveScores(
      roundId: scoredRound,
      sessionPlayerIdByPlayerId: memberIds,
      scoresByPlayerId: {first.id: 20},
      timestamp: 12,
    );
    await repository.addPenalty(
      roundId: scoredRound,
      sessionPlayerId: memberIds[second.id]!,
      typeKey: 'custom_preset',
      label: 'Penalty',
      points: -4,
      timestamp: 13,
    );
    await repository.createRound(
      sessionId: sessionId,
      roundIndex: 1,
      meta: const {},
      createdAt: 14,
    );

    final snapshot = await repository.loadSnapshot(sessionId);
    expect(snapshot?.scoredRoundCount, 1);
    expect(snapshot?.totalsByPlayerId, {first.id: 20, second.id: -4});
  });

  test(
      'undo protects against stale round requests and reopens finished sessions',
      () async {
    final (database, repository, first, second) = await setup();
    addTearDown(database.close);
    final (sessionId, memberIds) = await repository.createSession(
      gameType: 'PISTI',
      playersSeatOrder: [first, second],
      config: const {},
      createdAt: 10,
    );
    final roundId = await repository.createRound(
      sessionId: sessionId,
      roundIndex: 1,
      meta: const {},
      createdAt: 11,
    );
    await repository.saveScores(
      roundId: roundId,
      sessionPlayerIdByPlayerId: memberIds,
      scoresByPlayerId: {first.id: 1},
      timestamp: 12,
    );
    await repository.finishSession(sessionId, timestamp: 13);

    expect(
      await repository.undoLatestScoredRound(sessionId, expectedRoundIndex: 2),
      isNull,
    );
    expect((await repository.loadSnapshot(sessionId))?.scoredRoundCount, 1);
    expect(
      await repository.undoLatestScoredRound(sessionId, expectedRoundIndex: 1),
      1,
    );
    final snapshot = await repository.loadSnapshot(sessionId);
    expect(snapshot?.scoredRoundCount, 0);
    expect(snapshot?.session.status, 'ACTIVE');
    expect(snapshot?.session.finishedAt, isNull);
  });

  test('score edits write audit entries only when the score changes', () async {
    final (database, repository, first, second) = await setup();
    addTearDown(database.close);
    final (sessionId, memberIds) = await repository.createSession(
      gameType: 'PISTI',
      playersSeatOrder: [first, second],
      config: const {},
      createdAt: 10,
    );
    final roundId = await repository.createRound(
      sessionId: sessionId,
      roundIndex: 1,
      meta: const {},
      createdAt: 11,
    );
    await repository.saveScores(
      roundId: roundId,
      sessionPlayerIdByPlayerId: memberIds,
      scoresByPlayerId: {first.id: 10},
      timestamp: 12,
    );
    await repository.updateRoundScores(
      sessionId: sessionId,
      roundId: roundId,
      roundIndex: 1,
      sessionPlayerIdByPlayerId: memberIds,
      newScoresByPlayerId: {first.id: 10, second.id: 5},
      timestamp: 15,
    );

    final audits = await database.select(database.auditLogs).get();
    expect(
        audits
            .map((entry) => (entry.playerId, entry.oldPoints, entry.newPoints)),
        [
          (second.id, 0, 5),
        ]);
  });

  test('reuses an unscored draft round and refreshes its metadata', () async {
    final (database, repository, first, second) = await setup();
    addTearDown(database.close);
    final (sessionId, memberIds) = await repository.createSession(
      gameType: 'PISTI',
      playersSeatOrder: [first, second],
      config: const {},
      createdAt: 10,
    );
    final roundId = await repository.createRound(
      sessionId: sessionId,
      roundIndex: 1,
      meta: {'old': 'value'},
      createdAt: 11,
    );
    await repository.addPenalty(
      roundId: roundId,
      sessionPlayerId: memberIds[first.id]!,
      typeKey: 'work',
      label: 'Work',
      points: 2,
      timestamp: 12,
    );
    final reusedId = await repository.createRound(
      sessionId: sessionId,
      roundIndex: 1,
      meta: {'new': 'value'},
      createdAt: 13,
    );
    final snapshot = await repository.loadSnapshot(sessionId);

    expect(reusedId, roundId);
    // Meta birleşir: ceza ekleme görev/konuşanı silmez (madde 8).
    expect(snapshot?.rounds.single.meta, {'old': 'value', 'new': 'value'});
    expect(snapshot?.rounds.single.penalties, hasLength(1));
  });

  test('Küt undo removes scores and speaker bonus but keeps work penalties',
      () async {
    final (database, repository, first, second) = await setup();
    addTearDown(database.close);
    final (sessionId, memberIds) = await repository.createSession(
      gameType: 'KUT',
      playersSeatOrder: [first, second],
      config: const {},
      createdAt: 10,
    );
    final roundId = await repository.createRound(
      sessionId: sessionId,
      roundIndex: 1,
      meta: {'task': 'TASK'},
      createdAt: 11,
    );
    await repository.saveScores(
      roundId: roundId,
      sessionPlayerIdByPlayerId: memberIds,
      scoresByPlayerId: {first.id: 12},
      timestamp: 12,
    );
    for (final (type, label) in [
      ('work', 'Work'),
      ('speaker_bonus', 'Bonus')
    ]) {
      await repository.addPenalty(
        roundId: roundId,
        sessionPlayerId: memberIds[first.id]!,
        typeKey: type,
        label: label,
        points: 1,
        timestamp: 13,
      );
    }

    expect(
      await repository.undoLatestKutRound(sessionId, expectedRoundIndex: 2),
      isNull,
    );
    expect(
      await repository.undoLatestKutRound(sessionId, expectedRoundIndex: 1),
      1,
    );
    final snapshot = await repository.loadSnapshot(sessionId);
    expect(snapshot?.rounds.single.scoresByPlayerId, isEmpty);
    expect(
        snapshot?.rounds.single.penalties.map((penalty) => penalty.typeKey), [
      'work',
    ]);
  });
}
