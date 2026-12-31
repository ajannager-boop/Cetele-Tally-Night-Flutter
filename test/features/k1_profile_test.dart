import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/features/account/account_service.dart';
import 'package:cetele/features/account/profile_service.dart';
import 'package:cetele/features/players/linked_player_search.dart';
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

class _FakeProfileService implements ProfileService {
  final profiles = <UserProfile>[
    const UserProfile(
        uid: 'u2',
        username: 'ercanilman',
        code: 'CT-7K4P2M',
        displayName: 'Ercan Ilman'),
    const UserProfile(
        uid: 'u3',
        username: 'ercan_kaya',
        code: 'CT-ABC234',
        displayName: 'Ercan Kaya',
        searchable: false),
    const UserProfile(
        uid: 'self',
        username: 'ercan_self',
        code: 'CT-SELF22',
        displayName: 'Ben'),
  ];
  int searchCalls = 0;

  @override
  Future<UserProfile?> loadProfile(String uid) async => null;
  @override
  Future<bool> isUsernameAvailable(String username) async =>
      profiles.every((p) => p.username != username);
  @override
  Future<UserProfile> claimProfile(
      {required AccountUser user,
      required String username,
      required bool searchable}) async {
    if (!await isUsernameAvailable(username)) {
      throw const ProfileException(ProfileError.usernameTaken);
    }
    return UserProfile(
        uid: user.uid,
        username: username,
        code: 'CT-7K4P2M',
        displayName: user.displayName,
        searchable: searchable);
  }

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
      {required String selfUid}) async {
    searchCalls++;
    final q = normalizeUsername(query);
    if (q.length < 3) return const [];
    return profiles
        .where((p) =>
            p.username.startsWith(q) && p.searchable && p.uid != selfUid)
        .toList();
  }

  @override
  Future<UserProfile> resolveCode(String code) async {
    final normalized = normalizeUserCode(code);
    return profiles.firstWhere((p) => p.code == normalized,
        orElse: () =>
            throw const ProfileException(ProfileError.codeNotFound));
  }
}

void main() {
  group('kullanıcı adı kuralları (§4.0)', () {
    test('Türkçe ASCII ye katlanır, geçersiz karakter alt çizgi olur', () {
      expect(normalizeUsername('@Ercan Ilman'), 'ercan_ilman');
      expect(normalizeUsername('Şükrü.Öztürk'), 'sukru_ozturk');
      expect(isValidUsername('ercanilman'), isTrue);
      expect(isValidUsername('ab'), isFalse);
      expect(isValidUsername('_ercan'), isFalse);
      expect(isValidUsername('ercan_'), isFalse);
    });

    test('öneri Google adından türetilir', () {
      expect(suggestUsername('Ercan Ilman', null), 'ercanilman');
      expect(suggestUsername(null, 'ajannager@gmail.com'), 'ajannager');
    });

    test('CT kodu formatı karışan harfsiz (§4.1)', () {
      for (var i = 0; i < 50; i++) {
        final code = generateUserCode(Random(i));
        expect(isValidUserCode(code), isTrue, reason: code);
      }
      expect(normalizeUserCode('7k4p2m'), 'CT-7K4P2M');
      expect(isValidUserCode('CT-0O1IL2'), isFalse);
    });
  });

  test('bağlı oyuncu aynı hesapla ikinci kez eklenemez, bağ koparılabilir',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = PlayerRepository(db.playerDao);
    const profile = UserProfile(
        uid: 'u2',
        username: 'ercanilman',
        code: 'CT-7K4P2M',
        displayName: 'Ercan Ilman');
    final first = await repo.addLinkedPlayer(profile);
    final second = await repo.addLinkedPlayer(profile);
    expect(second, first);
    final players = await repo.loadActiveOnce();
    expect(players, hasLength(1));
    expect(players.single.linkedUid, 'u2');
    expect(players.single.linkedUsername, 'ercanilman');
    await repo.unlinkPlayer(players.single);
    final after = await repo.loadActiveOnce();
    expect(after.single.isLinked, isFalse);
  });

  test('kurallar: codes listelenemez, searchable=false listede yok (§6.3-2)',
      () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('match /codes/{code}'));
    expect(rules, contains('allow list: if false;'));
    expect(rules,
        contains('allow list: if signedIn() && resource.data.searchable == true;'));
    expect(rules, contains("!('email' in request.resource.data)"));
  });

  testWidgets(
      'arama: boşken/kısa sorguda liste yok, 3+ karakterde benzerler çıkar, '
      'searchable=false ve kendisi çıkmaz, seçim bağlar', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final fake = _FakeProfileService();
    int? linkedId;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          firebaseReadyProvider.overrideWith(() => FirebaseReadyNotifier(true)),
          accountServiceProvider.overrideWithValue(_FakeAccountService()),
          profileServiceProvider.overrideWithValue(fake),
        ],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: LinkedPlayerSearch(onLinked: (id) => linkedId = id),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('@ercanilman'), findsNothing);

    await tester.enterText(
        find.byKey(const ValueKey('player-username-search')), 'er');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('@ercanilman'), findsNothing);
    expect(fake.searchCalls, 0);

    await tester.enterText(
        find.byKey(const ValueKey('player-username-search')), 'ercan');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('@ercanilman'), findsOneWidget);
    expect(find.textContaining('CT-7K4P2M'), findsOneWidget);
    expect(find.text('@ercan_kaya'), findsNothing);
    expect(find.text('@ercan_self'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('player-search-ercanilman')));
    await tester.pumpAndSettle();
    expect(find.text('Bu kişiyi oyuncu olarak ekle?'), findsOneWidget);
    await tester.tap(find.text('Ekle'));
    await tester.pumpAndSettle();
    expect(linkedId, isNotNull);
    final players = await PlayerRepository(db.playerDao).loadActiveOnce();
    expect(players.single.linkedUid, 'u2');
  });
}
