import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import 'sync_gateway.dart';
import 'sync_models.dart';

/// Senkron çekirdeği (şartname v2 §3): Drift ana kaynak, Firestore ayna.
/// Hesapsız kullanıcıda hiç çalışmaz; çağıran taraf uid kontrolü yapar.
class SyncEngine {
  SyncEngine(this._db, this._gateway, {required this.deviceId});

  final AppDatabase _db;
  final SyncGateway _gateway;
  final String deviceId;

  int _now() => DateTime.now().millisecondsSinceEpoch;

  Future<Map<String, SyncMapData>> _mapBySyncId() async {
    final rows = await _db.select(_db.syncMap).get();
    return {for (final r in rows) r.syncId: r};
  }

  /// Yerel kaydın bulut kimliği; yoksa üretip eşlemeye yazar (§3.2).
  /// K2 paylaşım aynası oturum kimliğini buradan alır.
  Future<String> ensureSyncId(String entityType, int localId) =>
      _syncIdFor(entityType, localId, _now());

  /// Var olan eşleme; yoksa null (üretmez).
  Future<String?> syncIdOf(String entityType, int localId) async {
    final row = await (_db.select(_db.syncMap)
          ..where((m) =>
              m.entityType.equals(entityType) & m.localId.equals(localId)))
        .getSingleOrNull();
    return row?.syncId;
  }

  Future<String> _syncIdFor(
      String entityType, int localId, int updatedAt) async {
    final existing = await (_db.select(_db.syncMap)
          ..where((m) =>
              m.entityType.equals(entityType) & m.localId.equals(localId)))
        .getSingleOrNull();
    if (existing != null) return existing.syncId;
    final syncId = newSyncId();
    await _db.into(_db.syncMap).insert(SyncMapCompanion.insert(
          syncId: syncId,
          entityType: entityType,
          localId: localId,
          updatedAt: Value(updatedAt),
        ));
    return syncId;
  }

  /// Yerel verinin tamamını senkron kayıtlarına çevirir; eski kayıtlara
  /// ilk senkronda UUID atanır (§3.2).
  String _hashOf(Map<String, Object?> data) {
    // Kararlı içerik özeti (FNV-1a); yerel düzenleme tespiti için.
    final text = jsonEncode(data);
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16);
  }

  Future<List<SyncRecord>> snapshotLocal() async {
    final records = await _snapshotLocalRaw();
    final map = await _mapBySyncId();
    final now = _now();
    final liveIds = records.map((r) => r.syncId).toSet();
    final result = <SyncRecord>[];
    for (final record in records) {
      final known = map[record.syncId];
      final hash = _hashOf(record.data);
      final changed = known?.contentHash != null && known!.contentHash != hash;
      result.add(record.copyWith(
        updatedAt: changed
            ? now
            : (known != null && known.updatedAt > record.updatedAt
                ? known.updatedAt
                : record.updatedAt),
      ));
    }
    // Silmeler: eşlemesi olup yerelde kalmayan kayıt tombstone olur
    // (el hariç: üst oturum kimliği eşlemede tutulmaz).
    for (final entry in map.values) {
      if (entry.deleted || entry.localId == 0) continue;
      if (liveIds.contains(entry.syncId)) continue;
      if (!const {
        SyncEntity.player,
        SyncEntity.customGame,
        SyncEntity.customSeries,
        SyncEntity.session,
      }.contains(entry.entityType)) {
        continue;
      }
      result.add(SyncRecord(
        syncId: entry.syncId,
        entityType: entry.entityType,
        data: const {},
        updatedAt: now,
        deviceId: deviceId,
        deleted: true,
      ));
    }
    return result;
  }

  Future<List<SyncRecord>> _snapshotLocalRaw() async {
    final records = <SyncRecord>[];
    final players = await _db.select(_db.players).get();
    final playerSync = <int, String>{};
    for (final p in players) {
      final syncId = await _syncIdFor(SyncEntity.player, p.id, p.createdAt);
      playerSync[p.id] = syncId;
      records.add(SyncRecord(
        syncId: syncId,
        entityType: SyncEntity.player,
        updatedAt: p.createdAt,
        deviceId: deviceId,
        data: {
          'firstName': p.firstName,
          'lastName': p.lastName,
          'colorIndex': p.colorIndex,
          'createdAt': p.createdAt,
          'archived': p.archived,
          'linkedUid': p.linkedUid,
          'linkedUsername': p.linkedUsername,
          'linkedCode': p.linkedCode,
        },
      ));
    }
    for (final g in await _db.select(_db.customGames).get()) {
      records.add(SyncRecord(
        syncId: await _syncIdFor(SyncEntity.customGame, g.id, g.createdAt),
        entityType: SyncEntity.customGame,
        updatedAt: g.createdAt,
        deviceId: deviceId,
        data: {
          'name': g.name,
          'configJson': g.configJson,
          'createdAt': g.createdAt
        },
      ));
    }
    for (final s in await _db.select(_db.customSeries).get()) {
      records.add(SyncRecord(
        syncId: await _syncIdFor(SyncEntity.customSeries, s.id, s.createdAt),
        entityType: SyncEntity.customSeries,
        updatedAt: s.createdAt,
        deviceId: deviceId,
        data: {
          'name': s.name,
          'taskKeysJson': s.taskKeysJson,
          'createdAt': s.createdAt
        },
      ));
    }
    for (final session in await _db.select(_db.gameSessions).get()) {
      final sessionSyncId =
          await _syncIdFor(SyncEntity.session, session.id, session.createdAt);
      final seats = await (_db.select(_db.sessionPlayers)
            ..where((sp) => sp.sessionId.equals(session.id))
            ..orderBy([(sp) => OrderingTerm(expression: sp.seatOrder)]))
          .get();
      records.add(SyncRecord(
        syncId: sessionSyncId,
        entityType: SyncEntity.session,
        updatedAt: session.finishedAt ?? session.createdAt,
        deviceId: deviceId,
        data: {
          'gameType': session.gameType,
          'configJson': session.configJson,
          'status': session.status,
          'createdAt': session.createdAt,
          'finishedAt': session.finishedAt,
          'sharingEnabled': session.sharingEnabled,
          'sharedOwnerUid': session.sharedOwnerUid,
          'participants': [
            for (final seat in seats)
              {
                'playerSyncId': playerSync[seat.playerId],
                'seatOrder': seat.seatOrder,
                'teamIndex': seat.teamIndex,
              },
          ],
        },
      ));
      final rounds = await (_db.select(_db.rounds)
            ..where((r) => r.sessionId.equals(session.id)))
          .get();
      for (final round in rounds) {
        final scores = await (_db.select(_db.scoreEntries)
              ..where((e) => e.roundId.equals(round.id)))
            .get();
        final penalties = await (_db.select(_db.penaltyEntries)
              ..where((e) => e.roundId.equals(round.id)))
            .get();
        String? playerOf(int sessionPlayerId) {
          final seat = seats.where((s) => s.id == sessionPlayerId).firstOrNull;
          return seat == null ? null : playerSync[seat.playerId];
        }

        records.add(SyncRecord(
          syncId: await _syncIdFor(SyncEntity.round, round.id, round.createdAt),
          entityType: SyncEntity.round,
          updatedAt: round.createdAt,
          deviceId: deviceId,
          data: {
            'sessionSyncId': sessionSyncId,
            'roundIndex': round.roundIndex,
            'metaJson': round.metaJson,
            'note': round.note,
            'createdAt': round.createdAt,
            'scores': [
              for (final e in scores)
                {
                  'playerSyncId': playerOf(e.sessionPlayerId),
                  'points': e.points,
                  'breakdownJson': e.breakdownJson,
                  'createdAt': e.createdAt,
                  'updatedAt': e.updatedAt,
                },
            ],
            'penalties': [
              for (final e in penalties)
                {
                  'playerSyncId': playerOf(e.sessionPlayerId),
                  'typeKey': e.typeKey,
                  'label': e.label,
                  'points': e.points,
                  'createdAt': e.createdAt,
                },
            ],
          },
        ));
      }
    }
    return records;
  }

  /// Kayıtları outbox'a yazar (§3.6); gönderim [flushOutbox] ile olur.
  Future<void> enqueue(List<SyncRecord> records, {String? ownerUid}) async {
    // Aynı kaydın bekleyen kopyası yenisiyle değişir (kuyruk şişmez).
    for (final r in records) {
      await (_db.delete(_db.syncOutbox)
            ..where((o) =>
                o.syncId.equals(r.syncId) & o.entityType.equals(r.entityType)))
          .go();
    }
    await _db.batch((batch) {
      for (final r in records) {
        batch.insert(
          _db.syncOutbox,
          SyncOutboxCompanion.insert(
            syncId: r.syncId,
            entityType: r.entityType,
            payloadJson: r.encode(),
            createdAt: _now(),
            ownerUid: Value(ownerUid),
          ),
        );
      }
    });
  }

  Future<int> pendingCount() async {
    final count = _db.syncOutbox.id.count();
    final row =
        await (_db.selectOnly(_db.syncOutbox)..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  /// Kuyruğu sırayla gönderir; hata olursa kayıtlar kuyrukta kalır,
  /// deneme sayısı artar (üstel geri çekilme çağıran tarafta, §3.6).
  Future<void> _markPushed(List<SyncRecord> records) async {
    for (final r in records) {
      if (const {
        SyncEntity.sharedSession,
        SyncEntity.sharedRound,
        SyncEntity.tag,
      }.contains(r.entityType)) {
        continue;
      }
      final existing = await (_db.select(_db.syncMap)
            ..where((m) => m.syncId.equals(r.syncId)))
          .getSingleOrNull();
      if (existing == null) continue;
      await (_db.update(_db.syncMap)..where((m) => m.syncId.equals(r.syncId)))
          .write(SyncMapCompanion(
        updatedAt: Value(r.updatedAt),
        deleted: Value(r.deleted),
        contentHash: Value(r.deleted ? null : _hashOf(r.data)),
      ));
    }
  }

  Future<int> flushOutbox(String uid) async {
    final allRows = await (_db.select(_db.syncOutbox)
          ..orderBy([(o) => OrderingTerm(expression: o.id)]))
        .get();
    // Başka hesabın kuyruğu bu uid altında gönderilmez.
    final rows =
        allRows.where((o) => o.ownerUid == null || o.ownerUid == uid).toList();
    if (rows.isEmpty) return 0;
    final records = rows.map((r) => SyncRecord.decode(r.payloadJson)).toList();
    try {
      await _gateway.push(uid, records);
    } catch (e) {
      // Batch tek kayıt yüzünden reddedildiyse (örn. engellenen etiket,
      // kuralla reddedilen ayna) kuyruk zehirlenmesin: tek tek dene,
      // kalıcı reddedilen (permission-denied) kaydı düşür, geçici
      // hatada kaydı kuyrukta bırak.
      if (!'$e'.contains('permission-denied')) {
        await _db.batch((batch) {
          for (final row in rows) {
            batch.update(
              _db.syncOutbox,
              SyncOutboxCompanion(attempts: Value(row.attempts + 1)),
              where: (o) => o.id.equals(row.id),
            );
          }
        });
        rethrow;
      }
      var sent = 0;
      Object? lastError;
      for (var i = 0; i < rows.length; i++) {
        try {
          await _gateway.push(uid, [records[i]]);
          await _markPushed([records[i]]);
          sent++;
          await (_db.delete(_db.syncOutbox)
                ..where((o) => o.id.equals(rows[i].id)))
              .go();
        } catch (singleError) {
          if ('$singleError'.contains('permission-denied')) {
            // Kalıcı ret: kayıt düşürülür, kuyruk ilerler.
            await (_db.delete(_db.syncOutbox)
                  ..where((o) => o.id.equals(rows[i].id)))
                .go();
          } else {
            lastError = singleError;
            await (_db.update(_db.syncOutbox)
                  ..where((o) => o.id.equals(rows[i].id)))
                .write(
                    SyncOutboxCompanion(attempts: Value(rows[i].attempts + 1)));
          }
        }
      }
      if (lastError != null) throw lastError;
      return sent;
    }
    await _markPushed(records);
    await (_db.delete(_db.syncOutbox)
          ..where((o) => o.id.isIn(rows.map((r) => r.id).toList())))
        .go();
    return records.length;
  }

  /// Buluttan çeker, son-yazan-kazanır ile uygular (§3.4). Uygulanan
  /// kayıt sayısını döner. Tombstone yerel kaydı arşivler/siler.
  Future<int> pullAndApply(String uid) async {
    final remote = await _gateway.pullAll(uid);
    return applyRemote(remote);
  }

  Future<int> applyRemote(List<SyncRecord> remote) async {
    final map = await _mapBySyncId();
    var applied = 0;
    // Önce oyuncular/tanımlar, sonra oturumlar, en son eller (FK sırası).
    const order = [
      SyncEntity.player,
      SyncEntity.customGame,
      SyncEntity.customSeries,
      SyncEntity.session,
      SyncEntity.round,
    ];
    final sorted = [...remote]..sort((a, b) =>
        order.indexOf(a.entityType).compareTo(order.indexOf(b.entityType)));
    for (final record in sorted) {
      final local = map[record.syncId];
      if (local != null &&
          !shouldApplyRemote(
              localUpdatedAt: local.updatedAt, incoming: record)) {
        continue;
      }
      try {
        await _applyOne(record, local?.localId);
        applied++;
      } catch (_) {
        // Bozuk kayıt karantinaya: senkronun tamamı kilitlenmez.
        continue;
      }
    }
    return applied;
  }

  Future<void> _remember(SyncRecord r, int localId) async {
    await _db.into(_db.syncMap).insertOnConflictUpdate(SyncMapCompanion.insert(
          syncId: r.syncId,
          entityType: r.entityType,
          localId: localId,
          updatedAt: Value(r.updatedAt),
          deleted: Value(r.deleted),
          contentHash: Value(r.deleted ? null : _hashOf(r.data)),
        ));
  }

  Future<void> _applyOne(SyncRecord r, int? localId) async {
    final d = r.data;
    switch (r.entityType) {
      case SyncEntity.player:
        if (r.deleted) {
          if (localId != null) await _db.playerDao.archive(localId);
          await _remember(r, localId ?? 0);
          return;
        }
        final companion = PlayersCompanion(
          firstName: Value(d['firstName']! as String),
          lastName: Value(d['lastName'] as String? ?? ''),
          colorIndex: Value((d['colorIndex'] as num?)?.toInt() ?? 0),
          createdAt: Value((d['createdAt'] as num?)?.toInt() ?? r.updatedAt),
          archived: Value(d['archived'] as bool? ?? false),
          linkedUid: Value(d['linkedUid'] as String?),
          linkedUsername: Value(d['linkedUsername'] as String?),
          linkedCode: Value(d['linkedCode'] as String?),
        );
        final id = localId ?? await _db.into(_db.players).insert(companion);
        if (localId != null) {
          await (_db.update(_db.players)..where((p) => p.id.equals(localId)))
              .write(companion);
        }
        await _remember(r, id);
      case SyncEntity.customGame:
        if (r.deleted) {
          if (localId != null) {
            await (_db.delete(_db.customGames)
                  ..where((g) => g.id.equals(localId)))
                .go();
          }
          await _remember(r, localId ?? 0);
          return;
        }
        final companion = CustomGamesCompanion(
          name: Value(d['name']! as String),
          configJson: Value(d['configJson']! as String),
          createdAt: Value((d['createdAt'] as num?)?.toInt() ?? r.updatedAt),
        );
        final id = localId ?? await _db.into(_db.customGames).insert(companion);
        if (localId != null) {
          await (_db.update(_db.customGames)
                ..where((g) => g.id.equals(localId)))
              .write(companion);
        }
        await _remember(r, id);
      case SyncEntity.customSeries:
        if (r.deleted) {
          if (localId != null) {
            await (_db.delete(_db.customSeries)
                  ..where((g) => g.id.equals(localId)))
                .go();
          }
          await _remember(r, localId ?? 0);
          return;
        }
        final companion = CustomSeriesCompanion(
          name: Value(d['name']! as String),
          taskKeysJson: Value(d['taskKeysJson']! as String),
          createdAt: Value((d['createdAt'] as num?)?.toInt() ?? r.updatedAt),
        );
        final id =
            localId ?? await _db.into(_db.customSeries).insert(companion);
        if (localId != null) {
          await (_db.update(_db.customSeries)
                ..where((g) => g.id.equals(localId)))
              .write(companion);
        }
        await _remember(r, id);
      case SyncEntity.session:
        if (r.deleted) {
          if (localId != null) {
            await (_db.delete(_db.gameSessions)
                  ..where((s) => s.id.equals(localId)))
                .go();
          }
          await _remember(r, localId ?? 0);
          return;
        }
        final companion = GameSessionsCompanion(
          gameType: Value(d['gameType']! as String),
          configJson: Value(d['configJson'] as String? ?? '{}'),
          status: Value(d['status'] as String? ?? 'ACTIVE'),
          createdAt: Value((d['createdAt'] as num?)?.toInt() ?? r.updatedAt),
          finishedAt: Value((d['finishedAt'] as num?)?.toInt()),
          sharingEnabled: Value(d['sharingEnabled'] as bool? ?? false),
          sharedOwnerUid: Value(d['sharedOwnerUid'] as String?),
        );
        final id =
            localId ?? await _db.into(_db.gameSessions).insert(companion);
        if (localId != null) {
          await (_db.update(_db.gameSessions)
                ..where((s) => s.id.equals(localId)))
              .write(companion);
        }
        // Katılımcılar kurulur; mevcut oturumda eksik koltuk eklenir
        // (var olan koltuk/skor silinmez).
        {
          final map = await _mapBySyncId();
          for (final raw in (d['participants'] as List? ?? const [])) {
            final seat = Map<String, Object?>.from(raw as Map);
            final playerLocal = map[seat['playerSyncId']]?.localId;
            if (playerLocal == null || playerLocal == 0) continue;
            await _db.into(_db.sessionPlayers).insert(
                  SessionPlayersCompanion.insert(
                    sessionId: id,
                    playerId: playerLocal,
                    seatOrder: (seat['seatOrder'] as num).toInt(),
                    teamIndex: Value((seat['teamIndex'] as num?)?.toInt()),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }
        }
        await _remember(r, id);
      case SyncEntity.round:
        final map = await _mapBySyncId();
        final sessionLocal = map[d['sessionSyncId']]?.localId;
        if (sessionLocal == null || sessionLocal == 0) return;
        if (r.deleted) {
          if (localId != null) {
            await (_db.delete(_db.rounds)..where((x) => x.id.equals(localId)))
                .go();
          }
          await _remember(r, localId ?? 0);
          return;
        }
        if (localId != null) {
          // El düzeltmesi uygulanır: meta/not + skor/cezalar yenilenir.
          await (_db.update(_db.rounds)..where((x) => x.id.equals(localId)))
              .write(RoundsCompanion(
            metaJson: Value(d['metaJson'] as String? ?? '{}'),
            note: Value(d['note'] as String?),
          ));
          await (_db.delete(_db.scoreEntries)
                ..where((e) => e.roundId.equals(localId)))
              .go();
          await (_db.delete(_db.penaltyEntries)
                ..where((e) => e.roundId.equals(localId)))
              .go();
          final seats = await (_db.select(_db.sessionPlayers)
                ..where((sp) => sp.sessionId.equals(sessionLocal)))
              .get();
          int? seatOfEdit(Object? playerSyncId) {
            final playerLocal = map[playerSyncId]?.localId;
            return seats
                .where((seat) => seat.playerId == playerLocal)
                .firstOrNull
                ?.id;
          }

          for (final raw in (d['scores'] as List? ?? const [])) {
            final e = Map<String, Object?>.from(raw as Map);
            final seatId = seatOfEdit(e['playerSyncId']);
            if (seatId == null) continue;
            await _db.into(_db.scoreEntries).insert(
                  ScoreEntriesCompanion.insert(
                    roundId: localId,
                    sessionPlayerId: seatId,
                    points: (e['points'] as num).toInt(),
                    breakdownJson: Value(e['breakdownJson'] as String? ?? '{}'),
                    createdAt: (e['createdAt'] as num?)?.toInt() ?? r.updatedAt,
                    updatedAt: (e['updatedAt'] as num?)?.toInt() ?? r.updatedAt,
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }
          for (final raw in (d['penalties'] as List? ?? const [])) {
            final e = Map<String, Object?>.from(raw as Map);
            final seatId = seatOfEdit(e['playerSyncId']);
            if (seatId == null) continue;
            await _db.into(_db.penaltyEntries).insert(
                  PenaltyEntriesCompanion.insert(
                    roundId: localId,
                    sessionPlayerId: seatId,
                    typeKey: e['typeKey']! as String,
                    label: e['label']! as String,
                    points: (e['points'] as num).toInt(),
                    createdAt: (e['createdAt'] as num?)?.toInt() ?? r.updatedAt,
                  ),
                );
          }
          await _remember(r, localId);
          return;
        }
        final roundId = await _db.into(_db.rounds).insert(
              RoundsCompanion.insert(
                sessionId: sessionLocal,
                roundIndex: (d['roundIndex'] as num).toInt(),
                metaJson: Value(d['metaJson'] as String? ?? '{}'),
                note: Value(d['note'] as String?),
                createdAt: (d['createdAt'] as num?)?.toInt() ?? r.updatedAt,
              ),
              mode: InsertMode.insertOrIgnore,
            );
        if (roundId == 0) {
          await _remember(r, 0);
          return;
        }
        final seats = await (_db.select(_db.sessionPlayers)
              ..where((sp) => sp.sessionId.equals(sessionLocal)))
            .get();
        int? seatOf(Object? playerSyncId) {
          final playerLocal = map[playerSyncId]?.localId;
          return seats.where((s) => s.playerId == playerLocal).firstOrNull?.id;
        }

        for (final raw in (d['scores'] as List? ?? const [])) {
          final e = Map<String, Object?>.from(raw as Map);
          final seatId = seatOf(e['playerSyncId']);
          if (seatId == null) continue;
          await _db.into(_db.scoreEntries).insert(
                ScoreEntriesCompanion.insert(
                  roundId: roundId,
                  sessionPlayerId: seatId,
                  points: (e['points'] as num).toInt(),
                  breakdownJson: Value(e['breakdownJson'] as String? ?? '{}'),
                  createdAt: (e['createdAt'] as num?)?.toInt() ?? r.updatedAt,
                  updatedAt: (e['updatedAt'] as num?)?.toInt() ?? r.updatedAt,
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
        for (final raw in (d['penalties'] as List? ?? const [])) {
          final e = Map<String, Object?>.from(raw as Map);
          final seatId = seatOf(e['playerSyncId']);
          if (seatId == null) continue;
          await _db.into(_db.penaltyEntries).insert(
                PenaltyEntriesCompanion.insert(
                  roundId: roundId,
                  sessionPlayerId: seatId,
                  typeKey: e['typeKey']! as String,
                  label: e['label']! as String,
                  points: (e['points'] as num).toInt(),
                  createdAt: (e['createdAt'] as num?)?.toInt() ?? r.updatedAt,
                ),
              );
        }
        await _remember(r, roundId);
    }
  }

  /// Yerelde senkronlanabilir kayıt var mı (§3.5 durum tespiti).
  Future<({int players, int sessions})> localCounts() async {
    final players = await _db.select(_db.players).get();
    final sessions = await _db.select(_db.gameSessions).get();
    return (players: players.length, sessions: sessions.length);
  }

  /// İlk giriş durumu: yerel/bulut doluluğu (§3.5).
  Future<FirstSyncAssessment> assessFirstSync(String uid) async {
    final local = await localCounts();
    final remote = await _gateway.pullAll(uid);
    final live = remote.where((r) => !r.deleted).toList();
    final cloudPlayers =
        live.where((r) => r.entityType == SyncEntity.player).length;
    final cloudSessions =
        live.where((r) => r.entityType == SyncEntity.session).length;
    final localFull = local.players > 0 || local.sessions > 0;
    final cloudFull = cloudPlayers > 0 || cloudSessions > 0;
    return FirstSyncAssessment(
      situation: switch ((localFull, cloudFull)) {
        (false, false) => FirstSyncSituation.bothEmpty,
        (true, false) => FirstSyncSituation.localOnly,
        (false, true) => FirstSyncSituation.cloudOnly,
        (true, true) => FirstSyncSituation.bothFull,
      },
      localPlayers: local.players,
      localSessions: local.sessions,
      cloudPlayers: cloudPlayers,
      cloudSessions: cloudSessions,
    );
  }

  /// "Bulutu indir" yolu (§3.5): yerel veri silinmeden önce çağıran
  /// otomatik yedek alır; burada yerel tablolar temizlenip bulut uygulanır.
  Future<int> replaceLocalWithCloud(String uid) async {
    final remote = await _gateway.pullAll(uid);
    await _db.transaction(() async {
      await _db.delete(_db.penaltyEntries).go();
      await _db.delete(_db.scoreEntries).go();
      await _db.delete(_db.rounds).go();
      await _db.delete(_db.sessionPlayers).go();
      await _db.delete(_db.auditLogs).go();
      await _db.delete(_db.gameSessions).go();
      await _db.delete(_db.players).go();
      await _db.delete(_db.customGames).go();
      await _db.delete(_db.customSeries).go();
      await _db.delete(_db.syncMap).go();
      await _db.delete(_db.syncOutbox).go();
    });
    return applyRemote(remote);
  }

  /// "Yereli yükle" yolu (§3.5): yerel kayıtlar buluta yazılır, yalnız
  /// bulutta olanlar tombstone ile silinir (sessiz kayıp yok, onaylı yol).
  Future<void> replaceCloudWithLocal(String uid) async {
    final local = await snapshotLocal();
    final localIds = local.map((r) => r.syncId).toSet();
    final remote = await _gateway.pullAll(uid);
    final now = _now();
    final tombstones = [
      for (final r in remote)
        if (!r.deleted && !localIds.contains(r.syncId))
          r.copyWith(updatedAt: now, deleted: true),
    ];
    await _gateway.push(uid, [
      for (final r in local) r.copyWith(updatedAt: now),
      ...tombstones,
    ]);
  }

  /// Tam senkron: yerel anlık görüntüyü kuyruğa al, gönder, bulutu çekip
  /// uygula. Hata fırlatır; kuyruk korunur.
  Future<({int pushed, int pulled})> syncNow(String uid) async {
    // Önce çek-uygula (uzak düzenleme yerel eski kopyayla ezilmez),
    // sonra yerel görüntüyü gönder.
    final pulled = await pullAndApply(uid);
    await enqueue(await snapshotLocal(), ownerUid: uid);
    final pushed = await flushOutbox(uid);
    return (pushed: pushed, pulled: pulled);
  }
}

/// Outbox payload'ının JSON olduğunu doğrular (test/kurtarma).
bool isValidOutboxPayload(String payload) {
  try {
    SyncRecord.decode(payload);
    return true;
  } on FormatException {
    return false;
  } on TypeError {
    return false;
  }
}

String encodeSyncData(Map<String, Object?> data) => jsonEncode(data);
