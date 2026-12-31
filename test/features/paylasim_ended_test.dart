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
import 'package:cetele/core/sync/sync_service.dart' show SyncStatus;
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

/// Bulut deposu taklidi: paylaşım aynası belgelerini syncId ile tutar,
/// son yazan kazanır (Firestore set semantiği).
class _StoreSyncGateway implements SyncGateway {
  final pushed = <SyncRecord>[];
  final mirrors = <String, Map<String, Object?>>{};

  /// Belirli bir kaydın gönderimini geciktirir (yarış simülasyonu).
  bool Function(SyncRecord record)? delayWhen;
  Duration delay = const Duration(milliseconds: 120);

  @override
  Future<void> push(String uid, List<SyncRecord> records) async {
    if (delayWhen != null && records.any(delayWhen!)) {
      await Future<void>.delayed(delay);
    }
    for (final r in records) {
      pushed.add(r);
      if (r.entityType == SyncEntity.sharedSession) {
        mirrors[r.syncId] = Map<String, Object?>.from(r.data);
      }
    }
  }

  @override
  Future<List<SyncRecord>> pullAll(String uid) async => const [];

  @override
  Future<void> deleteUserTree(String uid) async {}

  List<SyncRecord> get mirrorRecords =>
      pushed.where((r) => r.entityType == SyncEntity.sharedSession).toList();
}

class _FakeSharingGateway implements SharingGateway {
  final tags = <String, GameTag>{};
  Stream<SharedSessionView?> Function(String id)? watchShared;

  @override
  Future<GameTag?> getTag(String tagId) async => tags[tagId];
  @override
  Future<void> createTag(GameTag tag) async => tags[tag.id] = tag;
  @override
  Future<void> updateTagStatus(String tagId, TagStatus s, int at) async {
    final tag = tags[tagId];
    if (tag != null) tags[tagId] = tag.copyWith(status: s, updatedAt: at);
  }

  @override
  Stream<List<GameTag>> watchTagsForTagged(String uid) =>
      Stream.value(tags.values.where((t) => t.taggedUid == uid).toList());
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
      watchShared?.call(id) ?? Stream.value(null);
  @override
  Stream<List<SharedRoundView>> watchSharedRounds(String id) =>
      Stream.value(const []);
  @override
  Future<bool?> profileTaggable(String uid) async => true;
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
  @override
  Future<UserProfile?> loadProfile(String uid) async =>
      UserProfile(uid: uid, username: 'ercan', code: 'CT-ABC234');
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
  late AppDatabase db;
  late _StoreSyncGateway syncGateway;
  late _FakeSharingGateway sharingGateway;
  late SyncEngine engine;
  late SharingService service;
  late SessionRepository repo;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    syncGateway = _StoreSyncGateway();
    sharingGateway = _FakeSharingGateway();
    engine = SyncEngine(db, syncGateway, deviceId: 'test-device');
    service = SharingService(
      db: db,
      engine: engine,
      gateway: sharingGateway,
      profileService: _FakeProfileService(),
      prefs: prefs,
      currentUser: () => const AccountUser(uid: 'owner'),
    );
    repo = SessionRepository(db);
  });

  tearDown(() => db.close());

  /// Sahip (ercan) Americano/Küt oyunu kurar, bağlı arkadaş etiketlenir
  /// ve kabul eder. Dönen: (sessionId, syncId).
  Future<(int, String)> acceptedSharedGame() async {
    final players = PlayerRepository(db.playerDao);
    await players.addPlayer('ercan', '');
    await players.addLinkedPlayer(const UserProfile(
      uid: 'friend',
      username: 'arkadas',
      code: 'CT-XYZ789',
    ));
    final all = await players.loadActiveOnce();
    final created = await repo.createSession(
      gameType: 'KUT',
      playersSeatOrder: all,
      config: const {},
      sharingEnabled: true,
      sharedOwnerUid: 'owner',
    );
    await service.refreshSession(created.$1);
    final syncId = syncGateway.mirrorRecords.last.syncId;
    final tag = sharingGateway.tags.values.single;
    expect(tag.sessionId, syncId);
    expect(tag.status, TagStatus.pending);
    await sharingGateway.updateTagStatus(
        tag.id, TagStatus.accepted, tag.updatedAt + 1);
    return (created.$1, syncId);
  }

  group('kabul edilmiş etiket ama Sharing ended (31 Ara bildirimi)', () {
    test('ayna + etiket kimliği tutarlı, katılımcı uid aynada', () async {
      final (_, syncId) = await acceptedSharedGame();
      final mirror = syncGateway.mirrors[syncId]!;
      expect(mirror['deleted'], isFalse);
      expect(mirror['participantUids'], contains('friend'));
      expect(sharingGateway.tags.values.single.status, TagStatus.accepted);
    });

    test(
        'eski tombstone aynası sahip uygulamayı açınca (tam tazeleme) '
        'yeniden canlı yazılır; kirli işareti olmasa bile', () async {
      final (sessionId, syncId) = await acceptedSharedGame();
      // Ayna bir şekilde tombstone oldu (yarış/eski istemci), kirli
      // işareti de yok: onlyDirty bunu görmez.
      syncGateway.mirrors[syncId] = {
        ...syncGateway.mirrors[syncId]!,
        'deleted': true,
        'participants': const [],
        'participantUids': const [],
      };
      final pushedBefore = syncGateway.pushed.length;
      await service.refreshAllSharing(onlyDirty: true);
      expect(syncGateway.mirrors[syncId]!['deleted'], isTrue,
          reason: 'onlyDirty tombstone aynayı iyileştirmez (kanıt)');
      expect(syncGateway.pushed.length, pushedBefore);

      // Sahip açılışı: tam tazeleme aynayı yeniden yazar.
      await service.refreshAllSharing();
      final healed = syncGateway.mirrors[syncId]!;
      expect(healed['deleted'], isFalse);
      expect(healed['participantUids'], contains('friend'));
      expect(sessionId, isPositive);
    });

    test(
        'hiç paylaşılmamış oyunun her değişikliği tombstone belgesi '
        'yaratmaz', () async {
      final players = PlayerRepository(db.playerDao);
      await players.addPlayer('ercan', '');
      await players.addPlayer('Misafir', '');
      final all = await players.loadActiveOnce();
      final created = await repo.createSession(
        gameType: 'KUT',
        playersSeatOrder: all,
        config: const {},
      );
      await service.refreshSession(created.$1);
      expect(syncGateway.mirrorRecords, isEmpty,
          reason: 'özel oyun sharedSessions belgesi üretmemeli');
    });

    test(
        'paylaşım tazelenince oturum senkron kaydı da taze damgayla '
        'gider; bayat sharingEnabled=false kaydı aynayı öldüremez', () async {
      final (sessionId, syncId) = await acceptedSharedGame();
      final sessionRecords = syncGateway.pushed
          .where(
              (r) => r.entityType == SyncEntity.session && r.syncId == syncId)
          .toList();
      expect(sessionRecords, isNotEmpty,
          reason: 'sharingEnabled bulut oturum kaydına hemen yazılmalı');
      final fresh = sessionRecords.last;
      expect(fresh.data['sharingEnabled'], isTrue);
      expect(fresh.data['sharedOwnerUid'], 'owner');
      expect(fresh.updatedAt,
          greaterThan(DateTime.now().millisecondsSinceEpoch - 60000));

      // Başka cihazdan bayat kayıt (paylaşım kapalı, eski damga)
      // gelirse uygulanmaz, tombstone kuyruğa girmez.
      final pushedBefore = syncGateway.pushed.length;
      await engine.applyRemote([
        SyncRecord(
          syncId: syncId,
          entityType: SyncEntity.session,
          updatedAt: fresh.updatedAt - 1000,
          deviceId: 'other-device',
          data: {
            ...fresh.data,
            'sharingEnabled': false,
          },
        ),
      ]);
      final session = await (db.select(db.gameSessions)
            ..where((s) => s.id.equals(sessionId)))
          .getSingle();
      expect(session.sharingEnabled, isTrue);
      await engine.flushOutbox('owner');
      expect(
        syncGateway.pushed
            .skip(pushedBefore)
            .where((r) => r.entityType == SyncEntity.sharedSession),
        isEmpty,
      );
      expect(syncGateway.mirrors[syncId]!['deleted'], isFalse);
    });

    test(
        'eşzamanlı flush yarışı: senkron flushı geciken eski '
        'tombstoneu, paylaşım flushının yeni canlı aynasından sonra '
        'yazıp aynayı öldüremez', () async {
      final (_, syncId) = await acceptedSharedGame();
      final liveMirror = syncGateway.mirrorRecords.last;
      final tombstone = SyncRecord(
        syncId: syncId,
        entityType: SyncEntity.sharedSession,
        updatedAt: liveMirror.updatedAt + 1,
        deviceId: 'test-device',
        deleted: true,
        data: {
          ...liveMirror.data,
          'deleted': true,
          'participants': const [],
          'participantUids': const [],
        },
      );
      // Geri alma tombstoneu kuyrukta; senkron flushı gönderirken
      // ağda gecikiyor.
      await engine.enqueue([tombstone], ownerUid: 'owner');
      syncGateway.delayWhen =
          (r) => r.entityType == SyncEntity.sharedSession && r.deleted;
      final syncFlush = engine.flushOutbox('owner');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      // Bu sırada sahip paylaşımı geri açar: canlı ayna kuyruğa girer
      // (bekleyen tombstone satırını değiştirir) ve kendi flushını yapar.
      await engine.enqueue([
        SyncRecord(
          syncId: syncId,
          entityType: SyncEntity.sharedSession,
          updatedAt: liveMirror.updatedAt + 2,
          deviceId: 'test-device',
          data: liveMirror.data,
        ),
      ], ownerUid: 'owner');
      final sharingFlush = engine.flushOutbox('owner');
      await Future.wait([syncFlush, sharingFlush]);
      expect(syncGateway.mirrors[syncId]!['deleted'], isFalse,
          reason: 'son durum açık; geciken tombstone aynayı öldürmemeli');
      expect(
          syncGateway.mirrors[syncId]!['participantUids'], contains('friend'));
    });

    test(
        'senkron sonrası tazeleme kararı: synced tam iyileştirir, '
        'needsChoice dokunmaz, hata yalnız kirliyi dener', () async {
      final (_, syncId) = await acceptedSharedGame();
      syncGateway.mirrors[syncId] = {
        ...syncGateway.mirrors[syncId]!,
        'deleted': true,
        'participants': const [],
        'participantUids': const [],
      };
      // Yabancı yerel veri seçimi beklenirken hiçbir şey yazılmaz.
      await refreshSharingAfterSync(service, SyncStatus.needsChoice);
      expect(syncGateway.mirrors[syncId]!['deleted'], isTrue);
      // Senkron hatasında yalnız kirli aynalar (bu ayna kirli değil).
      await refreshSharingAfterSync(service, SyncStatus.error);
      expect(syncGateway.mirrors[syncId]!['deleted'], isTrue);
      // Başarılı senkron sonrası tam tazeleme aynayı iyileştirir.
      await refreshSharingAfterSync(service, SyncStatus.synced, force: true);
      expect(syncGateway.mirrors[syncId]!['deleted'], isFalse);
      expect(
          syncGateway.mirrors[syncId]!['participantUids'], contains('friend'));
    });
  });

  group('izleyici ekranı ayrımı', () {
    const tag = GameTag(
      id: 's1_friend',
      sessionId: 's1',
      ownerUid: 'owner',
      taggedUid: 'friend',
      gameType: 'KUT',
      status: TagStatus.accepted,
      createdAt: 1,
      updatedAt: 1,
    );

    Future<void> pumpScreen(
      WidgetTester tester,
      Stream<SharedSessionView?> stream,
    ) async {
      sharingGateway.watchShared = (_) => stream;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            firebaseReadyProvider
                .overrideWith(() => FirebaseReadyNotifier(true)),
            accountServiceProvider.overrideWithValue(_FakeAccountService()),
            sharingGatewayProvider.overrideWithValue(sharingGateway),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SharedGameScreen(tag: tag),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('ayna belgesi yoksa "owner withdrew" denmez, bekleniyor',
        (tester) async {
      await pumpScreen(tester, Stream.value(null));
      expect(find.text('Sharing ended'), findsNothing);
      expect(find.textContaining('withdrew'), findsNothing);
      expect(find.byKey(const ValueKey('shared-waiting')), findsOneWidget);
    });

    testWidgets('permission-denied "owner withdrew" sayılmaz, hata+dene',
        (tester) async {
      await pumpScreen(
        tester,
        Stream.error(Exception('[cloud_firestore/permission-denied] denied')),
      );
      expect(find.text('Sharing ended'), findsNothing);
      expect(find.textContaining('withdrew'), findsNothing);
      expect(find.byKey(const ValueKey('shared-retry')), findsOneWidget);
    });

    testWidgets('gerçek tombstone (deleted) Sharing ended gösterir',
        (tester) async {
      await pumpScreen(
        tester,
        Stream.value(const SharedSessionView(
          id: 's1',
          ownerUid: 'owner',
          gameType: 'KUT',
          status: 'ACTIVE',
          participants: [],
          roundCount: 0,
          createdAt: 1,
          updatedAt: 2,
          deleted: true,
        )),
      );
      expect(find.text('Sharing ended'), findsOneWidget);
    });
  });

  group('kural metni', () {
    test(
        'kabul edilmiş etiket tek yetkidir: participantUids kayması '
        'izleyiciyi kilitlemez, tombstone kabul edene okunur', () {
      final rules = File('firestore.rules').readAsStringSync();
      final shared = rules.substring(
          rules.indexOf('match /sharedSessions/{id}'),
          rules.indexOf('match /tags/{tagId}'));
      // Ayna get: katılımcı listesi şartı yok, kabul edilmiş etiket yeter.
      final getRule = shared.substring(
          shared.indexOf('allow get:'), shared.indexOf('allow list:'));
      expect(getRule, contains('hasAcceptedTag(id, resource.data.ownerUid)'));
      expect(getRule, isNot(contains('participantUids')));
      expect(getRule, isNot(contains('deleted == false')),
          reason: 'tombstone kabul etmiş izleyiciye okunmalı ki ekran '
              '"geri alındı" ile "belge yok/izin yok" ayrımı yapabilsin');
      // Eller: silinmemiş ayna + kabul edilmiş etiket; katılımcı
      // listesi şartı yok.
      expect(shared, isNot(contains('in parentDoc().participantUids')));
      // Etiket oluşturma kapısı katılımcı şartını korur.
      final tags = rules.substring(rules.indexOf('match /tags/{tagId}'));
      expect(tags, contains('participantUids'));
    });
  });
}
