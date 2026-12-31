import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/features/account/account_service.dart';
import 'package:cetele/features/account/profile_service.dart';
import 'package:cetele/features/history/history_screen.dart';
import 'package:cetele/features/players/linked_player_search.dart';
import 'package:cetele/features/setup/generic_setup_screen.dart';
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

class _FakeAccountService implements AccountService {
  @override
  Stream<AccountUser?> watchUser() =>
      Stream.value(const AccountUser(uid: 'self', displayName: 'Ben'));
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

/// Canlı profiller: herkes kullanıcı adını değiştirmiş.
class _FakeProfileService implements ProfileService {
  static const usernames = {
    'self': 'yeni_ben',
    'owner': 'yeni_sahip',
    'friend': 'yeni_arkadas',
  };

  @override
  Future<UserProfile?> loadProfile(String uid) async {
    final username = usernames[uid];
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
      // Servis kendisini elese bile UI da elemeli: kendisini de dön.
      const [
        UserProfile(uid: 'self', username: 'yeni_ben', code: 'CT-ABC234'),
        UserProfile(uid: 'friend', username: 'yeni_arkadas', code: 'CT-DEF567'),
      ];
  @override
  Future<UserProfile> resolveCode(String code) async =>
      (await loadProfile('self'))!;
}

class _FakeSharingGateway implements SharingGateway {
  _FakeSharingGateway({this.tags = const [], this.shared});

  final List<GameTag> tags;
  final SharedSessionView? shared;

  @override
  Stream<List<GameTag>> watchTagsForTagged(String uid) => Stream.value(tags);
  @override
  Stream<SharedSessionView?> watchSharedSession(String sessionId) =>
      Stream.value(shared);
  @override
  Stream<List<SharedRoundView>> watchSharedRounds(String sessionId) =>
      Stream.value(const [
        SharedRoundView(
          id: 'r1',
          roundIndex: 1,
          scores: [(name: 'eski_arkadas', points: 30)],
          penalties: [],
          createdAt: 1,
        ),
      ]);
  @override
  Future<GameTag?> getTag(String tagId) async => null;
  @override
  Future<void> createTag(GameTag tag) async {}
  @override
  Future<void> updateTagStatus(
      String tagId, TagStatus status, int updatedAt) async {}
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

GameTag _tag(String id, TagStatus status, {int? createdAt}) => GameTag(
      id: id,
      sessionId: 's-$id',
      ownerUid: 'owner',
      taggedUid: 'self',
      gameType: 'PISTI',
      ownerName: '@eski_sahip',
      ownerUsername: 'eski_sahip',
      status: status,
      createdAt: createdAt ?? DateTime(2026, 12, 28, 20).millisecondsSinceEpoch,
      updatedAt: createdAt ?? DateTime(2026, 12, 28, 20).millisecondsSinceEpoch,
    );

Future<void> _pump(WidgetTester tester, Widget home,
    {List overrides = const []}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseReadyProvider.overrideWith(() => FirebaseReadyNotifier(true)),
        accountServiceProvider.overrideWithValue(_FakeAccountService()),
        profileServiceProvider.overrideWithValue(_FakeProfileService()),
        ...overrides,
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('etiket tarihi (Görev A1)', () {
    test('createdAt ms kırpılmaz: 1970 yerine gerçek tarih', () {
      final ms = DateTime(2026, 12, 28, 20).millisecondsSinceEpoch;
      final tag = GameTag.fromJson('s_self', {
        'sessionId': 's',
        'ownerUid': 'owner',
        'taggedUid': 'self',
        'gameType': 'PISTI',
        'status': 'pending',
        'createdAt': ms,
        'updatedAt': ms,
      });
      expect(tag.createdAt, ms);
      expect(DateTime.fromMillisecondsSinceEpoch(tag.createdAt).year, 2026);
    });

    test('saniye / ISO / Timestamp haritası da çözülür', () {
      final moment = DateTime.utc(2026, 12, 28, 20);
      Map<String, Object?> json(Object? createdAt) => {
            'sessionId': 's',
            'ownerUid': 'owner',
            'taggedUid': 'self',
            'gameType': 'PISTI',
            'status': 'pending',
            'createdAt': createdAt,
            'updatedAt': createdAt,
          };
      expect(
          GameTag.fromJson('a', json(moment.millisecondsSinceEpoch ~/ 1000))
              .createdAt,
          moment.millisecondsSinceEpoch);
      expect(GameTag.fromJson('b', json(moment.toIso8601String())).createdAt,
          moment.millisecondsSinceEpoch);
      expect(
          GameTag.fromJson(
              'c',
              json({
                '_seconds': moment.millisecondsSinceEpoch ~/ 1000,
                '_nanoseconds': 0,
              })).createdAt,
          moment.millisecondsSinceEpoch);
      final shared = SharedSessionView.fromJson('s', {
        'ownerUid': 'owner',
        'gameType': 'PISTI',
        'status': 'FINISHED',
        'participants': const [],
        'roundCount': 1,
        'createdAt': moment.millisecondsSinceEpoch,
        'updatedAt': moment.millisecondsSinceEpoch,
        'finishedAt': moment.millisecondsSinceEpoch,
      });
      expect(shared.updatedAt, moment.millisecondsSinceEpoch);
      expect(shared.finishedAt, moment.millisecondsSinceEpoch);
    });
  });

  group('reddedilen/kaldırılan etiket listeden düşer (Görev A1)', () {
    testWidgets('yalnız reddedilen + kaldırılan varsa boş durum',
        (tester) async {
      await _pump(tester, const TagsScreen(), overrides: [
        sharingGatewayProvider.overrideWithValue(_FakeSharingGateway(tags: [
          _tag('r', TagStatus.rejected),
          _tag('x', TagStatus.removed),
        ])),
      ]);
      expect(find.text('Geçmiş'), findsNothing);
      expect(find.textContaining('eski_sahip'), findsNothing);
      expect(find.textContaining('yeni_sahip'), findsNothing);
      expect(find.textContaining('Henüz etiket yok'), findsOneWidget);
    });

    testWidgets('bekleyen kalır, reddedilen görünmez, tarih ve sahip canlı',
        (tester) async {
      await _pump(tester, const TagsScreen(), overrides: [
        sharingGatewayProvider.overrideWithValue(_FakeSharingGateway(tags: [
          _tag('p', TagStatus.pending),
          _tag('r', TagStatus.rejected),
        ])),
      ]);
      expect(find.byKey(const ValueKey('tag-p')), findsOneWidget);
      expect(find.byKey(const ValueKey('tag-r')), findsNothing);
      expect(find.text('Geçmiş'), findsNothing);
      // Sahip adı canlı profilden; tarih 1970 değil 2026.
      expect(find.textContaining('@yeni_sahip'), findsOneWidget);
      expect(find.textContaining('eski_sahip'), findsNothing);
      expect(find.textContaining('2026'), findsWidgets);
      expect(find.textContaining('1970'), findsNothing);
    });
  });

  group('canlı kullanıcı adı çözümleme (Görev A2)', () {
    test('snapshot ad eski kullanıcı adıysa tazelenir, gerçek ad korunur', () {
      expect(
          resolveDisplayName(
              snapshotName: 'eski_ad',
              snapshotUsername: 'eski_ad',
              liveUsername: 'yeni_ad'),
          'yeni_ad');
      expect(
          resolveDisplayName(
              snapshotName: '@eski_ad',
              snapshotUsername: 'eski_ad',
              liveUsername: 'yeni_ad'),
          '@yeni_ad');
      expect(
          resolveDisplayName(
              snapshotName: 'Ercan Ilman',
              snapshotUsername: 'eski_ad',
              liveUsername: 'yeni_ad'),
          'Ercan Ilman');
      expect(
          resolveOwnerLabel(
              ownerName: 'Ercan Ilman',
              ownerUsername: 'eski_ad',
              liveUsername: 'yeni_ad'),
          'Ercan Ilman (@yeni_ad)');
      expect(
          resolveParticipantLabel(
              snapshotName: 'eski_ad',
              snapshotUsername: 'eski_ad',
              liveUsername: 'yeni_ad'),
          '@yeni_ad');
      expect(
          resolveParticipantLabel(
              snapshotName: 'Ercan',
              snapshotUsername: 'eski_ad',
              liveUsername: null),
          'Ercan · @eski_ad');
    });

    testWidgets('izleyici: sahip, katılımcı, final tablo ve el canlı ad',
        (tester) async {
      final tag = _tag('a', TagStatus.accepted);
      final shared = SharedSessionView(
        id: tag.sessionId,
        ownerUid: 'owner',
        ownerName: '@eski_sahip',
        ownerUsername: 'eski_sahip',
        gameType: 'PISTI',
        status: 'FINISHED',
        participants: const [
          SharedParticipant(
              name: 'eski_arkadas',
              username: 'eski_arkadas',
              uid: 'friend',
              colorIndex: 0,
              seatOrder: 0,
              total: 90),
        ],
        roundCount: 1,
        createdAt: DateTime(2026, 12, 28).millisecondsSinceEpoch,
        updatedAt: DateTime(2026, 12, 28).millisecondsSinceEpoch,
        finalScoreboard: const [
          FinalScoreEntry(
              name: 'eski_arkadas',
              username: 'eski_arkadas',
              uid: 'friend',
              total: 90,
              rank: 1,
              winner: true),
        ],
      );
      await _pump(tester, SharedGameScreen(tag: tag), overrides: [
        sharingGatewayProvider
            .overrideWithValue(_FakeSharingGateway(shared: shared)),
      ]);
      expect(find.textContaining('@yeni_sahip'), findsWidgets);
      expect(find.textContaining('@yeni_arkadas'), findsWidgets);
      expect(find.textContaining('eski_'), findsNothing);
    });

    testWidgets('geçmiş listesi canlı adı gösterir', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = PlayerRepository(db.playerDao);
      final friendId = await repo.addLinkedPlayer(const UserProfile(
          uid: 'friend', username: 'eski_arkadas', code: 'CT-DEF567'));
      final otherId = await repo.addPlayer('Diğer', '');
      final players = await repo.loadActiveOnce();
      final sessions = SessionRepository(db);
      final (sessionId, _) = await sessions.createSession(
        gameType: GameType.tavla.storageKey,
        playersSeatOrder: players,
        config: const {},
      );
      await sessions.finishSession(sessionId);
      expect(friendId, isNot(otherId));
      try {
        await _pump(tester, const HistoryScreen(), overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ]);
        expect(find.textContaining('yeni_arkadas'), findsWidgets);
        expect(find.textContaining('eski_arkadas'), findsNothing);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 100));
        await db.close();
      }
    });
  });

  group('kendi oyuncusu otomatik bağlı (Görev A3)', () {
    const ownProfile = UserProfile(
        uid: 'self',
        username: 'yeni_ben',
        code: 'CT-ABC234',
        displayName: 'Ben Kendim');

    test('elle açılmış aynı adlı oyuncu bağlanır, kopya açılmaz', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = PlayerRepository(db.playerDao);
      final manualId = await repo.addPlayer('Ben', 'Kendim');
      final id = await repo.ensureSelfPlayer(ownProfile);
      expect(id, manualId);
      final players = await repo.loadActiveOnce();
      expect(players, hasLength(1));
      expect(players.single.linkedUid, 'self');
      expect(players.single.linkedUsername, 'yeni_ben');
    });

    test('eşleşme yoksa oluşturulur; tekrar çağrı adı tazeler', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = PlayerRepository(db.playerDao);
      await repo.addPlayer('Başkası', '');
      final id = await repo.ensureSelfPlayer(ownProfile);
      final again = await repo
          .ensureSelfPlayer(ownProfile.copyWith(username: 'daha_yeni_ben'));
      expect(again, id);
      final players = await repo.loadActiveOnce();
      expect(players, hasLength(2));
      final own = players.singleWhere((p) => p.linkedUid == 'self');
      expect(own.linkedUsername, 'daha_yeni_ben');
    });

    test('aynı adlı iki oyuncu varsa tahmin yürütülmez', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = PlayerRepository(db.playerDao);
      await repo.addPlayer('Ben', 'Kendim');
      await repo.addPlayer('Ben', 'Kendim');
      await repo.ensureSelfPlayer(ownProfile);
      final players = await repo.loadActiveOnce();
      expect(players, hasLength(3));
      expect(players.where((p) => p.linkedUid == 'self'), hasLength(1));
    });

    testWidgets('kurulumda kendi oyuncusu Sen + @ad ile işaretli',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = PlayerRepository(db.playerDao);
      await repo.ensureSelfPlayer(const UserProfile(
          uid: 'self',
          username: 'eski_ben',
          code: 'CT-ABC234',
          displayName: 'Ben Kendim'));
      await repo.addPlayer('Diğer', '');
      try {
        await _pump(tester, const GenericSetupScreen(type: GameType.tavla),
            overrides: [appDatabaseProvider.overrideWithValue(db)]);
        expect(find.textContaining('Sen · @yeni_ben'), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 100));
        await db.close();
      }
    });

    testWidgets('yalnız kendi bağlı oyuncusu seçiliyse paylaşım kartı yok',
        (tester) async {
      await _pump(
        tester,
        const Scaffold(
          body: SharingSetupCard(
            selectedPlayers: [
              PlayerRecord(
                  id: 1,
                  firstName: 'Ben',
                  linkedUid: 'self',
                  linkedUsername: 'yeni_ben'),
            ],
            sharing: true,
            onChanged: _noop,
          ),
        ),
      );
      expect(find.text('Skorları bağlı oyuncularla paylaş'), findsNothing);
    });

    testWidgets('arama sonucunda kendisi çıkmaz; kendi kodu kendini seçer',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      int? linkedId;
      try {
        await _pump(
          tester,
          Scaffold(body: LinkedPlayerSearch(onLinked: (id) => linkedId = id)),
          overrides: [appDatabaseProvider.overrideWithValue(db)],
        );
        await tester.enterText(
            find.byKey(const ValueKey('player-username-search')), 'yeni');
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();
        expect(find.text('@yeni_ben'), findsNothing);
        expect(find.text('@yeni_arkadas'), findsOneWidget);

        await tester.enterText(
            find.byKey(const ValueKey('player-code-input')), 'CT-ABC234');
        await tester.tap(find.text('Kodla bul'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(linkedId, isNotNull);
        final players = await PlayerRepository(db.playerDao).loadActiveOnce();
        expect(players, hasLength(1));
        expect(players.single.linkedUid, 'self');
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 100));
        await db.close();
      }
    });
  });
}

void _noop(bool _) {}
