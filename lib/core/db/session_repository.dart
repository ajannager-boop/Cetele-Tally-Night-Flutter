import 'package:drift/drift.dart';

import '../meta_codec.dart';
import '../model/player.dart';
import 'app_database.dart';

class SessionRoundSnapshot {
  const SessionRoundSnapshot({
    required this.id,
    required this.roundIndex,
    required this.meta,
    required this.scoresByPlayerId,
    required this.penalties,
  });

  final int id;
  final int roundIndex;
  final Map<String, String> meta;
  final Map<int, int> scoresByPlayerId;
  final List<PenaltyEntry> penalties;
}

class SessionSnapshot {
  SessionSnapshot({
    required this.session,
    required this.config,
    required this.playersSeatOrder,
    required this.sessionPlayerIdByPlayerId,
    required this.rounds,
  });

  final GameSession session;
  final Map<String, String> config;
  final List<PlayerRecord> playersSeatOrder;
  final Map<int, int> sessionPlayerIdByPlayerId;
  final List<SessionRoundSnapshot> rounds;

  // King Tek Başına "ignored" elinde skor yazılmaz; tur kingMade
  // meta'sıyla skorlu sayılır (Android ile aynı).
  late final List<SessionRoundSnapshot> scoredRounds = rounds.where((round) {
    if (round.meta['kingMade'] == '1') return true;
    if (round.scoresByPlayerId.isEmpty) return false;
    // Kısmi skorlu Küt turu tamamlanmış el sayılmaz: tüm oyuncuların
    // skoru yazılmadan tur açık kalır.
    if (session.gameType == 'KUT' &&
        round.scoresByPlayerId.length < playersSeatOrder.length) {
      return false;
    }
    return true;
  }).toList();

  int get scoredRoundCount => scoredRounds.length;

  /// Yalnız skorlu ellerin toplamı: paylaşım aynası kısmi elin
  /// skorunu sızdırmaz, aynalanan ellerle tutarlıdır.
  late final Map<int, int> scoredTotalsByPlayerId = _totals(scoredRounds);

  late final Map<int, int> totalsByPlayerId = _totals(rounds);

  late final Map<int, int> _playerIdBySessionPlayerId = {
    for (final entry in sessionPlayerIdByPlayerId.entries)
      entry.value: entry.key,
  };

  Map<int, int> _totals(List<SessionRoundSnapshot> source) {
    final totals = {for (final player in playersSeatOrder) player.id: 0};
    for (final round in source) {
      for (final entry in round.scoresByPlayerId.entries) {
        totals[entry.key] = (totals[entry.key] ?? 0) + entry.value;
      }
      for (final penalty in round.penalties) {
        final playerId = _playerIdBySessionPlayerId[penalty.sessionPlayerId];
        if (playerId != null) {
          totals[playerId] = (totals[playerId] ?? 0) + penalty.points;
        }
      }
    }
    return totals;
  }
}

/// Bitmiş oyun özeti (geçmiş/istatistik/profil listeleri): tam snapshot
/// (tüm eller/skorlar) yerine oturum + koltuk sırası + oyuncu toplamları
/// + el sayısı. Toplamlar [SessionSnapshot.totalsByPlayerId] ile aynıdır
/// (skorlar + cezalar).
class FinishedSessionSummary {
  FinishedSessionSummary({
    required this.session,
    required this.playersSeatOrder,
    required this.totalsByPlayerId,
    required this.roundCount,
  });

  final GameSession session;
  final List<PlayerRecord> playersSeatOrder;
  final Map<int, int> totalsByPlayerId;
  final int roundCount;
  Map<String, String> get config => MetaCodec.decode(session.configJson);
}

class ActiveSessionSummary {
  const ActiveSessionSummary({
    required this.session,
    required this.playersSeatOrder,
    required this.roundCount,
  });

  final GameSession session;
  final List<PlayerRecord> playersSeatOrder;
  final int roundCount;
  Map<String, String> get config => MetaCodec.decode(session.configJson);
}

/// Oturum değişikliği bildirimi (K2 paylaşım aynası): skor/el/durum
/// değişince paylaşım servisi aynayı senkron kuyruğuna yazar. Silmede
/// [deleted] true ve paylaşım bilgileri silme öncesi değerlerdir.
typedef SessionChangedCallback = void Function(
  int sessionId, {
  bool deleted,
  bool sharingEnabled,
  String? sharedOwnerUid,
});

class SessionRepository {
  const SessionRepository(this._db, {this.onSessionChanged});

  final AppDatabase _db;
  final SessionChangedCallback? onSessionChanged;

  void _notify(int sessionId) => onSessionChanged?.call(sessionId);

  Future<(int sessionId, Map<int, int> sessionPlayerIdByPlayerId)>
      createSession({
    required String gameType,
    required List<PlayerRecord> playersSeatOrder,
    required Map<String, String> config,
    int? createdAt,
    bool sharingEnabled = false,
    String? sharedOwnerUid,
  }) async {
    final result = await _db.transaction(() async {
      final sessionId = await _db.into(_db.gameSessions).insert(
            GameSessionsCompanion.insert(
              gameType: gameType,
              configJson: Value(MetaCodec.encode(config)),
              createdAt: createdAt ?? DateTime.now().millisecondsSinceEpoch,
              sharingEnabled: Value(sharingEnabled),
              sharedOwnerUid: Value(sharedOwnerUid),
            ),
          );
      final mapping = <int, int>{};
      for (var index = 0; index < playersSeatOrder.length; index++) {
        final player = playersSeatOrder[index];
        final id = await _db.into(_db.sessionPlayers).insert(
              SessionPlayersCompanion.insert(
                sessionId: sessionId,
                playerId: player.id,
                seatOrder: index,
              ),
            );
        mapping[player.id] = id;
      }
      return (sessionId, mapping);
    });
    _notify(result.$1);
    return result;
  }

  /// Paylaşımı aç/kapat (§5.1, §5.3 geri alma). Sahip uid'i açılışta
  /// kilitlenir; kapatmada ayna tombstone'u paylaşım servisince yazılır.
  Future<void> setSharing(int sessionId,
      {required bool enabled, String? ownerUid}) async {
    await (_db.update(_db.gameSessions)
          ..where((session) => session.id.equals(sessionId)))
        .write(GameSessionsCompanion(
      sharingEnabled: Value(enabled),
      sharedOwnerUid: Value(ownerUid),
    ));
    _notify(sessionId);
  }

  Future<int> createRound({
    required int sessionId,
    required int roundIndex,
    Map<String, String> meta = const {},
    int? createdAt,
  }) async {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.rounds)
            ..where((row) =>
                row.sessionId.equals(sessionId) &
                row.roundIndex.equals(roundIndex)))
          .getSingleOrNull();
      if (existing != null) {
        final hasScores = await (_db.select(_db.scoreEntries)
              ..where((row) => row.roundId.equals(existing.id))
              ..limit(1))
            .getSingleOrNull();
        if (hasScores != null) {
          throw StateError('A scored round cannot be reopened as a draft.');
        }
        // Ceza ekleme gibi meta'sız çağrılar mevcut tur meta'sını
        // (görev/konuşan) silmez; verilen anahtarlar üstüne yazılır.
        if (meta.isNotEmpty) {
          final merged = {...MetaCodec.decode(existing.metaJson), ...meta};
          await updateRoundMeta(existing.id, merged);
        }
        return existing.id;
      }
      return _db.into(_db.rounds).insert(
            RoundsCompanion.insert(
              sessionId: sessionId,
              roundIndex: roundIndex,
              metaJson: Value(MetaCodec.encode(meta)),
              createdAt: createdAt ?? DateTime.now().millisecondsSinceEpoch,
            ),
          );
    });
  }

  Future<void> updateRoundMeta(int roundId, Map<String, String> meta) async {
    await (_db.update(_db.rounds)..where((round) => round.id.equals(roundId)))
        .write(RoundsCompanion(metaJson: Value(MetaCodec.encode(meta))));
  }

  Future<void> saveScores({
    required int roundId,
    required Map<int, int> sessionPlayerIdByPlayerId,
    required Map<int, int> scoresByPlayerId,
    int? timestamp,
  }) async {
    final now = timestamp ?? DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      for (final entry in scoresByPlayerId.entries) {
        final sessionPlayerId = sessionPlayerIdByPlayerId[entry.key];
        if (sessionPlayerId == null) continue;
        await (_db.delete(_db.scoreEntries)
              ..where((score) =>
                  score.roundId.equals(roundId) &
                  score.sessionPlayerId.equals(sessionPlayerId)))
            .go();
        await _db.into(_db.scoreEntries).insert(
              ScoreEntriesCompanion.insert(
                roundId: roundId,
                sessionPlayerId: sessionPlayerId,
                points: entry.value,
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
    });
  }

  Future<int> addPenalty({
    required int roundId,
    required int sessionPlayerId,
    required String typeKey,
    required String label,
    required int points,
    int? timestamp,
  }) async {
    final id = await _db.into(_db.penaltyEntries).insert(
          PenaltyEntriesCompanion.insert(
            roundId: roundId,
            sessionPlayerId: sessionPlayerId,
            typeKey: typeKey,
            label: label,
            points: points,
            createdAt: timestamp ?? DateTime.now().millisecondsSinceEpoch,
          ),
        );
    final round = await (_db.select(_db.rounds)
          ..where((row) => row.id.equals(roundId)))
        .getSingleOrNull();
    if (round != null) _notify(round.sessionId);
    return id;
  }

  /// El kaydını tek transaction'da yazar: tur (meta birleşimiyle) +
  /// skorlar + ek ceza kalemleri + isteğe bağlı config güncellemesi.
  /// Herhangi bir adım hata verirse hiçbiri yazılmaz.
  Future<int> commitHand({
    required int sessionId,
    required int roundIndex,
    required Map<String, String> meta,
    required Map<int, int> sessionPlayerIdByPlayerId,
    required Map<int, int> scoresByPlayerId,
    bool writeScores = true,
    List<({int sessionPlayerId, String typeKey, String label, int points})>
        extraPenalties = const [],
    Map<String, String>? configUpdate,
  }) async {
    final roundId = await _db.transaction(() async {
      final existing = await (_db.select(_db.rounds)
            ..where((row) =>
                row.sessionId.equals(sessionId) &
                row.roundIndex.equals(roundIndex)))
          .getSingleOrNull();
      final int roundId;
      if (existing != null) {
        final hasScores = await (_db.select(_db.scoreEntries)
              ..where((row) => row.roundId.equals(existing.id))
              ..limit(1))
            .getSingleOrNull();
        if (hasScores != null) {
          throw StateError('A scored round cannot be reopened as a draft.');
        }
        roundId = existing.id;
        if (meta.isNotEmpty) {
          final merged = {...MetaCodec.decode(existing.metaJson), ...meta};
          await updateRoundMeta(roundId, merged);
        }
      } else {
        roundId = await _db.into(_db.rounds).insert(
              RoundsCompanion.insert(
                sessionId: sessionId,
                roundIndex: roundIndex,
                metaJson: Value(MetaCodec.encode(meta)),
                createdAt: DateTime.now().millisecondsSinceEpoch,
              ),
            );
      }
      if (writeScores) {
        final now = DateTime.now().millisecondsSinceEpoch;
        for (final entry in scoresByPlayerId.entries) {
          final memberId = sessionPlayerIdByPlayerId[entry.key];
          if (memberId == null) {
            throw StateError('Unknown session player ${entry.key}');
          }
          await (_db.delete(_db.scoreEntries)
                ..where((score) =>
                    score.roundId.equals(roundId) &
                    score.sessionPlayerId.equals(memberId)))
              .go();
          await _db.into(_db.scoreEntries).insert(
                ScoreEntriesCompanion.insert(
                  roundId: roundId,
                  sessionPlayerId: memberId,
                  points: entry.value,
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
      }
      for (final penalty in extraPenalties) {
        await _db.into(_db.penaltyEntries).insert(
              PenaltyEntriesCompanion.insert(
                roundId: roundId,
                sessionPlayerId: penalty.sessionPlayerId,
                typeKey: penalty.typeKey,
                label: penalty.label,
                points: penalty.points,
                createdAt: DateTime.now().millisecondsSinceEpoch,
              ),
            );
      }
      if (configUpdate != null) {
        await updateConfig(sessionId, configUpdate);
      }
      return roundId;
    });
    _notify(sessionId);
    return roundId;
  }

  Future<void> deletePenalty(int id) async {
    final penalty = await (_db.select(_db.penaltyEntries)
          ..where((row) => row.id.equals(id)))
        .getSingleOrNull();
    await (_db.delete(_db.penaltyEntries)..where((row) => row.id.equals(id)))
        .go();
    if (penalty != null) {
      final round = await (_db.select(_db.rounds)
            ..where((row) => row.id.equals(penalty.roundId)))
          .getSingleOrNull();
      if (round != null) _notify(round.sessionId);
    }
  }

  Future<void> finishSession(int sessionId, {int? timestamp}) async {
    await (_db.update(_db.gameSessions)
          ..where((session) => session.id.equals(sessionId)))
        .write(GameSessionsCompanion(
      status: const Value('FINISHED'),
      finishedAt: Value(timestamp ?? DateTime.now().millisecondsSinceEpoch),
    ));
    _notify(sessionId);
  }

  Future<void> reopenSession(int sessionId) async {
    await (_db.update(_db.gameSessions)
          ..where((session) => session.id.equals(sessionId)))
        .write(const GameSessionsCompanion(
      status: Value('ACTIVE'),
      finishedAt: Value(null),
    ));
    _notify(sessionId);
  }

  Future<void> updateConfig(int sessionId, Map<String, String> config) async {
    await (_db.update(_db.gameSessions)
          ..where((session) => session.id.equals(sessionId)))
        .write(
            GameSessionsCompanion(configJson: Value(MetaCodec.encode(config))));
  }

  Future<void> deleteSession(int sessionId) => deleteSessions([sessionId]);

  /// Oturumları tek transaction'da siler (geçmiş toplu silme).
  /// Çocuk kayıtlar FK cascade ile düşer. Her silinen oturum için
  /// paylaşım aynası geri alma bildirimi gider; bulut senkronunda
  /// eşlemesi kalan kayıt tombstone olur, silme diğer cihazlara da
  /// yayılır. Silinen oturum sayısı döner.
  Future<int> deleteSessions(List<int> sessionIds) async {
    final ids = sessionIds.toSet().toList();
    if (ids.isEmpty) return 0;
    final sessions = <GameSession>[];
    // SQLite değişken sınırı: parça parça sor/sil.
    for (var i = 0; i < ids.length; i += 400) {
      final chunk = ids.sublist(i, i + 400 > ids.length ? ids.length : i + 400);
      sessions.addAll(await (_db.select(_db.gameSessions)
            ..where((row) => row.id.isIn(chunk)))
          .get());
    }
    if (sessions.isEmpty) return 0;
    final foundIds = [for (final s in sessions) s.id];
    await _db.transaction(() async {
      for (var i = 0; i < foundIds.length; i += 400) {
        final chunk = foundIds.sublist(
            i, i + 400 > foundIds.length ? foundIds.length : i + 400);
        await (_db.delete(_db.gameSessions)
              ..where((session) => session.id.isIn(chunk)))
            .go();
      }
    });
    for (final session in sessions) {
      onSessionChanged?.call(session.id,
          deleted: true,
          sharingEnabled: session.sharingEnabled,
          sharedOwnerUid: session.sharedOwnerUid);
    }
    return sessions.length;
  }

  Future<SessionSnapshot?> loadSnapshot(int sessionId) async {
    final session = await (_db.select(_db.gameSessions)
          ..where((row) => row.id.equals(sessionId)))
        .getSingleOrNull();
    if (session == null) return null;

    final members = await (_db.select(_db.sessionPlayers)
          ..where((row) => row.sessionId.equals(sessionId))
          ..orderBy([(row) => OrderingTerm.asc(row.seatOrder)]))
        .get();
    final memberPlayerIds = members.map((m) => m.playerId).toList();
    final allPlayers = memberPlayerIds.isEmpty
        ? const <Player>[]
        : await (_db.select(_db.players)
              ..where((row) => row.id.isIn(memberPlayerIds)))
            .get();
    final playersById = {for (final player in allPlayers) player.id: player};
    final players = <PlayerRecord>[];
    final mapping = <int, int>{};
    for (final member in members) {
      final player = playersById[member.playerId];
      if (player == null) continue;
      players.add(PlayerRecord(
        id: player.id,
        firstName: player.firstName,
        lastName: player.lastName,
        colorIndex: player.colorIndex,
        archived: player.archived,
        linkedUid: player.linkedUid,
        linkedUsername: player.linkedUsername,
        linkedCode: player.linkedCode,
      ));
      mapping[player.id] = member.id;
    }

    final rounds = await (_db.select(_db.rounds)
          ..where((row) => row.sessionId.equals(sessionId))
          ..orderBy([(row) => OrderingTerm.asc(row.roundIndex)]))
        .get();
    final scoreEntries = await (_db.select(_db.scoreEntries).join([
      innerJoin(_db.rounds, _db.rounds.id.equalsExp(_db.scoreEntries.roundId)),
    ])
          ..where(_db.rounds.sessionId.equals(sessionId)))
        .get();
    final penaltyEntries = await (_db.select(_db.penaltyEntries).join([
      innerJoin(
          _db.rounds, _db.rounds.id.equalsExp(_db.penaltyEntries.roundId)),
    ])
          ..where(_db.rounds.sessionId.equals(sessionId)))
        .get();

    final playerIdByMember = {
      for (final entry in mapping.entries) entry.value: entry.key,
    };
    final scoresByRound = <int, Map<int, int>>{};
    for (final result in scoreEntries) {
      final score = result.readTable(_db.scoreEntries);
      final playerId = playerIdByMember[score.sessionPlayerId];
      if (playerId != null) {
        (scoresByRound[score.roundId] ??= {})[playerId] = score.points;
      }
    }
    final penaltiesByRound = <int, List<PenaltyEntry>>{};
    for (final result in penaltyEntries) {
      final penalty = result.readTable(_db.penaltyEntries);
      (penaltiesByRound[penalty.roundId] ??= []).add(penalty);
    }
    final roundSnapshots = <SessionRoundSnapshot>[];
    for (final round in rounds) {
      final scores = scoresByRound[round.id] ?? const <int, int>{};
      final penalties = penaltiesByRound[round.id] ?? const <PenaltyEntry>[];
      roundSnapshots.add(SessionRoundSnapshot(
        id: round.id,
        roundIndex: round.roundIndex,
        meta: MetaCodec.decode(round.metaJson),
        scoresByPlayerId: scores,
        penalties: penalties,
      ));
    }
    return SessionSnapshot(
      session: session,
      config: MetaCodec.decode(session.configJson),
      playersSeatOrder: players,
      sessionPlayerIdByPlayerId: mapping,
      rounds: roundSnapshots,
    );
  }

  Future<List<ActiveSessionSummary>> loadActiveSummaries(
      {int limit = 10}) async {
    final sessions = await (_db.select(_db.gameSessions)
          ..where((row) => row.status.equals('ACTIVE'))
          ..orderBy([(row) => OrderingTerm.desc(row.createdAt)])
          ..limit(limit))
        .get();
    const knownTypes = {
      'KUT',
      'KING',
      'OKEY_101',
      'OKEY_CLASSIC',
      'BATAK',
      'PISTI',
      'TAVLA',
      'CUSTOM',
    };
    final result = <ActiveSessionSummary>[];
    for (final session in sessions) {
      if (!knownTypes.contains(session.gameType)) continue;
      final snapshot = await loadSnapshot(session.id);
      if (snapshot == null) continue;
      result.add(ActiveSessionSummary(
        session: session,
        playersSeatOrder: snapshot.playersSeatOrder,
        roundCount: snapshot.scoredRoundCount,
      ));
    }
    return result;
  }

  Stream<List<ActiveSessionSummary>> watchActiveSummaries(
      {int limit = 10}) async* {
    yield await loadActiveSummaries(limit: limit);
    await for (final _ in _db.tableUpdates(TableUpdateQuery.onAllTables(
        [_db.gameSessions, _db.sessionPlayers, _db.rounds, _db.players]))) {
      yield await loadActiveSummaries(limit: limit);
    }
  }

  Stream<void> watchSessionDataChanges() => _db
      .tableUpdates(TableUpdateQuery.onAllTables([
        _db.gameSessions,
        _db.sessionPlayers,
        _db.rounds,
        _db.scoreEntries,
        _db.penaltyEntries,
        _db.players,
      ]))
      .map((_) {});

  Future<List<GameSession>> loadFinishedSessions() =>
      (_db.select(_db.gameSessions)
            ..where((row) => row.status.equals('FINISHED'))
            ..orderBy([(row) => OrderingTerm.desc(row.finishedAt)]))
          .get();

  /// Bitmiş oyun özetleri: sayfa başına sabit sayıda toplu sorgu
  /// (oturumlar, üyeler, skor toplamları, ceza toplamları, el sayıları);
  /// oyun başına snapshot yüklenmez. Sıra [loadFinishedSessions] ile
  /// aynıdır (finishedAt DESC).
  Future<List<FinishedSessionSummary>> loadFinishedSummaries(
      {int? limit, int offset = 0}) async {
    final query = _db.select(_db.gameSessions)
      ..where((row) => row.status.equals('FINISHED'))
      ..orderBy([(row) => OrderingTerm.desc(row.finishedAt)]);
    if (limit != null) query.limit(limit, offset: offset);
    final sessions = await query.get();
    if (sessions.isEmpty) return const [];
    final ids = [for (final s in sessions) s.id];

    // Eski Android SQLite'ında değişken sınırı 999; 1000+ bitmiş oyunda
    // tek IN (...) sorgusu geçmiş/istatistiği düşürür. Parça parça sor.
    final idChunks = <List<int>>[
      for (var i = 0; i < ids.length; i += 400)
        ids.sublist(i, i + 400 > ids.length ? ids.length : i + 400),
    ];
    final memberRows = <TypedResult>[];
    for (final chunk in idChunks) {
      memberRows.addAll(await (_db.select(_db.sessionPlayers).join([
        innerJoin(
            _db.players, _db.players.id.equalsExp(_db.sessionPlayers.playerId)),
      ])
            ..where(_db.sessionPlayers.sessionId.isIn(chunk))
            ..orderBy([
              OrderingTerm.asc(_db.sessionPlayers.sessionId),
              OrderingTerm.asc(_db.sessionPlayers.seatOrder),
            ]))
          .get());
    }
    final playersBySession = <int, List<PlayerRecord>>{};
    for (final row in memberRows) {
      final member = row.readTable(_db.sessionPlayers);
      final player = row.readTable(_db.players);
      (playersBySession[member.sessionId] ??= []).add(PlayerRecord(
        id: player.id,
        firstName: player.firstName,
        lastName: player.lastName,
        colorIndex: player.colorIndex,
        archived: player.archived,
        linkedUid: player.linkedUid,
        linkedUsername: player.linkedUsername,
        linkedCode: player.linkedCode,
      ));
    }

    Future<Map<int, Map<int, int>>> sums({required bool penalties}) async {
      final total =
          (penalties ? _db.penaltyEntries.points : _db.scoreEntries.points)
              .sum();
      final result = <int, Map<int, int>>{};
      for (final chunk in idChunks) {
        final JoinedSelectStatement<HasResultSet, dynamic> query;
        if (penalties) {
          query = _db.selectOnly(_db.penaltyEntries).join([
            innerJoin(_db.rounds,
                _db.rounds.id.equalsExp(_db.penaltyEntries.roundId)),
            innerJoin(
                _db.sessionPlayers,
                _db.sessionPlayers.id
                    .equalsExp(_db.penaltyEntries.sessionPlayerId)),
          ]);
        } else {
          query = _db.selectOnly(_db.scoreEntries).join([
            innerJoin(
                _db.rounds, _db.rounds.id.equalsExp(_db.scoreEntries.roundId)),
            innerJoin(
                _db.sessionPlayers,
                _db.sessionPlayers.id
                    .equalsExp(_db.scoreEntries.sessionPlayerId)),
          ]);
        }
        final rows = await (query
              ..addColumns(
                  [_db.rounds.sessionId, _db.sessionPlayers.playerId, total])
              ..where(_db.rounds.sessionId.isIn(chunk))
              ..groupBy([_db.rounds.sessionId, _db.sessionPlayers.playerId]))
            .get();
        for (final row in rows) {
          final sessionId = row.read(_db.rounds.sessionId)!;
          final playerId = row.read(_db.sessionPlayers.playerId)!;
          (result[sessionId] ??= {})[playerId] = row.read(total) ?? 0;
        }
      }
      return result;
    }

    final scoreSums = await sums(penalties: false);
    final penaltySums = await sums(penalties: true);

    final roundCountExpr = _db.rounds.id.count();
    final roundCounts = <int, int>{};
    for (final chunk in idChunks) {
      final roundRows = await (_db.selectOnly(_db.rounds)
            ..addColumns([_db.rounds.sessionId, roundCountExpr])
            ..where(_db.rounds.sessionId.isIn(chunk))
            ..groupBy([_db.rounds.sessionId]))
          .get();
      for (final row in roundRows) {
        roundCounts[row.read(_db.rounds.sessionId)!] =
            row.read(roundCountExpr) ?? 0;
      }
    }

    return [
      for (final session in sessions)
        FinishedSessionSummary(
          session: session,
          playersSeatOrder: playersBySession[session.id] ?? const [],
          totalsByPlayerId: {
            for (final player
                in playersBySession[session.id] ?? const <PlayerRecord>[])
              player.id: (scoreSums[session.id]?[player.id] ?? 0) +
                  (penaltySums[session.id]?[player.id] ?? 0),
          },
          roundCount: roundCounts[session.id] ?? 0,
        ),
    ];
  }

  Future<List<AuditLog>> auditLogsForSession(int sessionId) =>
      (_db.select(_db.auditLogs)
            ..where((row) => row.sessionId.equals(sessionId))
            ..orderBy([
              (row) => OrderingTerm.asc(row.createdAt),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .get();

  Future<int?> undoLatestScoredRound(int sessionId,
      {int? expectedRoundIndex}) async {
    final result = await _db.transaction(() async {
      final snapshot = await loadSnapshot(sessionId);
      if (snapshot == null) return null;
      final candidates = snapshot.rounds.where((round) =>
          round.scoresByPlayerId.isNotEmpty || round.meta['kingMade'] == '1');
      if (candidates.isEmpty) return null;
      final round =
          candidates.reduce((a, b) => a.roundIndex > b.roundIndex ? a : b);
      if (expectedRoundIndex != null &&
          round.roundIndex != expectedRoundIndex) {
        return null;
      }
      await (_db.delete(_db.rounds)..where((row) => row.id.equals(round.id)))
          .go();
      if (snapshot.session.status == 'FINISHED') {
        await reopenSession(sessionId);
      }
      if (snapshot.config.containsKey('kingMadeWinnerId')) {
        final config = Map<String, String>.from(snapshot.config)
          ..remove('kingMadeWinnerId');
        await updateConfig(sessionId, config);
      }
      return round.roundIndex;
    });
    if (result != null) _notify(sessionId);
    return result;
  }

  /// Küt undo keeps the round and work penalties for entering the same deal
  /// again. Only that round's scores and speaker bonus are removed.
  Future<int?> undoLatestKutRound(int sessionId,
      {int? expectedRoundIndex}) async {
    final result = await _db.transaction(() async {
      final snapshot = await loadSnapshot(sessionId);
      if (snapshot == null || snapshot.session.gameType != 'KUT') return null;
      final candidates =
          snapshot.rounds.where((round) => round.scoresByPlayerId.isNotEmpty);
      if (candidates.isEmpty) return null;
      final round =
          candidates.reduce((a, b) => a.roundIndex > b.roundIndex ? a : b);
      if (expectedRoundIndex != null &&
          round.roundIndex != expectedRoundIndex) {
        return null;
      }
      await (_db.delete(_db.scoreEntries)
            ..where((row) => row.roundId.equals(round.id)))
          .go();
      await (_db.delete(_db.penaltyEntries)
            ..where((row) =>
                row.roundId.equals(round.id) &
                row.typeKey.equals('speaker_bonus')))
          .go();
      if (snapshot.session.status == 'FINISHED') {
        await reopenSession(sessionId);
      }
      return round.roundIndex;
    });
    if (result != null) _notify(sessionId);
    return result;
  }

  Future<void> updateRoundScores({
    required int sessionId,
    required int roundId,
    required int roundIndex,
    required Map<int, int> sessionPlayerIdByPlayerId,
    required Map<int, int> newScoresByPlayerId,
    int? timestamp,
  }) async {
    final now = timestamp ?? DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final oldEntries = await (_db.select(_db.scoreEntries)
            ..where((row) => row.roundId.equals(roundId)))
          .get();
      final oldByMemberId = {
        for (final score in oldEntries) score.sessionPlayerId: score.points,
      };
      for (final entry in newScoresByPlayerId.entries) {
        final memberId = sessionPlayerIdByPlayerId[entry.key];
        if (memberId == null) continue;
        await (_db.delete(_db.scoreEntries)
              ..where((row) =>
                  row.roundId.equals(roundId) &
                  row.sessionPlayerId.equals(memberId)))
            .go();
        await _db.into(_db.scoreEntries).insert(ScoreEntriesCompanion.insert(
              roundId: roundId,
              sessionPlayerId: memberId,
              points: entry.value,
              createdAt: now,
              updatedAt: now,
            ));
        final oldPoints = oldByMemberId[memberId] ?? 0;
        if (oldPoints != entry.value) {
          await _db.into(_db.auditLogs).insert(AuditLogsCompanion.insert(
                sessionId: sessionId,
                roundIndex: roundIndex,
                playerId: entry.key,
                field: 'score',
                oldPoints: oldPoints,
                newPoints: entry.value,
                createdAt: now,
              ));
        }
      }
    });
    _notify(sessionId);
  }

  Future<(int sessionId, Map<int, int> sessionPlayerIdByPlayerId)?> rematch(
    int sessionId, {
    int? createdAt,
  }) async {
    final snapshot = await loadSnapshot(sessionId);
    if (snapshot == null) return null;
    final config = Map<String, String>.from(snapshot.config)
      ..remove('kingMadeWinnerId');
    return createSession(
      gameType: snapshot.session.gameType,
      playersSeatOrder: snapshot.playersSeatOrder,
      config: config,
      sharingEnabled: snapshot.session.sharingEnabled,
      sharedOwnerUid: snapshot.session.sharedOwnerUid,
      createdAt: createdAt,
    );
  }
}
