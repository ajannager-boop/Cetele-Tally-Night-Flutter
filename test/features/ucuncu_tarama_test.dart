import 'dart:convert';
import 'dart:io';

import 'package:cetele/app.dart';
import 'package:cetele/core/backup/backup_manager.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/sync/sync_engine.dart';
import 'package:cetele/core/sync/sync_gateway.dart';
import 'package:cetele/core/sync/sync_models.dart';
import 'package:cetele/core/sync/sync_service.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/account/profile_service.dart';
import 'package:cetele/features/game/panels/custom_panel.dart';
import 'package:cetele/features/sharing/sharing_models.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Gateway implements SyncGateway {
  final pushed = <SyncRecord>[];
  @override
  Future<void> push(String uid, List<SyncRecord> records) async =>
      pushed.addAll(records);
  @override
  Future<List<SyncRecord>> pullAll(String uid) async => const [];
  @override
  Future<void> deleteUserTree(String uid) async {}
}

AppDatabase _db() => AppDatabase.forTesting(NativeDatabase.memory());

Widget _wrap(Widget child) => MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  group('kurallar (metin denetimi)', () {
    final rules = File('firestore.rules').readAsStringSync();
    test('null alan reddi yok, tip kilitleri var', () {
      expect(rules, contains('function optString'));
      expect(rules, contains("optString(d, 'gameName', 80)"));
      expect(rules, contains("optString(d, 'ownerUsername', 20)"));
      expect(rules, isNot(contains('displayName')));
    });
    test('searchable=false profil kapalı, kod kartı açık', () {
      expect(rules, contains("resource.data.get('searchable', true) == true"));
      expect(rules, contains('validCodeCard()'));
    });
    test('kabul edilmiş etiket aynayı açar, eller silinmemiş aynada', () {
      // Kabul edilmiş etiket tek yetkidir (katılımcı şartı etiket
      // oluşturulurken denetlenir); participantUids kayması kabul
      // etmiş izleyiciyi kilitlemez. Eller yalnız silinmemiş aynada.
      expect(rules, contains('hasAcceptedTag(id, resource.data.ownerUid)'));
      expect(rules, contains('parentDoc().deleted == false'));
      expect(rules,
          isNot(contains('request.auth.uid in resource.data.participantUids')));
      expect(rules,
          isNot(contains('request.auth.uid in parentDoc().participantUids')));
    });
  });

  test('istemci null alan yazmaz', () {
    const tag = GameTag(
      id: 's_u',
      sessionId: 's',
      ownerUid: 'o',
      taggedUid: 'u',
      gameType: 'KUT',
      status: TagStatus.pending,
      createdAt: 1,
      updatedAt: 1,
    );
    expect(tag.toJson().containsKey('gameName'), isFalse);
    expect(tag.toJson().containsKey('ownerUsername'), isFalse);
    const profile = UserProfile(uid: 'u', username: 'abc', code: 'CT-ABC234');
    expect(profile.toCardJson().containsKey('displayName'), isFalse);
    const participant =
        SharedParticipant(name: 'A', colorIndex: 0, seatOrder: 0, total: 0);
    expect(participant.toJson().containsKey('uid'), isFalse);
  });

  test('bozuk paylaşım belgesi güvenli ayrışır', () {
    final view = SharedSessionView.fromJson('x', {
      'ownerUid': 42,
      'participants': [
        {'name': 'A', 'total': 'bozuk'},
        'çöp',
      ],
      'deleted': 'evet',
    });
    expect(view.ownerUid, '');
    expect(view.participants.single.total, 0);
    expect(view.deleted, isFalse);
  });

  group('oyun tanımları', () {
    test('101 iki oyuncuda last2 kilitli', () {
      final winners = GameDefinitions.winners(
        GameType.okey101,
        const {'lossRule': 'last2'},
        const [1, 2],
        const {1: 100, 2: 300},
      );
      expect(winners, {1});
    });
    test('Batak eşli hedef taraf skoruyla (iki kat saymaz)', () {
      const config = {'mode': 'esli', 'endMode': 'target', 'endValue': '100'};
      // Eşler taraf skorunun tamamını yazar: 90+20=110 iki kat sayım,
      // hedef 100'e ulaşılmadı.
      expect(
        GameDefinitions.targetReached(
            GameType.batak, config, const {1: 90, 2: 10, 3: 90, 4: 10},
            seatPlayerIds: const [1, 2, 3, 4]),
        isFalse,
      );
      expect(
        GameDefinitions.targetReached(
            GameType.batak, config, const {1: 100, 2: 10, 3: 100, 4: 10},
            seatPlayerIds: const [1, 2, 3, 4]),
        isTrue,
      );
      expect(
        GameDefinitions.targetReached(
            GameType.batak, config, const {1: 90, 2: 60, 3: 5, 4: 10},
            seatPlayerIds: const [1, 2, 3, 4]),
        isFalse,
      );
    });
    test('final kazanan aynı adlı oyuncuda koltukla işaretlenir', () {
      final entries = buildFinalScoreboard(
        const [
          SharedParticipant(
              name: 'Ali', colorIndex: 0, seatOrder: 0, total: 10),
          SharedParticipant(
              name: 'Ali', colorIndex: 1, seatOrder: 1, total: 20),
        ],
        winnerSeatOrders: const {1},
      );
      expect(entries[0].winner, isFalse);
      expect(entries[1].winner, isTrue);
    });
  });

  test('senkron kaydı bozuksa FormatException, gelecek damga clamp', () {
    expect(
      () => SyncRecord.fromJson(const {
        'syncId': 1,
        'entityType': 'player',
        'data': <String, Object?>{},
        'updatedAt': 1,
      }),
      throwsFormatException,
    );
    final future = DateTime.now().millisecondsSinceEpoch + 86400000;
    final record = SyncRecord.fromJson({
      'syncId': 'x',
      'entityType': 'player',
      'data': <String, Object?>{},
      'updatedAt': future,
    });
    expect(record.updatedAt, lessThan(future));
  });

  group('senkron motoru', () {
    late AppDatabase db;
    late _Gateway gateway;
    late SyncEngine engine;
    setUp(() {
      db = _db();
      gateway = _Gateway();
      engine = SyncEngine(db, gateway, deviceId: 'd');
    });
    tearDown(() => db.close());

    test('outbox yalnız sahibine gider', () async {
      await engine.enqueue([
        const SyncRecord(
            syncId: 'a',
            entityType: SyncEntity.tag,
            data: {},
            updatedAt: 1,
            deviceId: 'd'),
      ], ownerUid: 'baska');
      expect(await engine.flushOutbox('ben'), 0);
      expect(gateway.pushed, isEmpty);
      expect(await engine.pendingCount(ownerUid: 'baska'), 1);
      expect(await engine.pendingCount(ownerUid: 'ben'), 0);
    });

    test('karantina kaydı geri itilmez, düzenleme açar', () async {
      final playerId = await db
          .into(db.players)
          .insert(PlayersCompanion.insert(firstName: 'Ali', createdAt: 1));
      final syncId = await engine.ensureSyncId(SyncEntity.player, playerId);
      // Bozuk uzak kayıt (firstName sayı) karantinaya girer.
      await engine.applyRemote([
        SyncRecord(
          syncId: syncId,
          entityType: SyncEntity.player,
          data: const {'firstName': 42},
          updatedAt: DateTime.now().millisecondsSinceEpoch + 100000,
          deviceId: 'x',
        ),
      ]);
      final snapshot = await engine.snapshotLocal();
      expect(snapshot.where((r) => r.syncId == syncId), isEmpty);
      // Yerel düzenleme sonrası gönderim açılır.
      await (db.update(db.players)..where((p) => p.id.equals(playerId)))
          .write(const PlayersCompanion(firstName: Value('Veli')));
      final after = await engine.snapshotLocal();
      expect(after.where((r) => r.syncId == syncId), isNotEmpty);
    });

    test('kayıt transaction: bozuk el yarım uygulanmaz', () async {
      await engine.applyRemote([
        const SyncRecord(
          syncId: 'p1',
          entityType: SyncEntity.player,
          data: {'firstName': 'Ali', 'createdAt': 1},
          updatedAt: 10,
          deviceId: 'x',
        ),
        const SyncRecord(
          syncId: 's1',
          entityType: SyncEntity.session,
          data: {
            'gameType': 'KUT',
            'createdAt': 1,
            'participants': [
              {'playerSyncId': 'p1', 'seatOrder': 0},
            ],
          },
          updatedAt: 10,
          deviceId: 'x',
        ),
        const SyncRecord(
          syncId: 'r1',
          entityType: SyncEntity.round,
          data: {
            'sessionSyncId': 's1',
            'roundIndex': 0,
            'createdAt': 1,
            'scores': [
              {'playerSyncId': 'p1', 'points': 'bozuk'},
            ],
          },
          updatedAt: 10,
          deviceId: 'x',
        ),
      ]);
      expect(await db.select(db.rounds).get(), isEmpty);
      expect(await db.select(db.scoreEntries).get(), isEmpty);
    });

    test('linkedUid tekilliği uzak kayıtta da korunur', () async {
      await engine.applyRemote([
        const SyncRecord(
          syncId: 'p1',
          entityType: SyncEntity.player,
          data: {'firstName': 'Ali', 'createdAt': 1, 'linkedUid': 'u1'},
          updatedAt: 10,
          deviceId: 'x',
        ),
        const SyncRecord(
          syncId: 'p2',
          entityType: SyncEntity.player,
          data: {'firstName': 'Veli', 'createdAt': 1, 'linkedUid': 'u1'},
          updatedAt: 10,
          deviceId: 'x',
        ),
      ]);
      final players = await db.select(db.players).get();
      expect(players.where((p) => p.linkedUid == 'u1').length, 1);
    });

    test('senkronla silinen paylaşım aynası tombstone kuyruğa girer', () async {
      final sessionId = await db.into(db.gameSessions).insert(
            GameSessionsCompanion.insert(
              gameType: 'KUT',
              createdAt: 1,
              sharingEnabled: const Value(true),
              sharedOwnerUid: const Value('sahip'),
            ),
          );
      final syncId = await engine.ensureSyncId(SyncEntity.session, sessionId);
      await engine.applyRemote([
        SyncRecord(
          syncId: syncId,
          entityType: SyncEntity.session,
          data: const {},
          updatedAt: DateTime.now().millisecondsSinceEpoch + 100000,
          deviceId: 'x',
          deleted: true,
        ),
      ]);
      final outbox = await db.select(db.syncOutbox).get();
      expect(outbox.length, 1);
      expect(outbox.single.entityType, SyncEntity.sharedSession);
      expect(outbox.single.ownerUid, 'sahip');
    });
  });

  group('yedek', () {
    late AppDatabase db;
    setUp(() => db = _db());
    tearDown(() => db.close());

    test('paylaşım alanları yedeğe girer, import senkronu temizler', () async {
      await db.into(db.gameSessions).insert(GameSessionsCompanion.insert(
            gameType: 'KUT',
            createdAt: 1,
            sharingEnabled: const Value(true),
            sharedOwnerUid: const Value('sahip'),
          ));
      final exported = await BackupManager.exportJson(db);
      expect(exported, contains('"sharingEnabled": true'));
      expect(exported, contains('"sharedOwnerUid": "sahip"'));
      await db.into(db.syncMap).insert(SyncMapCompanion.insert(
          syncId: 'x', entityType: 'session', localId: 1));
      await db.into(db.syncOutbox).insert(SyncOutboxCompanion.insert(
          syncId: 'x',
          entityType: 'session',
          payloadJson: '{}',
          createdAt: 1,
          ownerUid: const Value('sahip')));
      expect(await BackupManager.importJson(db, exported), isTrue);
      expect(await db.select(db.syncMap).get(), isEmpty);
      expect(await db.select(db.syncOutbox).get(), isEmpty);
      final session = (await db.select(db.gameSessions).get()).single;
      expect(session.sharingEnabled, isTrue);
      expect(session.sharedOwnerUid, 'sahip');
    });

    test('yinelenen linkedUid yedeği reddedilir', () async {
      final doc = {
        'version': 1,
        'app': 'cetele',
        'players': [
          {'id': 1, 'firstName': 'A', 'linkedUid': 'u1'},
          {'id': 2, 'firstName': 'B', 'linkedUid': 'u1'},
        ],
        'sessions': [],
        'sessionPlayers': [],
        'rounds': [],
        'scores': [],
        'penalties': [],
        'customSeries': [],
        'customGames': [],
        'auditLogs': [],
      };
      expect(BackupManager.parseAndValidate(jsonEncode(doc)), isNull);
    });
  });

  test('hesap silme yerel temizliği', () async {
    final db = _db();
    addTearDown(db.close);
    SharedPreferences.setMockInitialValues({
      'sync_first_resolved_u1': true,
      'shared_mirror_sent_x': true,
      'baska': 'kalır',
    });
    final prefs = await SharedPreferences.getInstance();
    await db.into(db.players).insert(PlayersCompanion.insert(
        firstName: 'Ben', createdAt: 1, linkedUid: const Value('u1')));
    await db.into(db.players).insert(PlayersCompanion.insert(
        firstName: 'Diğer', createdAt: 1, linkedUid: const Value('u2')));
    await db.into(db.gameSessions).insert(GameSessionsCompanion.insert(
        gameType: 'KUT',
        createdAt: 1,
        sharingEnabled: const Value(true),
        sharedOwnerUid: const Value('u1')));
    await db.into(db.syncOutbox).insert(SyncOutboxCompanion.insert(
        syncId: 'x',
        entityType: 'tag',
        payloadJson: '{}',
        createdAt: 1,
        ownerUid: const Value('u1')));
    await cleanupAfterAccountDeletion(db: db, prefs: prefs, uid: 'u1');
    final players = await db.select(db.players).get();
    expect(players.firstWhere((p) => p.firstName == 'Ben').linkedUid, isNull);
    expect(players.firstWhere((p) => p.firstName == 'Diğer').linkedUid, 'u2');
    final session = (await db.select(db.gameSessions).get()).single;
    expect(session.sharingEnabled, isFalse);
    expect(session.sharedOwnerUid, isNull);
    expect(await db.select(db.syncOutbox).get(), isEmpty);
    expect(prefs.getBool('sync_first_resolved_u1'), isNull);
    expect(prefs.getBool('shared_mirror_sent_x'), isNull);
    expect(prefs.getString('baska'), 'kalır');
  });

  test('ayna toplamı yalnız skorlu ellerden', () {
    final snap = SessionSnapshot(
      session: GameSession(
        id: 1,
        gameType: 'KUT',
        configJson: '{}',
        status: 'ACTIVE',
        createdAt: 1,
        sharingEnabled: true,
      ),
      config: {},
      playersSeatOrder: [
        PlayerRecord(id: 1, firstName: 'A', lastName: '', colorIndex: 0),
        PlayerRecord(id: 2, firstName: 'B', lastName: '', colorIndex: 1),
      ],
      sessionPlayerIdByPlayerId: {1: 11, 2: 12},
      rounds: [
        SessionRoundSnapshot(
          id: 1,
          roundIndex: 0,
          meta: {},
          scoresByPlayerId: {1: 10, 2: 20},
          penalties: [],
        ),
        // Kısmi Küt eli: aynaya girmez.
        SessionRoundSnapshot(
          id: 2,
          roundIndex: 1,
          meta: {},
          scoresByPlayerId: {1: 99},
          penalties: [],
        ),
      ],
    );
    expect(snap.scoredTotalsByPlayerId, {1: 10, 2: 20});
    expect(snap.totalsByPlayerId, {1: 109, 2: 20});
  });

  testWidgets('özel panel tüm oyuncuları 0 ile kaydeder', (tester) async {
    Map<int, int>? saved;
    await tester.pumpWidget(_wrap(Builder(builder: (context) {
      return CustomPanel(
        players: const [
          PlayerRecord(id: 1, firstName: 'A', lastName: '', colorIndex: 0),
          PlayerRecord(id: 2, firstName: 'B', lastName: '', colorIndex: 1),
        ],
        config: const {},
        l: AppLocalizations.of(context)!,
        onSave: (scores, meta) => saved = scores,
      );
    })));
    await tester.tap(find.byType(FilledButton));
    expect(saved, {1: 0, 2: 0});
  });

  testWidgets('IntStepper ve BrandChip semantiği', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(Column(children: [
      IntStepper(value: 3, min: 0, max: 9, onChanged: (_) {}),
      BrandChip(label: 'Seçenek', selected: true, onSelected: () {}),
    ])));
    expect(find.bySemanticsLabel('Azalt'), findsOneWidget);
    expect(find.bySemanticsLabel('Artır'), findsOneWidget);
    expect(find.bySemanticsLabel('Seçenek'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('splash animasyon kapalıyken beklemez', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    SharedPreferences.setMockInitialValues({'language': 'tr'});
    final prefs = await SharedPreferences.getInstance();
    final database = _db();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(database),
        ],
        child: const CeteleApp(),
      ),
    );
    await tester.pump();
    // 3 sn dolmadan ana ekran açıldı.
    expect(find.text('Çetele'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await database.close();
  });
}
