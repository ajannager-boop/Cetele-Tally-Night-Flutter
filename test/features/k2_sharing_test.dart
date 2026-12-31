import 'dart:async';
import 'dart:io';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/core/sync/sync_engine.dart';
import 'package:cetele/core/sync/sync_gateway.dart';
import 'package:cetele/core/sync/sync_models.dart';
import 'package:cetele/features/account/account_service.dart';
import 'package:cetele/features/account/profile_service.dart';
import 'package:cetele/features/sharing/shared_game_screen.dart';
import 'package:cetele/features/sharing/sharing_models.dart';
import 'package:cetele/features/sharing/sharing_service.dart';
import 'package:cetele/features/sharing/sharing_widgets.dart';
import 'package:cetele/features/sharing/tags_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSyncGateway implements SyncGateway {
  final pushed = <SyncRecord>[];
  String? deniedSyncId;

  @override
  Future<void> push(String uid, List<SyncRecord> records) async {
    if (records.any((r) => r.syncId == deniedSyncId)) {
      throw Exception('[cloud_firestore/permission-denied] denied');
    }
    pushed.addAll(records);
  }

  @override
  Future<List<SyncRecord>> pullAll(String uid) async => const [];

  @override
  Future<void> deleteUserTree(String uid) async {}
}

class _FakeSharingGateway implements SharingGateway {
  final tags = <String, GameTag>{};
  final blocks = <String>{};
  final taggableByUid = <String, bool>{};
  SharedSessionView? sharedView;
  final sharedViews = <String, SharedSessionView?>{};
  List<SharedRoundView> sharedRounds = const [];
  final _changes = StreamController<void>.broadcast();

  void _emit() => _changes.add(null);

  Stream<List<GameTag>> _watchTags(bool Function(GameTag) test) async* {
    List<GameTag> current() => tags.values.where(test).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    yield current();
    yield* _changes.stream.map((_) => current());
  }

  @override
  Future<GameTag?> getTag(String tagId) async => tags[tagId];

  @override
  Future<void> createTag(GameTag tag) async {
    tags[tag.id] = tag;
    _emit();
  }

  @override
  Future<void> updateTagStatus(
      String tagId, TagStatus status, int updatedAt) async {
    final tag = tags[tagId];
    if (tag != null) {
      tags[tagId] = tag.copyWith(status: status, updatedAt: updatedAt);
      _emit();
    }
  }

  @override
  Stream<List<GameTag>> watchTagsForTagged(String uid) =>
      _watchTags((t) => t.taggedUid == uid);

  @override
  Stream<List<GameTag>> watchTagsForSession(
          String sessionId, String ownerUid) =>
      _watchTags((t) => t.sessionId == sessionId && t.ownerUid == ownerUid);

  @override
  Future<List<GameTag>> tagsFromTo(String ownerUid, String taggedUid) async =>
      tags.values
          .where((t) => t.ownerUid == ownerUid && t.taggedUid == taggedUid)
          .toList();

  @override
  Future<bool> isBlocked(String blockerUid, String blockedUid) async =>
      blocks.contains(blockIdFor(blockerUid, blockedUid));

  @override
  Future<void> setBlocked(BlockRecord record, {required bool blocked}) async {
    final id = blockIdFor(record.blockerUid, record.blockedUid);
    if (blocked) {
      blocks.add(id);
    } else {
      blocks.remove(id);
    }
    _emit();
  }

  @override
  Stream<List<BlockRecord>> watchBlocks(String uid) async* {
    yield const [];
    yield* _changes.stream.map((_) => const <BlockRecord>[]);
  }

  @override
  Stream<SharedSessionView?> watchSharedSession(String sessionId) async* {
    SharedSessionView? current() => sharedViews.containsKey(sessionId)
        ? sharedViews[sessionId]
        : sharedView;
    yield current();
    yield* _changes.stream.map((_) => current());
  }

  @override
  Stream<List<SharedRoundView>> watchSharedRounds(String sessionId) async* {
    yield sharedRounds;
    yield* _changes.stream.map((_) => sharedRounds);
  }

  @override
  Future<bool?> profileTaggable(String uid) async => taggableByUid[uid] ?? true;
}

class _FakeProfileService implements ProfileService {
  @override
  Future<UserProfile?> loadProfile(String uid) async => UserProfile(
        uid: uid,
        username: 'sahip',
        code: 'CT-ABC234',
        displayName: 'Sahip Kişi',
      );
  @override
  Future<bool> isUsernameAvailable(String username) async => true;
  @override
  Future<UserProfile> claimProfile(
          {required AccountUser user,
          required String username,
          required bool searchable}) async =>
      (await loadProfile(user.uid))!;
  @override
  Future<UserProfile> changeUsername(
          {required UserProfile profile, required String newUsername}) async =>
      profile.copyWith(username: newUsername);
  @override
  Future<void> setSearchable(UserProfile profile, bool searchable) async {}
  @override
  Future<void> setTaggable(UserProfile profile, bool taggable) async {}
  @override
  Future<List<UserProfile>> searchByUsername(String query,
          {required String selfUid}) async =>
      const [];
  @override
  Future<UserProfile> resolveCode(String code) async =>
      throw const ProfileException(ProfileError.codeNotFound);
}

class _FakeAccountService implements AccountService {
  _FakeAccountService(this.user);
  final AccountUser? user;
  @override
  Stream<AccountUser?> watchUser() => Stream.value(user);
  @override
  Future<AccountUser?> completeRedirectSignIn() async => null;
  @override
  Future<AccountUser?> signInWithGoogle() async => null;
  @override
  Future<void> startWebGoogleSignIn(
      {required void Function(AccountException error) onError}) async {}
  @override
  Future<void> signOut() async {}
  @override
  Future<void> deleteAccount() async {}
}

void main() {
  group('etiket modeli (§5.3)', () {
    test('durum geçişleri: kabul/red/kaldırma, terminal durumlar kapalı', () {
      expect(TagStatus.pending.canTransitionTo(TagStatus.accepted), isTrue);
      expect(TagStatus.pending.canTransitionTo(TagStatus.rejected), isTrue);
      expect(TagStatus.pending.canTransitionTo(TagStatus.removed), isFalse);
      expect(TagStatus.accepted.canTransitionTo(TagStatus.removed), isTrue);
      expect(TagStatus.rejected.canTransitionTo(TagStatus.accepted), isFalse);
      expect(TagStatus.removed.canTransitionTo(TagStatus.accepted), isFalse);
    });

    test('kabul öncesi etiket skor/katılımcı/el taşımaz', () {
      final tag = GameTag(
        id: tagIdFor('s1', 'u2'),
        sessionId: 's1',
        ownerUid: 'u1',
        taggedUid: 'u2',
        gameType: 'PISTI',
        ownerName: 'Sahip',
        status: TagStatus.pending,
        createdAt: 1,
        updatedAt: 1,
      );
      final json = tag.toJson();
      expect(json.keys, isNot(contains('participants')));
      expect(json.keys, isNot(contains('scores')));
      expect(json.keys, isNot(contains('totals')));
      // Gerçek ad etikete yazılmaz (gizlilik kilidi); handle yoksa alan düşer.
      expect(json.containsKey('ownerName'), isFalse);
      expect(tag.id, 's1_u2');
    });

    test('kötüye kullanım kararları: engel/kapatma/günlük sınır/tekrar', () {
      TagBlockReason eval({
        bool already = false,
        bool blockedBy = false,
        bool blockedTarget = false,
        bool taggable = true,
        int today = 0,
        String tagged = 'u2',
      }) =>
          evaluateTag(
            ownerUid: 'u1',
            taggedUid: tagged,
            alreadyTagged: already,
            blockedByTarget: blockedBy,
            blockedTarget: blockedTarget,
            targetTaggable: taggable,
            tagsSentTodayToTarget: today,
          );
      expect(eval(), TagBlockReason.none);
      expect(eval(tagged: 'u1'), TagBlockReason.self);
      expect(eval(already: true), TagBlockReason.alreadyTagged);
      expect(eval(blockedBy: true), TagBlockReason.blockedByTarget);
      expect(eval(blockedTarget: true), TagBlockReason.blockedTarget);
      expect(eval(taggable: false), TagBlockReason.taggingClosed);
      expect(eval(today: 5), TagBlockReason.dailyLimit);
      expect(eval(today: 4), TagBlockReason.none);
    });

    test('günlük sayaç yalnız bugünü sayar; final tablo eşitliği paylaşır', () {
      final now = DateTime(2026, 12, 28, 20);
      GameTag tagAt(int ms) => GameTag(
            id: 'x$ms',
            sessionId: 's',
            ownerUid: 'u1',
            taggedUid: 'u2',
            gameType: 'PISTI',
            status: TagStatus.pending,
            createdAt: ms,
            updatedAt: ms,
          );
      expect(
        countTagsToday([
          tagAt(DateTime(2026, 12, 28, 1).millisecondsSinceEpoch),
          tagAt(DateTime(2026, 12, 27, 23).millisecondsSinceEpoch),
        ], now),
        1,
      );
      final board = buildFinalScoreboard(const [
        SharedParticipant(name: 'A', colorIndex: 0, seatOrder: 0, total: 10),
        SharedParticipant(name: 'B', colorIndex: 1, seatOrder: 1, total: 10),
        SharedParticipant(name: 'C', colorIndex: 2, seatOrder: 2, total: 4),
      ], winnerNames: {
        'A',
        'B'
      });
      expect(board.map((e) => e.rank), [1, 1, 3]);
      expect(board.map((e) => e.winner), [true, true, false]);
    });
  });

  group('paylaşım servisi (sahte bulut)', () {
    late AppDatabase db;
    late _FakeSyncGateway syncGateway;
    late _FakeSharingGateway sharingGateway;
    late SharingService service;
    late SessionRepository repo;
    AccountUser? currentUser;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      syncGateway = _FakeSyncGateway();
      sharingGateway = _FakeSharingGateway();
      currentUser = const AccountUser(uid: 'owner', displayName: 'Sahip');
      service = SharingService(
        db: db,
        engine: SyncEngine(db, syncGateway, deviceId: 'test-device'),
        gateway: sharingGateway,
        profileService: _FakeProfileService(),
        prefs: prefs,
        currentUser: () => currentUser,
        now: () => DateTime(2026, 12, 28, 20),
      );
      repo = SessionRepository(db);
    });

    tearDown(() => db.close());

    Future<(int, Map<int, int>, List<PlayerRecord>)> sharedGame() async {
      final players = PlayerRepository(db.playerDao);
      await players.addPlayer('Sahip', '');
      await players.addLinkedPlayer(const UserProfile(
        uid: 'friend',
        username: 'arkadas',
        code: 'CT-XYZ789',
        displayName: 'Arkadaş',
      ));
      final all = await players.loadActiveOnce();
      final created = await repo.createSession(
        gameType: 'PISTI',
        playersSeatOrder: all,
        config: const {},
        sharingEnabled: true,
        sharedOwnerUid: 'owner',
      );
      return (created.$1, created.$2, all);
    }

    List<SyncRecord> mirrors() => syncGateway.pushed
        .where((r) => r.entityType == SyncEntity.sharedSession)
        .toList();

    test('ayna + etiket: sahip yazar, toplamlar aynada, etiket skorsuz bekler',
        () async {
      final (sessionId, mapping, players) = await sharedGame();
      await service.refreshSession(sessionId);

      expect(mirrors(), hasLength(1));
      final mirror = mirrors().single.data;
      expect(mirror['ownerUid'], 'owner');
      expect(mirror['deleted'], isFalse);
      expect(mirror['participantUids'], ['friend']);
      final participants = mirror['participants']! as List;
      expect(participants, hasLength(2));

      expect(sharingGateway.tags, hasLength(1));
      final tag = sharingGateway.tags.values.single;
      expect(tag.taggedUid, 'friend');
      expect(tag.status, TagStatus.pending);
      expect(tag.toJson().keys, isNot(contains('participants')));

      // El girilince toplamlar ve el alt koleksiyon kaydı güncellenir.
      await repo.commitHand(
        sessionId: sessionId,
        roundIndex: 1,
        meta: const {},
        sessionPlayerIdByPlayerId: mapping,
        scoresByPlayerId: {players[0].id: 30, players[1].id: 12},
      );
      await service.refreshSession(sessionId);
      final updated = mirrors().last.data;
      final totals = [
        for (final p in updated['participants']! as List) (p as Map)['total'],
      ];
      expect(totals, [30, 12]);
      expect(updated['roundCount'], 1);
      final rounds = syncGateway.pushed
          .where((r) => r.entityType == SyncEntity.sharedRound)
          .toList();
      expect(rounds, isNotEmpty);
      expect((rounds.last.data['scores']! as List), hasLength(2));
      // İkinci tazelemede tekrar etiket gönderilmez.
      expect(sharingGateway.tags, hasLength(1));
    });

    test('bitişte final skor tablosu aynada süresiz durur', () async {
      final (sessionId, mapping, players) = await sharedGame();
      await repo.commitHand(
        sessionId: sessionId,
        roundIndex: 1,
        meta: const {},
        sessionPlayerIdByPlayerId: mapping,
        scoresByPlayerId: {players[0].id: 151, players[1].id: 90},
      );
      await repo.finishSession(sessionId);
      await service.refreshSession(sessionId);
      final mirror = mirrors().last.data;
      expect(mirror['status'], 'FINISHED');
      final board = mirror['finalScoreboard']! as Map;
      final ranking = board['ranking']! as List;
      expect(ranking, hasLength(2));
      expect((ranking.first as Map)['total'], 151);
      expect((ranking.first as Map)['winner'], isTrue);
    });

    test('paylaşımı geri alma: tombstone skorları siler', () async {
      final (sessionId, _, _) = await sharedGame();
      await service.refreshSession(sessionId);
      await repo.setSharing(sessionId, enabled: false, ownerUid: 'owner');
      await service.refreshSession(sessionId);
      final tombstone = mirrors().last;
      expect(tombstone.deleted, isTrue);
      expect(tombstone.data['deleted'], isTrue);
      expect(tombstone.data['participants'], isEmpty);
      expect(tombstone.data['finalScoreboard'], isNull);
    });

    test('hesapsız sahip: paylaşım duraklatılır, hiçbir şey yazılmaz',
        () async {
      final (sessionId, _, _) = await sharedGame();
      currentUser = null;
      await service.refreshSession(sessionId);
      expect(syncGateway.pushed, isEmpty);
      expect(sharingGateway.tags, isEmpty);
    });

    test('engel / etiketlenmeyi kapatma / günlük sınır etiketi engeller',
        () async {
      final (sessionId, _, _) = await sharedGame();
      sharingGateway.blocks.add(blockIdFor('friend', 'owner'));
      await service.refreshSession(sessionId);
      expect(sharingGateway.tags, isEmpty, reason: 'engellenen etiketleyemez');

      sharingGateway.blocks.clear();
      sharingGateway.blocks.add(blockIdFor('owner', 'friend'));
      await service.refreshSession(sessionId);
      expect(sharingGateway.tags, isEmpty, reason: 'engellenen etiketlenemez');

      sharingGateway.blocks.clear();
      sharingGateway.taggableByUid['friend'] = false;
      await service.refreshSession(sessionId);
      expect(sharingGateway.tags, isEmpty, reason: 'etiketlenme kapalı');

      sharingGateway.taggableByUid['friend'] = true;
      for (var i = 0; i < dailyTagLimit; i++) {
        sharingGateway.tags['eski$i'] = GameTag(
          id: 'eski$i',
          sessionId: 'eski-oyun-$i',
          ownerUid: 'owner',
          taggedUid: 'friend',
          gameType: 'PISTI',
          status: TagStatus.accepted,
          createdAt: DateTime(2026, 12, 28, 9).millisecondsSinceEpoch,
          updatedAt: 0,
        );
      }
      await service.refreshSession(sessionId);
      expect(sharingGateway.tags, hasLength(dailyTagLimit),
          reason: 'günde en fazla 5 yeni etiket');
    });

    test('reddedilen etiket aynı oyunda tekrar gönderilmez', () async {
      final (sessionId, _, _) = await sharedGame();
      await service.refreshSession(sessionId);
      final tag = sharingGateway.tags.values.single;
      await sharingGateway.updateTagStatus(tag.id, TagStatus.rejected, 2);
      await service.refreshSession(sessionId);
      expect(sharingGateway.tags, hasLength(1));
      expect(sharingGateway.tags.values.single.status, TagStatus.rejected);
    });

    test('izleyici kabul/kaldırma geçişleri servisten geçer', () async {
      final tag = GameTag(
        id: 's_friend',
        sessionId: 's',
        ownerUid: 'owner',
        taggedUid: 'friend',
        gameType: 'PISTI',
        status: TagStatus.pending,
        createdAt: 1,
        updatedAt: 1,
      );
      sharingGateway.tags[tag.id] = tag;
      await service.respondToTag(tag, TagStatus.removed);
      expect(sharingGateway.tags[tag.id]!.status, TagStatus.pending,
          reason: 'bekleyen etiket doğrudan kaldırılamaz');
      await service.respondToTag(tag, TagStatus.accepted);
      expect(sharingGateway.tags[tag.id]!.status, TagStatus.accepted);
      await service.respondToTag(
          sharingGateway.tags[tag.id]!, TagStatus.removed);
      expect(sharingGateway.tags[tag.id]!.status, TagStatus.removed);
    });

    test('kuyruk zehirlenmez: reddedilen kayıt düşer, diğerleri gider',
        () async {
      final engine = SyncEngine(db, syncGateway, deviceId: 'd');
      syncGateway.deniedSyncId = 'kotu';
      await engine.enqueue([
        const SyncRecord(
            syncId: 'iyi1',
            entityType: SyncEntity.tag,
            data: {},
            updatedAt: 1,
            deviceId: 'd'),
        const SyncRecord(
            syncId: 'kotu',
            entityType: SyncEntity.tag,
            data: {},
            updatedAt: 1,
            deviceId: 'd'),
        const SyncRecord(
            syncId: 'iyi2',
            entityType: SyncEntity.tag,
            data: {},
            updatedAt: 1,
            deviceId: 'd'),
      ], ownerUid: 'owner');
      final sent = await engine.flushOutbox('owner');
      expect(sent, 2);
      expect(await engine.pendingCount(), 0);
    });
  });

  group('Firestore kuralları (§6.3 senaryo 1-5, metin denetimi)', () {
    final rules = File('firestore.rules').readAsStringSync();

    test('1: başkasının users ağacı kapalı', () {
      expect(rules, contains('match /players/{syncId}'));
      expect(rules, contains('allow read, delete: if isOwner(uid);'));
      expect(rules, contains("!('email' in request.resource.data)"));
    });

    test('2: codes listelenemez, kartı yalnız sahibi tazeler', () {
      expect(rules, contains('match /codes/{code}'));
      expect(rules, contains('allow list: if false;'));
      expect(rules, contains('resource.data.uid == request.auth.uid'));
      expect(rules, contains('validCodeCard()'));
    });

    test('3: katılımcı olmayan ayna okuyamaz, izleyici yazamaz', () {
      expect(rules, contains('hasAcceptedTag(id, resource.data.ownerUid)'));
      expect(rules, contains("get(tagPath).data.status == 'accepted'"));
      // Yazma yalnız sahip: create/update ownerUid eşleşmesi ister.
      expect(
          rules, contains('allow create: if signedIn() && validSharedDoc();'));
      expect(
          rules,
          contains(
              'resource.data.ownerUid == request.auth.uid\n        && validSharedDoc()'));
      expect(rules, contains('d.ownerUid == request.auth.uid'));
      // Eller de yalnız sahip yazar, geri alınmış aynada okuma kapalı.
      expect(rules, contains('parentDoc().deleted == false'));
    });

    test('4: etiketi yalnız etiketlenen kabul/reddeder, kabul öncesi gizli',
        () {
      expect(rules, contains('resource.data.taggedUid == request.auth.uid'));
      expect(
          rules, contains(".affectedKeys().hasOnly(['status', 'updatedAt'])"));
      expect(rules,
          contains("request.resource.data.status in ['accepted', 'rejected']"));
      // Etiket belgesinde skor alanı şema kilidiyle yok.
      expect(rules, isNot(contains("'participants', 'ownerUid', 'taggedUid'")));
    });

    test('6: var olmayan belge yoklaması reddedilmez (etiket akışı)', () {
      // Oluşturma öncesi getTag/isBlocked/profil yoklamaları belge
      // yokken permission-denied dönerse etiket hiç oluşmaz.
      final nullGets = 'resource == null'.allMatches(rules).length;
      expect(nullGets, greaterThanOrEqualTo(4));
      expect(rules, contains('match /tags/{tagId}'));
      expect(rules, contains('match /blocks/{blockId}'));
    });

    test('5: şema dışı alan / aşırı boyut reddi + kötüye kullanım', () {
      expect(rules, contains('d.keys().hasOnly(sharedFields())'));
      expect(rules, contains('d.participants.size() <= 32'));
      expect(rules, contains('d.scores.size() <= 32'));
      // Engel iki yönde + etiketlenmeyi kapatma + deterministik kimlik.
      expect(
          rules, contains("blocks/\$(d.taggedUid + '_' + request.auth.uid)"));
      expect(
          rules, contains("blocks/\$(request.auth.uid + '_' + d.taggedUid)"));
      expect(rules,
          contains("get(targetPath).data.get('taggable', true) == true"));
      expect(rules, contains("tagId == d.sessionId + '_' + d.taggedUid"));
      expect(rules, contains("d.status == 'pending'"));
    });
  });

  group('paylaşım UI', () {
    late AppDatabase db;
    late _FakeSharingGateway gateway;
    late SharingService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      gateway = _FakeSharingGateway();
      service = SharingService(
        db: db,
        engine: SyncEngine(db, _FakeSyncGateway(), deviceId: 'd'),
        gateway: gateway,
        profileService: _FakeProfileService(),
        prefs: prefs,
        currentUser: () =>
            const AccountUser(uid: 'friend', displayName: 'Arkadaş'),
      );
    });

    tearDown(() => db.close());

    Future<void> pump(WidgetTester tester, Widget home,
        {AccountUser? user =
            const AccountUser(uid: 'friend', displayName: 'Arkadaş')}) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            firebaseReadyProvider
                .overrideWith(() => FirebaseReadyNotifier(true)),
            accountServiceProvider.overrideWithValue(_FakeAccountService(user)),
            sharingGatewayProvider.overrideWithValue(gateway),
            sharingServiceProvider.overrideWithValue(service),
          ],
          child: MaterialApp(
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: home,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets(
        'etiketler: kabul öncesi yalnız sahip/oyun/tarih, kabul çalışır',
        (tester) async {
      final tag = GameTag(
        id: 's1_friend',
        sessionId: 's1',
        ownerUid: 'owner',
        taggedUid: 'friend',
        gameType: 'PISTI',
        ownerName: 'Sahip Kişi',
        ownerUsername: 'sahip',
        status: TagStatus.pending,
        createdAt: DateTime(2026, 12, 28, 20).millisecondsSinceEpoch,
        updatedAt: 0,
      );
      gateway.tags[tag.id] = tag;
      await pump(tester, const TagsScreen());
      expect(find.textContaining('@sahip'), findsWidgets);
      expect(find.textContaining('Sahip Kişi'), findsNothing);
      expect(find.textContaining('Kabul edene kadar skorlar'), findsOneWidget);
      expect(find.byKey(ValueKey('tag-accept-${tag.id}')), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('tag-accept-${tag.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(gateway.tags[tag.id]!.status, TagStatus.accepted);
    });

    testWidgets(
        'biten katıldığım oyun ana ekranda yok, Etiketler final bölümünde',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      GameTag acceptedTag(String sessionId, String gameType, int createdAt) =>
          GameTag(
            id: '${sessionId}_friend',
            sessionId: sessionId,
            ownerUid: 'owner',
            taggedUid: 'friend',
            gameType: gameType,
            ownerName: 'Sahip Kişi',
            status: TagStatus.accepted,
            createdAt: createdAt,
            updatedAt: createdAt,
          );
      SharedSessionView shared(
              String sessionId, String gameType, String status) =>
          SharedSessionView(
            id: sessionId,
            ownerUid: 'owner',
            ownerName: 'Sahip Kişi',
            gameType: gameType,
            status: status,
            participants: const [
              SharedParticipant(
                  name: 'Sahip', colorIndex: 0, seatOrder: 0, total: 10),
              SharedParticipant(
                  name: 'Arkadaş', colorIndex: 1, seatOrder: 1, total: 5),
            ],
            roundCount: 1,
            createdAt: 1,
            updatedAt: 2,
            finishedAt: status == 'FINISHED' ? 2 : null,
            finalScoreboard: status == 'FINISHED'
                ? const [
                    FinalScoreEntry(
                        name: 'Sahip', total: 10, rank: 1, winner: true),
                    FinalScoreEntry(name: 'Arkadaş', total: 5, rank: 2),
                  ]
                : null,
          );

      final active = acceptedTag('active-session', 'PISTI', 2);
      final finished = acceptedTag('finished-session', 'TAVLA', 1);
      gateway.tags[active.id] = active;
      gateway.tags[finished.id] = finished;
      gateway.sharedViews[active.sessionId] =
          shared(active.sessionId, active.gameType, 'ACTIVE');
      gateway.sharedViews[finished.sessionId] =
          shared(finished.sessionId, finished.gameType, 'FINISHED');

      await pump(
        tester,
        const Scaffold(
          body: SingleChildScrollView(child: JoinedGamesSection()),
        ),
      );
      expect(find.text('Katıldığım oyunlar'), findsOneWidget);
      expect(
          find.byKey(const ValueKey('joined-active-session')), findsOneWidget);
      expect(
          find.byKey(const ValueKey('joined-finished-session')), findsNothing);
      expect(find.textContaining('Bitti'), findsNothing);

      await pump(tester, const TagsScreen());
      expect(find.text('Kabul ettiklerin'), findsOneWidget);
      expect(find.text('Biten oyunlar'), findsOneWidget);
      expect(find.byKey(ValueKey('tag-${active.id}')), findsOneWidget);
      expect(find.byKey(ValueKey('tag-${finished.id}')), findsOneWidget);
      expect(find.text('Bitti · Final skor tablosu'), findsOneWidget);
      expect(find.text('Kabul etti · canlı izliyor'), findsOneWidget);
    });

    testWidgets('kurulum kartı: bağlı oyuncuda varsayılan açık, yoksa gizli',
        (tester) async {
      bool? changed;
      await pump(
        tester,
        Scaffold(
          body: SharingSetupCard(
            selectedPlayers: const [
              PlayerRecord(
                  id: 1,
                  firstName: 'Arkadaş',
                  // Test kullanıcısı 'friend'; bağlı oyuncu başkası olmalı
                  // (kendi bağlı oyuncusu paylaşım kartını açmaz).
                  linkedUid: 'baskasi',
                  linkedUsername: 'arkadas'),
            ],
            sharing: true,
            onChanged: (v) => changed = v,
          ),
        ),
      );
      expect(find.text('Skorları bağlı oyuncularla paylaş'), findsOneWidget);
      final tile = tester.widget<SwitchListTile>(
          find.byKey(const ValueKey('sharing-setup-switch')));
      expect(tile.value, isTrue);
      await tester.tap(find.byKey(const ValueKey('sharing-setup-switch')));
      expect(changed, isFalse);

      await pump(
        tester,
        const Scaffold(
          body: SharingSetupCard(
            selectedPlayers: [PlayerRecord(id: 2, firstName: 'Manuel')],
            sharing: true,
            onChanged: _noop,
          ),
        ),
      );
      expect(find.text('Skorları bağlı oyuncularla paylaş'), findsNothing);
    });

    testWidgets('kurulum kartı hesapsızda giriş gerektiğini belirtir',
        (tester) async {
      await pump(
        tester,
        const Scaffold(
          body: SharingSetupCard(
            selectedPlayers: [
              PlayerRecord(
                  id: 1,
                  firstName: 'Arkadaş',
                  linkedUid: 'friend',
                  linkedUsername: 'arkadas'),
            ],
            sharing: true,
            onChanged: _noop,
          ),
        ),
        user: null,
      );
      expect(find.textContaining('Google ile giriş gerekli'), findsOneWidget);
    });

    testWidgets(
        'izleyici ekranı salt okunur: toplamlar + final tablo, giriş alanı yok',
        (tester) async {
      final tag = GameTag(
        id: 's1_friend',
        sessionId: 's1',
        ownerUid: 'owner',
        taggedUid: 'friend',
        gameType: 'PISTI',
        ownerName: 'Sahip Kişi',
        status: TagStatus.accepted,
        createdAt: 1,
        updatedAt: 1,
      );
      gateway.sharedView = const SharedSessionView(
        id: 's1',
        ownerUid: 'owner',
        ownerName: 'Sahip Kişi',
        gameType: 'PISTI',
        status: 'FINISHED',
        participants: [
          SharedParticipant(
              name: 'Sahip', colorIndex: 0, seatOrder: 0, total: 151),
          SharedParticipant(
              name: 'Arkadaş',
              username: 'arkadas',
              uid: 'friend',
              colorIndex: 1,
              seatOrder: 1,
              total: 90),
        ],
        roundCount: 3,
        createdAt: 1,
        updatedAt: 2,
        finishedAt: 2,
        finalScoreboard: [
          FinalScoreEntry(name: 'Sahip', total: 151, rank: 1, winner: true),
          FinalScoreEntry(name: 'Arkadaş', total: 90, rank: 2),
        ],
      );
      gateway.sharedRounds = const [
        SharedRoundView(
          id: 'r1',
          roundIndex: 1,
          scores: [(name: 'Sahip', points: 51), (name: 'Arkadaş', points: 30)],
          penalties: [],
          createdAt: 1,
        ),
      ];
      await pump(tester, SharedGameScreen(tag: tag));
      expect(find.text('Final skor tablosu'), findsOneWidget);
      expect(find.text('151'), findsWidgets);
      expect(find.textContaining('Salt okunur'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const ValueKey('shared-leave')), findsOneWidget);
    });

    testWidgets('geri alınmış paylaşım izleyicide sona erdi görünür',
        (tester) async {
      final tag = GameTag(
        id: 's1_friend',
        sessionId: 's1',
        ownerUid: 'owner',
        taggedUid: 'friend',
        gameType: 'PISTI',
        status: TagStatus.accepted,
        createdAt: 1,
        updatedAt: 1,
      );
      gateway.sharedView = const SharedSessionView(
        id: 's1',
        ownerUid: 'owner',
        gameType: 'PISTI',
        status: 'ACTIVE',
        participants: [],
        roundCount: 0,
        createdAt: 1,
        updatedAt: 2,
        deleted: true,
      );
      await pump(tester, SharedGameScreen(tag: tag));
      expect(find.text('Paylaşım sona erdi'), findsOneWidget);
    });
  });
}

void _noop(bool _) {}
