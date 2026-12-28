import 'dart:io';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/sync/sync_engine.dart';
import 'package:cetele/core/sync/sync_gateway.dart';
import 'package:cetele/core/sync/sync_models.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeGateway implements SyncGateway {
  final store = <String, SyncRecord>{};
  bool failPush = false;

  @override
  Future<void> push(String uid, List<SyncRecord> records) async {
    if (failPush) throw StateError('offline');
    for (final r in records) {
      store[r.syncId] = r;
    }
  }

  @override
  Future<List<SyncRecord>> pullAll(String uid) async => store.values.toList();

  @override
  Future<void> deleteUserTree(String uid) async => store.clear();
}

void main() {
  group('senkron modelleri', () {
    test('UUID v4 formatı', () {
      expect(newSyncId(),
          matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    });

    test('son-yazan-kazanır: yalnız daha yeni uygulanır', () {
      const incoming = SyncRecord(
        syncId: 'x',
        entityType: SyncEntity.player,
        data: {},
        updatedAt: 200,
        deviceId: 'd',
      );
      expect(shouldApplyRemote(localUpdatedAt: 100, incoming: incoming), isTrue);
      expect(shouldApplyRemote(localUpdatedAt: 200, incoming: incoming), isFalse);
      expect(shouldApplyRemote(localUpdatedAt: 300, incoming: incoming), isFalse);
    });

    test('tombstone 90 gün sonra süresi dolar', () {
      final now = DateTime.fromMillisecondsSinceEpoch(1000000000000);
      final old = SyncRecord(
        syncId: 'x',
        entityType: SyncEntity.player,
        data: const {},
        updatedAt: now.millisecondsSinceEpoch -
            const Duration(days: 91).inMilliseconds,
        deviceId: 'd',
        deleted: true,
      );
      expect(isTombstoneExpired(old, now), isTrue);
      expect(isTombstoneExpired(old.copyWith(deleted: false), now), isFalse);
    });
  });

  group('senkron motoru', () {
    late AppDatabase db;
    late FakeGateway gateway;
    late SyncEngine engine;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      gateway = FakeGateway();
      engine = SyncEngine(db, gateway, deviceId: 'test-device');
    });

    tearDown(() => db.close());

    Future<void> seed() async {
      final playerId = await db.into(db.players).insert(
            PlayersCompanion.insert(firstName: 'Ercan', createdAt: 1000),
          );
      final sessionId = await db.into(db.gameSessions).insert(
            GameSessionsCompanion.insert(gameType: 'batak', createdAt: 2000),
          );
      final seatId = await db.into(db.sessionPlayers).insert(
            SessionPlayersCompanion.insert(
                sessionId: sessionId, playerId: playerId, seatOrder: 0),
          );
      final roundId = await db.into(db.rounds).insert(
            RoundsCompanion.insert(
                sessionId: sessionId, roundIndex: 0, createdAt: 3000),
          );
      await db.into(db.scoreEntries).insert(
            ScoreEntriesCompanion.insert(
              roundId: roundId,
              sessionPlayerId: seatId,
              points: 42,
              createdAt: 3000,
              updatedAt: 3000,
            ),
          );
    }

    test('yerel anlık görüntü UUID atar ve buluta yazar', () async {
      await seed();
      final result = await engine.syncNow('uid-1');
      expect(result.pushed, 3); // oyuncu + oturum + el
      expect(gateway.store.length, 3);
      expect(await engine.pendingCount(), 0);
      // İkinci senkron aynı UUID'leri kullanır (çift kayıt yok).
      await engine.syncNow('uid-1');
      expect(gateway.store.length, 3);
    });

    test('çevrimdışı kuyruk korunur, bağlantıda boşalır', () async {
      await seed();
      gateway.failPush = true;
      await expectLater(engine.syncNow('uid-1'), throwsStateError);
      expect(await engine.pendingCount(), 3);
      gateway.failPush = false;
      await engine.flushOutbox('uid-1');
      expect(await engine.pendingCount(), 0);
      expect(gateway.store.length, 3);
    });

    test('bulut kaydı ikinci cihaza uygulanır (oyuncu+oturum+el+skor)', () async {
      await seed();
      await engine.syncNow('uid-1');

      final db2 = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db2.close);
      final engine2 = SyncEngine(db2, gateway, deviceId: 'device-2');
      final applied = await engine2.pullAndApply('uid-1');
      expect(applied, 3);
      final players = await db2.select(db2.players).get();
      expect(players.single.firstName, 'Ercan');
      final scores = await db2.select(db2.scoreEntries).get();
      expect(scores.single.points, 42);
      // Tekrar çekmek çiftlemez.
      expect(await engine2.pullAndApply('uid-1'), 0);
      expect((await db2.select(db2.players).get()).length, 1);
    });

    test('tombstone oyuncuyu arşivler', () async {
      await seed();
      await engine.syncNow('uid-1');
      final playerRecord = gateway.store.values
          .firstWhere((r) => r.entityType == SyncEntity.player);
      gateway.store[playerRecord.syncId] = playerRecord.copyWith(
        deleted: true,
        updatedAt: playerRecord.updatedAt + 10000,
      );
      await engine.pullAndApply('uid-1');
      final player = (await db.select(db.players).get()).single;
      expect(player.archived, isTrue);
    });

    test('eski bulut kaydı yeniyi ezmez', () async {
      final id = await db.into(db.players).insert(
            PlayersCompanion.insert(firstName: 'Yeni', createdAt: 5000),
          );
      final syncId = (await engine.snapshotLocal()).single.syncId;
      final applied = await engine.applyRemote([
        SyncRecord(
          syncId: syncId,
          entityType: SyncEntity.player,
          data: const {'firstName': 'Eski', 'createdAt': 1000},
          updatedAt: 1000,
          deviceId: 'other',
        ),
      ]);
      expect(applied, 0);
      final player = await db.playerDao.getById(id);
      expect(player!.firstName, 'Yeni');
      expect(const Value(1).present, isTrue);
    });
  });

  group('firestore kuralları dosyası', () {
    test('sahip kilidi, codes listeleme yasağı, şema kilidi var', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('isOwner(uid)'));
      expect(rules, contains('allow list: if false'));
      expect(rules, contains('validSyncDoc()'));
      expect(rules, contains("!('email' in request.resource.data)"));
      expect(rules, contains('match /usernames/{username}'));
    });
  });

  group('ilk giriş birleştirme (§3.5)', () {
    late AppDatabase db;
    late FakeGateway gateway;
    late SyncEngine engine;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      gateway = FakeGateway();
      engine = SyncEngine(db, gateway, deviceId: 'test-device');
    });
    tearDown(() => db.close());

    SyncRecord cloudPlayer(String id, String name) => SyncRecord(
          syncId: id,
          entityType: SyncEntity.player,
          data: {'firstName': name, 'createdAt': 1000},
          updatedAt: 1000,
          deviceId: 'other',
        );

    Future<void> seedLocal(String name) => db.into(db.players).insert(
          PlayersCompanion.insert(firstName: name, createdAt: 2000),
        );

    test('üç durum doğru tespit edilir', () async {
      expect((await engine.assessFirstSync('u')).situation,
          FirstSyncSituation.bothEmpty);
      await seedLocal('Yerel');
      expect((await engine.assessFirstSync('u')).situation,
          FirstSyncSituation.localOnly);
      gateway.store['c1'] = cloudPlayer('c1', 'Bulut');
      final both = await engine.assessFirstSync('u');
      expect(both.situation, FirstSyncSituation.bothFull);
      expect(both.localPlayers, 1);
      expect(both.cloudPlayers, 1);
    });

    test('yerel boş bulut dolu: indirir', () async {
      gateway.store['c1'] = cloudPlayer('c1', 'Bulut');
      expect((await engine.assessFirstSync('u')).situation,
          FirstSyncSituation.cloudOnly);
      await engine.syncNow('u');
      final players = await db.select(db.players).get();
      expect(players.single.firstName, 'Bulut');
    });

    test('birleştir: iki taraf da kaybolmaz', () async {
      await seedLocal('Yerel');
      gateway.store['c1'] = cloudPlayer('c1', 'Bulut');
      await engine.syncNow('u');
      final names =
          (await db.select(db.players).get()).map((p) => p.firstName).toSet();
      expect(names, {'Yerel', 'Bulut'});
      expect(gateway.store.values.where((r) => !r.deleted).length, 2);
    });

    test('bulutu indir: yerel bulutla değişir', () async {
      await seedLocal('Yerel');
      gateway.store['c1'] = cloudPlayer('c1', 'Bulut');
      await engine.replaceLocalWithCloud('u');
      final players = await db.select(db.players).get();
      expect(players.single.firstName, 'Bulut');
    });

    test('yereli yükle: bulut-only tombstone olur', () async {
      await seedLocal('Yerel');
      gateway.store['c1'] = cloudPlayer('c1', 'Bulut');
      await engine.replaceCloudWithLocal('u');
      expect(gateway.store['c1']!.deleted, isTrue);
      final live = gateway.store.values.where((r) => !r.deleted).toList();
      expect(live.single.data['firstName'], 'Yerel');
      // Yerel veri yerinde durur.
      expect((await db.select(db.players).get()).single.firstName, 'Yerel');
    });
  });
}
