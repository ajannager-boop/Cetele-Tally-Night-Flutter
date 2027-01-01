import 'dart:async';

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
import 'package:cetele/features/history/history_detail_screen.dart';
import 'package:cetele/features/history/history_screen.dart';
import 'package:cetele/features/players/players_screen.dart';
import 'package:cetele/features/sharing/sharing_models.dart';
import 'package:cetele/features/sharing/sharing_service.dart';
import 'package:cetele/features/sharing/tags_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAccountService implements AccountService {
  @override
  Stream<AccountUser?> watchUser() =>
      Stream.value(const AccountUser(uid: 'self'));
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
  static const _usernames = {'self': 'benim_ad', 'friend': 'arkadas'};

  @override
  Future<UserProfile?> loadProfile(String uid) async {
    final username = _usernames[uid];
    if (username == null) return null;
    return UserProfile(uid: uid, username: username, code: 'CT-ABC234');
  }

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
      (await loadProfile('self'))!;
}

class _FakeSyncGateway implements SyncGateway {
  @override
  Future<void> push(String uid, List<SyncRecord> records) async {}
  @override
  Future<List<SyncRecord>> pullAll(String uid) async => const [];
  @override
  Future<void> deleteUserTree(String uid) async {}
}

/// Durumlu etiket geçidi: durum güncellemesi listeyi yeniden yayınlar.
class _FakeSharingGateway implements SharingGateway {
  _FakeSharingGateway(List<GameTag> tags, {this.shared = const {}})
      : tags = [...tags];

  final List<GameTag> tags;
  final Map<String, SharedSessionView> shared;
  final Set<String> failIds = {};
  final _controller = StreamController<List<GameTag>>.broadcast();

  void _emit() => _controller.add([...tags]);

  @override
  Stream<List<GameTag>> watchTagsForTagged(String uid) async* {
    yield [...tags];
    yield* _controller.stream;
  }

  @override
  Future<void> updateTagStatus(
      String tagId, TagStatus status, int updatedAt) async {
    if (failIds.contains(tagId)) throw StateError('çevrimdışı');
    final index = tags.indexWhere((t) => t.id == tagId);
    if (index >= 0) {
      tags[index] = tags[index].copyWith(status: status, updatedAt: updatedAt);
    }
    _emit();
  }

  @override
  Stream<SharedSessionView?> watchSharedSession(String sessionId) =>
      Stream.value(shared[sessionId]);
  @override
  Stream<List<SharedRoundView>> watchSharedRounds(String sessionId) =>
      Stream.value(const []);
  @override
  Future<GameTag?> getTag(String tagId) async =>
      tags.where((t) => t.id == tagId).firstOrNull;
  @override
  Future<void> createTag(GameTag tag) async {}
  @override
  Stream<List<GameTag>> watchTagsForSession(
          String sessionId, String ownerUid) =>
      Stream.value(const []);
  @override
  Future<List<GameTag>> tagsFromTo(String ownerUid, String taggedUid) async =>
      const [];
  @override
  Future<bool> isBlocked(String blockerUid, String blockedUid) async => false;
  @override
  Future<void> setBlocked(BlockRecord record, {required bool blocked}) async {}
  @override
  Stream<List<BlockRecord>> watchBlocks(String uid) => Stream.value(const []);
  @override
  Future<bool?> profileTaggable(String uid) async => true;
}

GameTag _tag(String id, TagStatus status) => GameTag(
      id: id,
      sessionId: 's-$id',
      ownerUid: 'owner',
      taggedUid: 'self',
      gameType: 'PISTI',
      ownerName: '@sahip',
      ownerUsername: 'sahip',
      status: status,
      createdAt: DateTime(2026, 12, 28, 20).millisecondsSinceEpoch,
      updatedAt: DateTime(2026, 12, 28, 20).millisecondsSinceEpoch,
    );

SharedSessionView _shared(String id, String status) => SharedSessionView(
      id: id,
      ownerUid: 'owner',
      ownerName: '@sahip',
      ownerUsername: 'sahip',
      gameType: 'PISTI',
      status: status,
      participants: const [],
      roundCount: 1,
      createdAt: 1,
      updatedAt: 2,
    );

Future<void> _pumpFrames(WidgetTester tester, [int times = 6]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required AppDatabase db,
  _FakeSharingGateway? gateway,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseReadyProvider.overrideWith(() => FirebaseReadyNotifier(true)),
        accountServiceProvider.overrideWithValue(_FakeAccountService()),
        profileServiceProvider.overrideWithValue(_FakeProfileService()),
        if (gateway != null) sharingGatewayProvider.overrideWithValue(gateway),
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await _pumpFrames(tester);
}

/// Bitmiş oyun tohumlar; oturum id'si döner.
Future<int> _seedFinished(
  SessionRepository repo,
  List<PlayerRecord> players, {
  bool sharing = false,
  int finishedAt = 1000,
}) async {
  final (sessionId, mapping) = await repo.createSession(
    gameType: 'PISTI',
    playersSeatOrder: players,
    config: const {},
    createdAt: finishedAt - 100,
    sharingEnabled: sharing,
    sharedOwnerUid: sharing ? 'self' : null,
  );
  final roundId = await repo.createRound(sessionId: sessionId, roundIndex: 1);
  await repo.saveScores(
    roundId: roundId,
    sessionPlayerIdByPlayerId: mapping,
    scoresByPlayerId: {for (final p in players) p.id: 10},
  );
  await repo.finishSession(sessionId, timestamp: finishedAt);
  return sessionId;
}

void main() {
  group('kendi oyuncusu silinemez', () {
    test('repo kilidi: archive/unlink sahibe işlemez, başkası silinir',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = PlayerRepository(db.playerDao);
      final selfId = await repo.ensureSelfPlayer(const UserProfile(
          uid: 'self', username: 'benim_ad', code: 'CT-ABC234'));
      final friendId = await repo.addLinkedPlayer(const UserProfile(
          uid: 'friend', username: 'arkadas', code: 'CT-DEF567'));
      final players = await repo.loadActiveOnce();
      final self = players.firstWhere((p) => p.id == selfId);
      final friend = players.firstWhere((p) => p.id == friendId);

      expect(await repo.archive(self, selfUid: 'self'), isFalse);
      expect(await repo.unlinkPlayer(self, selfUid: 'self'), isFalse);
      // Bayat kayıt (linkedUid yok) bile satırdan yakalanır.
      final stale = PlayerRecord(id: selfId, firstName: 'benim_ad');
      expect(await repo.archive(stale, selfUid: 'self'), isFalse);

      var active = await repo.loadActiveOnce();
      expect(active.map((p) => p.id), containsAll([selfId, friendId]));
      expect(active.firstWhere((p) => p.id == selfId).linkedUid, 'self');

      expect(await repo.archive(friend, selfUid: 'self'), isTrue);
      active = await repo.loadActiveOnce();
      expect(active.map((p) => p.id), [selfId]);
    });

    testWidgets('Oyuncular ekranı: kendinde sil/menü yok, Sen rozeti var',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      // Bellek DB kapatılmaz: açık drift akışları kapanışı kilitliyor.
      final repo = PlayerRepository(db.playerDao);
      final selfId = await repo.ensureSelfPlayer(const UserProfile(
          uid: 'self', username: 'benim_ad', code: 'CT-ABC234'));
      final friendId = await repo.addLinkedPlayer(const UserProfile(
          uid: 'friend', username: 'arkadas', code: 'CT-DEF567'));
      final manualId = await repo.addPlayer('Manuel', 'Oyuncu');

      await _pump(tester, const PlayersScreen(), db: db);

      expect(find.byKey(ValueKey('player-delete-$selfId')), findsNothing);
      expect(find.byKey(ValueKey('player-delete-$friendId')), findsOneWidget);
      expect(find.byKey(ValueKey('player-delete-$manualId')), findsOneWidget);
      expect(find.textContaining('Sen ·'), findsOneWidget);
      // Engelle/bağlantıyı kaldır menüsü yalnız arkadaşta.
      expect(find.byType(PopupMenuButton<String>), findsOneWidget);

      // Arkadaş tekli silme hâlâ çalışır.
      await tester.tap(find.byKey(ValueKey('player-delete-$friendId')));
      await _pumpFrames(tester, 3);
      expect(find.textContaining('kaldırılsın mı'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Kaldır'));
      await _pumpFrames(tester);
      expect(find.byKey(ValueKey('player-delete-$friendId')), findsNothing);
      expect(find.textContaining('@benim_ad'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
    });
  });

  group('geçmiş oyun silme', () {
    test('deleteSessions: toplu siler, çocuklar düşer, ayna bildirimi gider',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final notifications = <(int, bool, bool, String?)>[];
      final repo = SessionRepository(db,
          onSessionChanged: (id,
                  {deleted = false, sharingEnabled = false, sharedOwnerUid}) =>
              notifications.add((id, deleted, sharingEnabled, sharedOwnerUid)));
      const players = [
        PlayerRecord(id: 1, firstName: 'A'),
        PlayerRecord(id: 2, firstName: 'B'),
      ];
      // Oyuncu satırları FK için gerekli.
      final playerRepo = PlayerRepository(db.playerDao);
      await playerRepo.addPlayer('A', '');
      await playerRepo.addPlayer('B', '');
      final first = await _seedFinished(repo, players, finishedAt: 1000);
      final second =
          await _seedFinished(repo, players, sharing: true, finishedAt: 2000);
      final third = await _seedFinished(repo, players, finishedAt: 3000);
      notifications.clear();

      expect(await repo.deleteSessions([first, second, 9999]), 2);
      expect(await repo.deleteSessions(const []), 0);
      final remaining = await repo.loadFinishedSessions();
      expect(remaining.map((s) => s.id), [third]);
      expect(await db.select(db.rounds).get(), hasLength(1));
      expect(await db.select(db.scoreEntries).get(), hasLength(2));
      expect(notifications, [
        (first, true, false, null),
        (second, true, true, 'self'),
      ]);
    });

    testWidgets('geçmiş: tekli sil, sonra tümünü seçip toplu sil',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      // Bellek DB kapatılmaz: açık drift akışları kapanışı kilitliyor.
      final playerRepo = PlayerRepository(db.playerDao);
      await playerRepo.addPlayer('A', '');
      await playerRepo.addPlayer('B', '');
      final repo = SessionRepository(db);
      const players = [
        PlayerRecord(id: 1, firstName: 'A'),
        PlayerRecord(id: 2, firstName: 'B'),
      ];
      final first = await _seedFinished(repo, players, finishedAt: 1000);
      final second = await _seedFinished(repo, players, finishedAt: 2000);
      final third = await _seedFinished(repo, players, finishedAt: 3000);

      await _pump(tester, const HistoryScreen(), db: db);
      expect(find.byKey(ValueKey('history-delete-$first')), findsOneWidget);

      // Tekli silme onay ister; vazgeçince oyun kalır.
      await tester.tap(find.byKey(ValueKey('history-delete-$first')));
      await _pumpFrames(tester, 3);
      expect(find.text('Oyun silinsin mi?'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await _pumpFrames(tester, 3);
      expect(find.byKey(ValueKey('history-$first')), findsOneWidget);

      await tester.tap(find.byKey(ValueKey('history-delete-$first')));
      await _pumpFrames(tester, 3);
      await tester.tap(find.byKey(const ValueKey('history-delete-confirm')));
      await _pumpFrames(tester);
      expect(find.byKey(ValueKey('history-$first')), findsNothing);
      expect(find.byKey(ValueKey('history-$second')), findsOneWidget);

      // Çoklu seçim: tümünü seç + toplu sil.
      await tester.tap(find.byKey(const ValueKey('history-select-mode')));
      await _pumpFrames(tester, 3);
      expect(find.byKey(ValueKey('history-check-$second')), findsOneWidget);
      expect(find.byKey(ValueKey('history-delete-$second')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('history-select-all')));
      await _pumpFrames(tester, 3);
      expect(find.text('2 seçildi'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('history-delete-selected')));
      await _pumpFrames(tester, 3);
      expect(find.text('2 oyun silinsin mi?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('history-delete-confirm')));
      await _pumpFrames(tester);
      expect(find.byKey(ValueKey('history-$third')), findsNothing);
      expect(find.textContaining('Henüz tamamlanmış oyun yok'), findsOneWidget);
      expect(await repo.loadFinishedSessions(), isEmpty);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('geçmiş detayı: sil düğmesi onaylayınca geri döner',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      // Bellek DB kapatılmaz: açık drift akışları kapanışı kilitliyor.
      final playerRepo = PlayerRepository(db.playerDao);
      await playerRepo.addPlayer('A', '');
      await playerRepo.addPlayer('B', '');
      final repo = SessionRepository(db);
      final sessionId = await _seedFinished(
          repo,
          const [
            PlayerRecord(id: 1, firstName: 'A'),
            PlayerRecord(id: 2, firstName: 'B'),
          ],
          finishedAt: 1000);

      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) =>
                          HistoryDetailScreen(sessionId: sessionId)),
                ),
                child: const Text('aç'),
              ),
            ),
          ),
        ),
        db: db,
      );
      await tester.tap(find.text('aç'));
      await _pumpFrames(tester);
      await tester.tap(find.byKey(const ValueKey('history-detail-delete')));
      await _pumpFrames(tester, 3);
      expect(find.text('Oyun silinsin mi?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('history-delete-confirm')));
      await _pumpFrames(tester);
      expect(find.text('aç'), findsOneWidget);
      expect(await repo.loadFinishedSessions(), isEmpty);
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('etiketli oyun kaldırma', () {
    test(
        'removeTags: bekleyen reddedilir, kabul/biten kaldırılır, '
        'terminal ve hata başarısız sayılır', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final gateway = _FakeSharingGateway([
        _tag('p', TagStatus.pending),
        _tag('a', TagStatus.accepted),
        _tag('f', TagStatus.accepted),
        _tag('x', TagStatus.removed),
        _tag('e', TagStatus.accepted),
      ]);
      gateway.failIds.add('e');
      final service = SharingService(
        db: db,
        engine: SyncEngine(db, _FakeSyncGateway(), deviceId: 'test'),
        gateway: gateway,
        profileService: _FakeProfileService(),
        prefs: prefs,
        currentUser: () => const AccountUser(uid: 'self'),
      );

      final result = await service.removeTags(gateway.tags);
      expect(result.removed, 3);
      expect(result.failed, 2);
      final byId = {for (final t in gateway.tags) t.id: t.status};
      expect(byId['p'], TagStatus.rejected);
      expect(byId['a'], TagStatus.removed);
      expect(byId['f'], TagStatus.removed);
      expect(byId['x'], TagStatus.removed);
      expect(byId['e'], TagStatus.accepted);
    });

    testWidgets('etiketler: tekli kaldır + tümünü seçip toplu kaldır',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      // Bellek DB kapatılmaz: açık drift akışları kapanışı kilitliyor.
      final gateway = _FakeSharingGateway(
        [
          _tag('p', TagStatus.pending),
          _tag('a', TagStatus.accepted),
          _tag('f', TagStatus.accepted),
        ],
        shared: {
          's-a': _shared('s-a', 'ACTIVE'),
          's-f': _shared('s-f', 'FINISHED'),
        },
      );

      await _pump(tester, const TagsScreen(), db: db, gateway: gateway);
      expect(find.byKey(const ValueKey('tag-p')), findsOneWidget);
      expect(find.byKey(const ValueKey('tag-a')), findsOneWidget);
      expect(find.byKey(const ValueKey('tag-f')), findsOneWidget);

      // Bekleyen tekli kaldırma: onay -> reddedilmiş sayılır, listeden düşer.
      await tester.tap(find.byKey(const ValueKey('tag-remove-p')));
      await _pumpFrames(tester, 3);
      expect(find.text('Etiketi kaldır'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('tag-remove-confirm')));
      await _pumpFrames(tester);
      expect(find.byKey(const ValueKey('tag-p')), findsNothing);
      expect(gateway.tags.firstWhere((t) => t.id == 'p').status,
          TagStatus.rejected);

      // Kabul edilmiş + biten toplu kaldırma.
      await tester.tap(find.byKey(const ValueKey('tags-select-mode')));
      await _pumpFrames(tester, 3);
      await tester.tap(find.byKey(const ValueKey('tags-select-all')));
      await _pumpFrames(tester, 3);
      expect(find.text('2 seçildi'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tags-remove-selected')));
      await _pumpFrames(tester, 3);
      expect(find.text('2 etiket kaldırılsın mı?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tag-remove-confirm')));
      await _pumpFrames(tester);
      expect(find.textContaining('Henüz etiket yok'), findsOneWidget);
      expect(
        gateway.tags
            .where((t) => t.id != 'p')
            .every((t) => t.status == TagStatus.removed),
        isTrue,
      );
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
