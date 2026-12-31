import 'dart:async';
import 'dart:io';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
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
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sunucu kuralını taklit eden geçit: gizlilik kilidine uymayan
/// ayna (gerçek ad ownerName / ownerPhotoUrl) permission-denied
/// alır. [rejectMirrors] açıkken bütün aynalar reddedilir
/// (31 Ara bildirimi: final aynası düşüyor, oyun karşıda aktif).
class _RuleSyncGateway implements SyncGateway {
  final pushed = <SyncRecord>[];
  bool rejectMirrors = false;
  int mirrorAttempts = 0;

  @override
  Future<void> push(String uid, List<SyncRecord> records) async {
    for (final r in records) {
      if (r.entityType != SyncEntity.sharedSession) continue;
      mirrorAttempts++;
      final payload = sanitizeSharedPayload(r.entityType, r.data,
          nowMs: DateTime.now().millisecondsSinceEpoch);
      final ownerName = payload['ownerName'];
      if (rejectMirrors ||
          payload.containsKey('ownerPhotoUrl') ||
          (ownerName != null &&
              !RegExp(r'^@[a-z0-9_]{3,20}$').hasMatch(ownerName as String))) {
        throw Exception('[cloud_firestore/permission-denied] denied');
      }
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

  @override
  Future<GameTag?> getTag(String tagId) async => tags[tagId];
  @override
  Future<void> createTag(GameTag tag) async => tags[tag.id] = tag;
  @override
  Future<void> updateTagStatus(String tagId, TagStatus s, int at) async {}
  @override
  Stream<List<GameTag>> watchTagsForTagged(String uid) =>
      Stream.value(const []);
  @override
  Stream<List<GameTag>> watchTagsForSession(String s, String o) =>
      Stream.value(const []);
  @override
  Future<List<GameTag>> tagsFromTo(String o, String t) async => const [];
  @override
  Future<bool> isBlocked(String a, String b) async => false;
  @override
  Future<void> setBlocked(BlockRecord r, {required bool blocked}) async {}
  @override
  Stream<List<BlockRecord>> watchBlocks(String uid) => Stream.value(const []);
  @override
  Stream<SharedSessionView?> watchSharedSession(String id) =>
      Stream.value(null);
  @override
  Stream<List<SharedRoundView>> watchSharedRounds(String id) =>
      Stream.value(const []);
  @override
  Future<bool?> profileTaggable(String uid) async => true;
}

class _NeverSharingGateway extends _FakeSharingGateway {
  final controller = StreamController<SharedSessionView?>.broadcast();

  @override
  Stream<SharedSessionView?> watchSharedSession(String id) => controller.stream;
}

class _FakeAccountService implements AccountService {
  @override
  Stream<AccountUser?> watchUser() =>
      Stream.value(const AccountUser(uid: 'friend'));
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

class _FakeProfileService implements ProfileService {
  bool failLoad = false;

  @override
  Future<UserProfile?> loadProfile(String uid) async {
    if (failLoad) throw Exception('[cloud_firestore/unavailable] offline');
    return UserProfile(uid: uid, username: 'sahip', code: 'CT-ABC234');
  }

  @override
  Future<bool> isUsernameAvailable(String username) async => true;
  @override
  Future<UserProfile> claimProfile({
    required AccountUser user,
    required String username,
    required bool searchable,
  }) async =>
      (await loadProfile(user.uid))!;
  @override
  Future<UserProfile> changeUsername({
    required UserProfile profile,
    required String newUsername,
  }) async =>
      profile.copyWith(username: newUsername);
  @override
  Future<void> setSearchable(UserProfile p, bool v) async {}
  @override
  Future<void> setTaggable(UserProfile p, bool v) async {}
  @override
  Future<List<UserProfile>> searchByUsername(String q,
          {required String selfUid}) async =>
      const [];
  @override
  Future<UserProfile> resolveCode(String code) async =>
      throw const ProfileException(ProfileError.codeNotFound);
}

void main() {
  group('payload iyileştirme (kural kilidi)', () {
    test('eski istemci final aynası kurala uydurulur, final tablo korunur', () {
      final now = DateTime(2026, 12, 31, 14).millisecondsSinceEpoch;
      final payload = sanitizeSharedPayload(
        SyncEntity.sharedSession,
        {
          'ownerUid': 'owner',
          'ownerName': 'Ercan Ilman', // eski istemci: gerçek ad
          'ownerPhotoUrl': 'https://example.com/foto.jpg', // şema dışı
          'ownerUsername': 'sahip',
          'gameType': 'PISTI',
          'gameName': 'Çok Uzun Oyun Adı ' * 10,
          'status': 'FINISHED',
          'participants': [
            for (var i = 0; i < 40; i++)
              {'name': 'Oyuncu $i', 'total': i, 'seatOrder': i},
          ],
          'participantUids': [for (var i = 0; i < 40; i++) 'uid$i'],
          'roundCount': 3,
          'createdAt': now - 1000,
          'updatedAt': now + 60 * 60 * 1000, // saat kayması: 1 saat ileri
          'finishedAt': now,
          'deleted': false,
          'finalScoreboard': {
            'finishedAt': now,
            'ranking': [
              {'name': 'Sahip', 'total': 151, 'rank': 1, 'winner': true},
              {'name': 'Arkadaş', 'total': 90, 'rank': 2, 'winner': false},
            ],
          },
          'deviceId': 'd' * 100,
          'schemaVersion': 1,
        },
        nowMs: now,
      );
      expect(payload.containsKey('ownerPhotoUrl'), isFalse);
      expect(payload['ownerName'], '@sahip');
      expect(payload['status'], 'FINISHED');
      expect((payload['participants'] as List), hasLength(32));
      expect((payload['participantUids'] as List), hasLength(32));
      expect((payload['gameName'] as String).runes.length, 80);
      expect((payload['deviceId'] as String).length, 64);
      expect(payload['updatedAt'], now);
      final board = payload['finalScoreboard'] as Map;
      expect((board['ranking'] as List), hasLength(2));
      const sharedFields = {
        'ownerUid',
        'ownerName',
        'ownerUsername',
        'gameType',
        'gameName',
        'status',
        'participants',
        'participantUids',
        'roundCount',
        'createdAt',
        'updatedAt',
        'finishedAt',
        'deleted',
        'finalScoreboard',
        'deviceId',
        'schemaVersion',
      };
      expect(payload.keys.toSet().difference(sharedFields), isEmpty);
    });

    test('handle türetilemezse ownerName yazılmaz, ayna yine geçerli', () {
      expect(validOwnerHandle('Ercan Ilman', null), isNull);
      expect(validOwnerHandle('@', ''), isNull);
      expect(validOwnerHandle('@Sahip', 'sahip'), '@sahip');
      expect(validOwnerHandle('@sahip', null), '@sahip');
      final payload = sanitizeSharedPayload(
        SyncEntity.sharedSession,
        {
          'ownerUid': 'owner',
          'ownerName': 'Ercan Ilman',
          'gameType': 'PISTI',
          'status': 'FINISHED',
          'participants': const [],
          'participantUids': const ['friend'],
          'roundCount': 1,
          'createdAt': 1,
          'updatedAt': 2,
          'deleted': false,
          'finalScoreboard': {'finishedAt': 2, 'ranking': const []},
          'schemaVersion': 1,
        },
        nowMs: 100,
      );
      expect(payload.containsKey('ownerName'), isFalse);
      expect(payload['status'], 'FINISHED');
    });

    test('eski etiket/el payloadı da kural sınırlarına çekilir', () {
      final tag = sanitizeSharedPayload(
        SyncEntity.tag,
        {
          'sessionId': 's1',
          'ownerUid': 'owner',
          'taggedUid': 'friend',
          'gameType': 'PISTI',
          'ownerName': 'Ercan Ilman',
          'ownerPhotoUrl': 'https://example.com/f.jpg',
          'ownerUsername': 'sahip',
          'status': 'pending',
          'createdAt': 1,
          'updatedAt': 9999999999999,
          'schemaVersion': 1,
        },
        nowMs: 1000,
      );
      expect(tag['ownerName'], '@sahip');
      expect(tag.containsKey('ownerPhotoUrl'), isFalse);
      expect(tag['updatedAt'], 1000);

      final round = sanitizeSharedPayload(
        SyncEntity.sharedRound,
        {
          'sessionId': 's1',
          'sessionSyncId': 's1',
          'ownerUid': 'owner',
          'roundIndex': 1,
          'scores': [
            for (var i = 0; i < 40; i++) {'name': 'P$i'}
          ],
          'penalties': [
            for (var i = 0; i < 1500; i++) {'label': 'c$i'}
          ],
          'updatedAt': 5,
          'deleted': false,
          'schemaVersion': 1,
        },
        nowMs: 1000,
      );
      expect((round['scores'] as List), hasLength(32));
      expect((round['penalties'] as List), hasLength(1000));
    });
  });

  group('bitiş aynası kurtarma (iki hesap senaryosu)', () {
    late AppDatabase db;
    late _RuleSyncGateway syncGateway;
    late _FakeSharingGateway sharingGateway;
    late _FakeProfileService profileService;
    late SharingService service;
    late SessionRepository repo;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      syncGateway = _RuleSyncGateway();
      sharingGateway = _FakeSharingGateway();
      profileService = _FakeProfileService();
      service = SharingService(
        db: db,
        engine: SyncEngine(db, syncGateway, deviceId: 'test-device'),
        gateway: sharingGateway,
        profileService: profileService,
        prefs: prefs,
        currentUser: () => const AccountUser(uid: 'owner'),
      );
      repo = SessionRepository(db);
    });

    tearDown(() => db.close());

    Future<int> sharedFinishedGame() async {
      final players = PlayerRepository(db.playerDao);
      await players.addPlayer('Sahip', '');
      await players.addLinkedPlayer(const UserProfile(
        uid: 'friend',
        username: 'arkadas',
        code: 'CT-XYZ789',
      ));
      final all = await players.loadActiveOnce();
      final created = await repo.createSession(
        gameType: 'PISTI',
        playersSeatOrder: all,
        config: const {},
        sharingEnabled: true,
        sharedOwnerUid: 'owner',
      );
      final sessionId = created.$1;
      await repo.commitHand(
        sessionId: sessionId,
        roundIndex: 1,
        meta: const {},
        sessionPlayerIdByPlayerId: created.$2,
        scoresByPlayerId: {all[0].id: 151, all[1].id: 90},
      );
      await service.refreshSession(sessionId); // aktif ayna + etiket
      await repo.finishSession(sessionId);
      return sessionId;
    }

    List<SyncRecord> mirrors() => syncGateway.pushed
        .where((r) => r.entityType == SyncEntity.sharedSession)
        .toList();

    test(
        'final aynası reddedilirse kirli kalır, öne gelince yeniden '
        'gönderilir ve karşıda bitmiş görünür', () async {
      final sessionId = await sharedFinishedGame();
      expect(mirrors().last.data['status'], 'ACTIVE');
      expect(sharingGateway.tags, hasLength(1));

      // Bitiş anında ayna reddediliyor (eski istemci/kural kilidi).
      syncGateway.rejectMirrors = true;
      final attemptsBefore = syncGateway.mirrorAttempts;
      await service.refreshSession(sessionId);
      // Sınırlı yeniden deneme yapıldı ama başarı sayılmadı.
      expect(syncGateway.mirrorAttempts, greaterThan(attemptsBefore));
      expect(mirrors().last.data['status'], 'ACTIVE',
          reason: 'final aynası henüz karşıya ulaşmadı');

      // Uygulama öne gelince kirli ayna yeniden denenir.
      syncGateway.rejectMirrors = false;
      await service.refreshAllSharing(onlyDirty: true);
      final finalMirror = mirrors().last.data;
      expect(finalMirror['status'], 'FINISHED');
      expect(finalMirror['finalScoreboard'], isNotNull);

      // Karşı taraf (kabul etmiş etiketlenen) görünümü: aktif değil,
      // bitmişler bölümünde final tablosuyla.
      final view = SharedSessionView.fromJson(
        mirrors().last.syncId,
        Map<String, Object?>.from(finalMirror),
      );
      expect(view.isActiveJoinedGame, isFalse);
      expect(view.isFinishedJoinedGame, isTrue);
      expect(view.finalScoreboard, hasLength(2));

      // Kirli işareti temizlendi: tekrar deneme yazmaz.
      final pushedCount = syncGateway.pushed.length;
      await service.refreshAllSharing(onlyDirty: true);
      expect(syncGateway.pushed.length, pushedCount);
    });

    test('profil okunamazsa final aynası yine kuyruğa girer', () async {
      final sessionId = await sharedFinishedGame();
      profileService.failLoad = true;
      await service.refreshSession(sessionId);
      expect(mirrors().last.data['status'], 'FINISHED');
      expect(mirrors().last.data['finalScoreboard'], isNotNull);
    });

    test('tombstone eski özet adıyla reddedilmez', () async {
      final sessionId = await sharedFinishedGame();
      await service.refreshSession(sessionId);
      final syncId = mirrors().last.syncId;
      // Eski sürüm özeti: gerçek isim-soyisim.
      await prefs.setString(
        'shared_summary_$syncId',
        '{"gameType":"PISTI","ownerName":"Ercan Ilman",'
            '"ownerUsername":"sahip","createdAt":1}',
      );
      await repo.setSharing(sessionId, enabled: false, ownerUid: 'owner');
      await service.refreshSession(sessionId);
      final tombstone = mirrors().last;
      expect(tombstone.deleted, isTrue);
      expect(tombstone.data['ownerName'], '@sahip');
    });
  });

  group('izleyici sonsuz loading', () {
    test('ilk olay gelmezse zaman aşımı hatası düşer', () async {
      final never = StreamController<SharedSessionView?>();
      addTearDown(never.close);
      await expectLater(
        withFirstEventTimeout(never.stream, const Duration(milliseconds: 50)),
        emitsError(isA<TimeoutException>()),
      );
    });

    test('ilk olaydan sonra sessizlik hata üretmez', () async {
      final controller = StreamController<int>();
      addTearDown(controller.close);
      final events = <int>[];
      final sub = withFirstEventTimeout(
              controller.stream, const Duration(milliseconds: 50))
          .listen(events.add);
      addTearDown(sub.cancel);
      controller.add(1);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      controller.add(2);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(events, [1, 2]);
    });

    testWidgets(
        'akış hiç emit etmezse loading takılmaz, hata + yeniden dene çıkar',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final gateway = _NeverSharingGateway();
      addTearDown(gateway.controller.close);
      const tag = GameTag(
        id: 's1_friend',
        sessionId: 's1',
        ownerUid: 'owner',
        taggedUid: 'friend',
        gameType: 'PISTI',
        status: TagStatus.accepted,
        createdAt: 1,
        updatedAt: 1,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            firebaseReadyProvider
                .overrideWith(() => FirebaseReadyNotifier(true)),
            accountServiceProvider.overrideWithValue(_FakeAccountService()),
            sharingGatewayProvider.overrideWithValue(gateway),
          ],
          child: const MaterialApp(
            locale: Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SharedGameScreen(tag: tag),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      // Önce loading; zaman aşımı (15sn) dolunca hata durumuna düşer,
      // Riverpod retry'ı bunu tekrar loading'e çevirmez.
      expect(find.byKey(const ValueKey('shared-retry')), findsNothing);
      await tester.pump(const Duration(seconds: 16));
      await tester.pump();
      expect(find.text('İçerik yüklenemedi.'), findsOneWidget);
      expect(find.byKey(const ValueKey('shared-retry')), findsOneWidget);
      expect(find.text('Yeniden dene'), findsOneWidget);
    });
  });

  group('kural metni', () {
    test('ayna/el yoklaması ve etiket temizliği kurallarda', () {
      final rules = File('firestore.rules').readAsStringSync();
      // Var olmayan ayna: resource null hatası yerine boş sonuç.
      expect(rules, contains('match /sharedSessions/{id}'));
      final sharedSection =
          rules.substring(rules.indexOf('match /sharedSessions/{id}'));
      expect(sharedSection, contains('resource == null'));
      // Sahip etikette eski ad/fotoğrafı temizleyebilir ama
      // fotoğrafı yeniden yazamaz.
      expect(rules, contains("'ownerPhotoUrl', 'updatedAt'"));
      expect(rules, contains("!('ownerPhotoUrl' in request.resource.data)"));
      // Gizlilik kilidi duruyor.
      expect(rules, contains(r"@[a-z0-9_]{3,20}"));
    });
  });
}
