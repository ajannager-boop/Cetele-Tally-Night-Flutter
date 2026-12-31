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

  /// Tek oturumun senkron kaydı (snapshot ile birebir aynı biçim).
  /// Paylaşım tazelenirken ayna ile birlikte kuyruğa girer:
  /// sharingEnabled/sharedOwnerUid buluta hemen ve taze damgayla
  /// gider; başka cihazın bayat sharingEnabled=false kaydı
  /// son-yazan-kazanırda aynayı tombstone'a çeviremez.
  Future<SyncRecord?> sessionRecordFor(int sessionId,
      {required int updatedAt}) async {
    final session = await (_db.select(_db.gameSessions)
          ..where((s) => s.id.equals(sessionId)))
        .getSingleOrNull();
    if (session == null) return null;
    final sessionSyncId =
        await _syncIdFor(SyncEntity.session, session.id, session.createdAt);
    final seats = await (_db.select(_db.sessionPlayers)
          ..where((sp) => sp.sessionId.equals(session.id))
          ..orderBy([(sp) => OrderingTerm(expression: sp.seatOrder)]))
        .get();
    final playerSync = <int, String>{};
    for (final seat in seats) {
      final player = await (_db.select(_db.players)
            ..where((p) => p.id.equals(seat.playerId)))
          .getSingleOrNull();
      if (player != null) {
        playerSync[player.id] =
            await _syncIdFor(SyncEntity.player, player.id, player.createdAt);
      }
    }
    return SyncRecord(
      syncId: sessionSyncId,
      entityType: SyncEntity.session,
      updatedAt: updatedAt,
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
    );
  }

  Future<String> _syncIdFor(
      String entityType, int localId, int updatedAt) async {
    final existing = await (_db.select(_db.syncMap)
          ..where((m) =>
              m.entityType.equals(entityType) & m.localId.equals(localId)))
        .getSingleOrNull();
    if (existing != null) return existing.syncId;
    final syncId = newSyncId();
    try {
      await _db.into(_db.syncMap).insert(SyncMapCompanion.insert(
            syncId: syncId,
            entityType: entityType,
            localId: localId,
            updatedAt: Value(updatedAt),
          ));
      return syncId;
    } catch (_) {
      // Eşzamanlı üretim benzersiz indekse takıldı: kazananı oku.
      final winner = await (_db.select(_db.syncMap)
            ..where((m) =>
                m.entityType.equals(entityType) & m.localId.equals(localId)))
          .getSingleOrNull();
      if (winner != null) return winner.syncId;
      rethrow;
    }
  }

  /// Yerel verinin tamamını senkron kayıtlarına çevirir; eski kayıtlara
  /// ilk senkronda UUID atanır (§3.2).
  String _hashOf(Map<String, Object?> data) {
    // Kararlı içerik özeti (FNV-1a); yerel düzenleme tespiti için.
    // Anahtar sırası kanonik: Firestore map sırası kurulum sırasından
    // farklı olabilir, sıra farkı "değişti" sanılmamalı.
    final text = jsonEncode(_canonical(data));
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16);
  }

  static Object? _canonical(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((k) => '$k').toList()..sort();
      return {for (final k in keys) k: _canonical(value[k])};
    }
    if (value is List) return [for (final v in value) _canonical(v)];
    return value;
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
      // Karantina: bozuk uzak kayıt yereldeki eski kopyayla ezilmez.
      // Kullanıcı kaydı sonradan düzenlerse (hash değişir) gönderim açılır.
      final knownHash = known?.contentHash;
      if (knownHash != null &&
          knownHash.startsWith('q:') &&
          knownHash.substring(2) == hash) {
        continue;
      }
      final changed = knownHash != null &&
              !knownHash.startsWith('q:') &&
              knownHash != hash ||
          (knownHash != null &&
              knownHash.startsWith('q:') &&
              knownHash.substring(2) != hash);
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
      if (entry.contentHash?.startsWith('q:') ?? false) continue;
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
          // Bağlı oyuncuda buluta yalnız nickname gider.
          'firstName':
              p.linkedUid != null && (p.linkedUsername?.isNotEmpty ?? false)
                  ? p.linkedUsername
                  : p.firstName,
          'lastName': p.linkedUid != null ? '' : p.lastName,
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
  Future<void> enqueue(List<SyncRecord> records,
      {required String ownerUid}) async {
    // Aynı kaydın bekleyen kopyası yenisiyle değişir (kuyruk şişmez).
    for (final r in records) {
      await (_db.delete(_db.syncOutbox)
            ..where((o) =>
                o.syncId.equals(r.syncId) &
                o.entityType.equals(r.entityType) &
                o.ownerUid.equals(ownerUid)))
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

  Future<int> pendingCount({String? ownerUid}) async {
    final count = _db.syncOutbox.id.count();
    final query = _db.selectOnly(_db.syncOutbox)..addColumns([count]);
    if (ownerUid != null) {
      query.where(_db.syncOutbox.ownerUid.equals(ownerUid));
    }
    final row = await query.getSingle();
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

  /// Son flush'ta kalıcı ret/bozukluk yüzünden düşürülen kayıt sayısı.
  int lastDroppedCount = 0;

  /// Düşürülen kayıtların kaçı paylaşım aynasıydı. Ayna düşerse
  /// karşı taraf oyunu eski durumunda (örn. bitmiş oyun "aktif")
  /// görmeye devam eder; paylaşım katmanı bunu başarı saymayıp
  /// aynayı kirli işaretleyerek yeniden dener.
  int lastDroppedMirrorCount = 0;

  /// Flush serileştirme zinciri: senkron flushı ile paylaşım
  /// flushı aynı kuyruğu eşzamanlı gönderirse geciken eski kayıt
  /// (örn. geri alma tombstoneu) yeni canlı aynadan sonra yazılıp
  /// aynayı öldürebiliyordu. Kuyruğa son giren kayıt, flushlar
  /// sırayla çalıştığında her zaman son yazılan olur.
  Future<void> _flushChain = Future<void>.value();

  Future<int> flushOutbox(String uid) {
    final run = _flushChain.then((_) => _flushOutbox(uid));
    _flushChain = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<int> _flushOutbox(String uid) async {
    final allRows = await (_db.select(_db.syncOutbox)
          ..orderBy([(o) => OrderingTerm(expression: o.id)]))
        .get();
    // Yalnız bu hesabın kuyruğu gönderilir; sahipsiz (eski) kayıtlar
    // hiçbir hesap altında gitmez.
    final rows = <SyncOutboxData>[];
    final records = <SyncRecord>[];
    for (final row in allRows.where((o) => o.ownerUid == uid)) {
      try {
        records.add(SyncRecord.decode(row.payloadJson));
        rows.add(row);
      } catch (_) {
        // Bozuk tek kayıt kuyruğu kalıcı kilitlemesin: düşürülür.
        await (_db.delete(_db.syncOutbox)..where((o) => o.id.equals(row.id)))
            .go();
        lastDroppedCount++;
        if (row.entityType == SyncEntity.sharedSession) {
          lastDroppedMirrorCount++;
        }
      }
    }
    if (rows.isEmpty) return 0;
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
            // Kalıcı ret: kayıt düşürülür ama sessiz kalmaz (syncNow
            // durumu hataya çevirir), kuyruk ilerler. Ayna düşerse
            // paylaşım katmanı kirli işaretiyle yeniden dener; final
            // aynası sessizce kaybolup oyun karşıda aktif kalmaz.
            lastDroppedCount++;
            if (records[i].entityType == SyncEntity.sharedSession) {
              lastDroppedMirrorCount++;
            }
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
        // Kayıt bazlı transaction: yarım uygulama kalmaz.
        await _db.transaction(() => _applyOne(record, local?.localId));
        applied++;
      } catch (_) {
        // Bozuk kayıt karantinaya: senkronun tamamı kilitlenmez ve
        // kayıt yereldeki eski kopyayla buluta geri itilmez.
        try {
          final localHash = await _localHashOf(record, local?.localId);
          await _db.into(_db.syncMap).insertOnConflictUpdate(
                SyncMapCompanion.insert(
                  syncId: record.syncId,
                  entityType: record.entityType,
                  localId: local?.localId ?? 0,
                  updatedAt: Value(record.updatedAt),
                  deleted: Value(local?.deleted ?? false),
                  contentHash: Value('q:$localHash'),
                ),
              );
        } catch (_) {}
        continue;
      }
    }
    return applied;
  }

  Future<String> _localHashOf(SyncRecord r, int? localId) async {
    if (localId == null || localId == 0) return '';
    final snapshot = await _snapshotLocalRaw();
    for (final record in snapshot) {
      if (record.syncId == r.syncId) return _hashOf(record.data);
    }
    return '';
  }

  // Uzak alan doğrulama/clamp: bozuk tip karantinaya, aşırı değer sınıra.
  static String _str(Object? v, int max, {String fallback = ''}) {
    if (v is! String) {
      if (fallback.isEmpty && v != null) {
        throw const FormatException('metin alanı bozuk');
      }
      return fallback;
    }
    return v.length > max ? v.substring(0, max) : v;
  }

  static String? _strOrNull(Object? v, int max) =>
      v == null ? null : _str(v, max);

  static int _int(Object? v, int min, int max, {int? fallback}) {
    if (v is! num || !v.isFinite) {
      if (fallback != null) return fallback;
      throw const FormatException('sayı alanı bozuk');
    }
    return v.toInt().clamp(min, max);
  }

  static bool _bool(Object? v, {bool fallback = false}) =>
      v is bool ? v : fallback;

  Future<void> _remember(SyncRecord r, int localId) async {
    if (localId > 0) {
      // Aynı yerel kayda bağlı eski syncId satırı benzersiz indeksi
      // bozmasın; en yeni kayıt kazanır.
      await (_db.delete(_db.syncMap)
            ..where((m) =>
                m.entityType.equals(r.entityType) &
                m.localId.equals(localId) &
                m.syncId.equals(r.syncId).not()))
          .go();
    }
    await _db.into(_db.syncMap).insertOnConflictUpdate(SyncMapCompanion.insert(
          syncId: r.syncId,
          entityType: r.entityType,
          localId: localId,
          updatedAt: Value(r.updatedAt),
          deleted: Value(r.deleted),
          contentHash: Value(r.deleted ? null : _hashOf(r.data)),
        ));
  }

  /// Senkronla silinen/kapatılan paylaşımın aynası tombstone olur;
  /// kayıt sahibin kuyruğuna girer, sonraki senkronda gider.
  Future<void> _enqueueMirrorTombstone(
      String syncId, GameSession before) async {
    final ownerUid = before.sharedOwnerUid!;
    final now = _now();
    final record = SyncRecord(
      syncId: syncId,
      entityType: SyncEntity.sharedSession,
      updatedAt: now,
      deviceId: deviceId,
      deleted: true,
      data: {
        'ownerUid': ownerUid,
        'gameType': before.gameType,
        'status': before.status,
        'participants': const [],
        'participantUids': const [],
        'roundCount': 0,
        'createdAt': before.createdAt,
        'updatedAt': now,
        'deleted': true,
        'deviceId': deviceId,
        'schemaVersion': 1,
      },
    );
    await (_db.delete(_db.syncOutbox)
          ..where((o) =>
              o.syncId.equals(syncId) &
              o.entityType.equals(SyncEntity.sharedSession) &
              o.ownerUid.equals(ownerUid)))
        .go();
    await _db.into(_db.syncOutbox).insert(SyncOutboxCompanion.insert(
          syncId: syncId,
          entityType: SyncEntity.sharedSession,
          payloadJson: record.encode(),
          createdAt: now,
          ownerUid: Value(ownerUid),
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
        var linkedUid = _strOrNull(d['linkedUid'], 128);
        if (linkedUid != null && linkedUid.isNotEmpty) {
          // linkedUid tekilliği: aynı hesap iki oyuncuya bağlanamaz.
          final clash = await (_db.select(_db.players)
                ..where((pl) => pl.linkedUid.equals(linkedUid!)))
              .get();
          if (clash.any((pl) => pl.id != localId)) linkedUid = null;
        }
        final firstName = _str(d['firstName'], 80).trim();
        if (firstName.isEmpty) {
          throw const FormatException('oyuncu adı boş');
        }
        final linkedUsername =
            linkedUid == null ? null : _strOrNull(d['linkedUsername'], 20);
        final companion = PlayersCompanion(
          firstName: Value(linkedUsername ?? firstName),
          lastName: Value(
              linkedUid == null ? _str(d['lastName'], 80, fallback: '') : ''),
          colorIndex: Value(_int(d['colorIndex'], 0, 63, fallback: 0)),
          createdAt: Value(
              _int(d['createdAt'], 0, 4102444800000, fallback: r.updatedAt)),
          archived: Value(_bool(d['archived'])),
          linkedUid: Value(linkedUid),
          linkedUsername: Value(linkedUsername),
          linkedCode:
              Value(linkedUid == null ? null : _strOrNull(d['linkedCode'], 16)),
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
          name: Value(_str(d['name'], 80)),
          configJson: Value(_str(d['configJson'], 20000)),
          createdAt: Value(
              _int(d['createdAt'], 0, 4102444800000, fallback: r.updatedAt)),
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
          name: Value(_str(d['name'], 80)),
          taskKeysJson: Value(_str(d['taskKeysJson'], 20000)),
          createdAt: Value(
              _int(d['createdAt'], 0, 4102444800000, fallback: r.updatedAt)),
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
        final before = localId == null
            ? null
            : await (_db.select(_db.gameSessions)
                  ..where((s) => s.id.equals(localId)))
                .getSingleOrNull();
        if (r.deleted) {
          if (localId != null) {
            await (_db.delete(_db.gameSessions)
                  ..where((s) => s.id.equals(localId)))
                .go();
          }
          if (before != null &&
              before.sharingEnabled &&
              before.sharedOwnerUid != null) {
            await _enqueueMirrorTombstone(r.syncId, before);
          }
          await _remember(r, localId ?? 0);
          return;
        }
        final status = _str(d['status'], 16, fallback: 'ACTIVE');
        final companion = GameSessionsCompanion(
          gameType: Value(_str(d['gameType'], 32)),
          configJson: Value(_str(d['configJson'], 20000, fallback: '{}')),
          status: Value(const {'ACTIVE', 'FINISHED'}.contains(status)
              ? status
              : 'ACTIVE'),
          createdAt: Value(
              _int(d['createdAt'], 0, 4102444800000, fallback: r.updatedAt)),
          finishedAt: Value(d['finishedAt'] == null
              ? null
              : _int(d['finishedAt'], 0, 4102444800000)),
          sharingEnabled: Value(_bool(d['sharingEnabled'])),
          sharedOwnerUid: Value(_strOrNull(d['sharedOwnerUid'], 128)),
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
          final rawSeats = d['participants'];
          final seenSeats = <int>{};
          final seenPlayers = <int>{};
          for (final raw in (rawSeats is List ? rawSeats.take(12) : const [])) {
            if (raw is! Map) continue;
            final seat = Map<String, Object?>.from(raw);
            final playerLocal = map[seat['playerSyncId']]?.localId;
            if (playerLocal == null || playerLocal == 0) continue;
            final seatOrder = _int(seat['seatOrder'], 0, 11, fallback: -1);
            if (seatOrder < 0 ||
                !seenSeats.add(seatOrder) ||
                !seenPlayers.add(playerLocal)) {
              continue;
            }
            await _db.into(_db.sessionPlayers).insert(
                  SessionPlayersCompanion.insert(
                    sessionId: id,
                    playerId: playerLocal,
                    seatOrder: seatOrder,
                    teamIndex: Value(seat['teamIndex'] == null
                        ? null
                        : _int(seat['teamIndex'], 0, 3, fallback: 0)),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }
        }
        await _remember(r, id);
        if (before != null &&
            before.sharingEnabled &&
            before.sharedOwnerUid != null &&
            !_bool(d['sharingEnabled'])) {
          await _enqueueMirrorTombstone(r.syncId, before);
        }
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
            metaJson: Value(_str(d['metaJson'], 20000, fallback: '{}')),
            note: Value(_strOrNull(d['note'], 500)),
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

          final rawScores = d['scores'];
          for (final raw
              in (rawScores is List ? rawScores.take(12) : const [])) {
            if (raw is! Map) continue;
            final e = Map<String, Object?>.from(raw);
            final seatId = seatOfEdit(e['playerSyncId']);
            if (seatId == null) continue;
            await _db.into(_db.scoreEntries).insert(
                  ScoreEntriesCompanion.insert(
                    roundId: localId,
                    sessionPlayerId: seatId,
                    points: _int(e['points'], -1000000, 1000000),
                    breakdownJson:
                        Value(_str(e['breakdownJson'], 20000, fallback: '{}')),
                    createdAt: _int(e['createdAt'], 0, 4102444800000,
                        fallback: r.updatedAt),
                    updatedAt: _int(e['updatedAt'], 0, 4102444800000,
                        fallback: r.updatedAt),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }
          final rawPenalties = d['penalties'];
          for (final raw
              in (rawPenalties is List ? rawPenalties.take(24) : const [])) {
            if (raw is! Map) continue;
            final e = Map<String, Object?>.from(raw);
            final seatId = seatOfEdit(e['playerSyncId']);
            if (seatId == null) continue;
            await _db.into(_db.penaltyEntries).insert(
                  PenaltyEntriesCompanion.insert(
                    roundId: localId,
                    sessionPlayerId: seatId,
                    typeKey: _str(e['typeKey'], 64),
                    label: _str(e['label'], 120),
                    points: _int(e['points'], -1000000, 1000000),
                    createdAt: _int(e['createdAt'], 0, 4102444800000,
                        fallback: r.updatedAt),
                  ),
                );
          }
          await _remember(r, localId);
          return;
        }
        final roundId = await _db.into(_db.rounds).insert(
              RoundsCompanion.insert(
                sessionId: sessionLocal,
                roundIndex: _int(d['roundIndex'], 0, 10000),
                metaJson: Value(_str(d['metaJson'], 20000, fallback: '{}')),
                note: Value(_strOrNull(d['note'], 500)),
                createdAt: _int(d['createdAt'], 0, 4102444800000,
                    fallback: r.updatedAt),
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

        final rawScores = d['scores'];
        for (final raw in (rawScores is List ? rawScores.take(12) : const [])) {
          if (raw is! Map) continue;
          final e = Map<String, Object?>.from(raw);
          final seatId = seatOf(e['playerSyncId']);
          if (seatId == null) continue;
          await _db.into(_db.scoreEntries).insert(
                ScoreEntriesCompanion.insert(
                  roundId: roundId,
                  sessionPlayerId: seatId,
                  points: _int(e['points'], -1000000, 1000000),
                  breakdownJson:
                      Value(_str(e['breakdownJson'], 20000, fallback: '{}')),
                  createdAt: _int(e['createdAt'], 0, 4102444800000,
                      fallback: r.updatedAt),
                  updatedAt: _int(e['updatedAt'], 0, 4102444800000,
                      fallback: r.updatedAt),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
        final rawPenalties = d['penalties'];
        for (final raw
            in (rawPenalties is List ? rawPenalties.take(24) : const [])) {
          if (raw is! Map) continue;
          final e = Map<String, Object?>.from(raw);
          final seatId = seatOf(e['playerSyncId']);
          if (seatId == null) continue;
          await _db.into(_db.penaltyEntries).insert(
                PenaltyEntriesCompanion.insert(
                  roundId: roundId,
                  sessionPlayerId: seatId,
                  typeKey: _str(e['typeKey'], 64),
                  label: _str(e['label'], 120),
                  points: _int(e['points'], -1000000, 1000000),
                  createdAt: _int(e['createdAt'], 0, 4102444800000,
                      fallback: r.updatedAt),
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
          r.copyWith(updatedAt: now, deleted: true, data: const {}),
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
    lastDroppedCount = 0;
    lastDroppedMirrorCount = 0;
    final pulled = await pullAndApply(uid);
    await enqueue(await snapshotLocal(), ownerUid: uid);
    final pushed = await flushOutbox(uid);
    if (lastDroppedCount > 0) {
      throw StateError('permission-denied: $lastDroppedCount kayıt '
          'gönderilemedi');
    }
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
