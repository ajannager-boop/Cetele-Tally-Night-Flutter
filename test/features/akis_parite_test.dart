import 'dart:io';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/features/account/account_screen.dart';
import 'package:cetele/features/account/account_service.dart';
import 'package:cetele/features/account/profile_service.dart';
import 'package:cetele/features/kut/kut_setup_screen.dart';
import 'package:cetele/features/sharing/sharing_service.dart';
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
  UserProfile profile = const UserProfile(
      uid: 'self', username: 'eski_ad', code: 'CT-7K4P2M', displayName: 'Ben');
  @override
  Future<UserProfile?> loadProfile(String uid) async => profile;
  @override
  Future<bool> isUsernameAvailable(String username) async =>
      username != 'dolu_ad';
  @override
  Future<UserProfile> claimProfile(
          {required AccountUser user,
          required String username,
          required bool searchable}) async =>
      profile;
  @override
  Future<UserProfile> changeUsername(
      {required UserProfile profile, required String newUsername}) async {
    if (!await isUsernameAvailable(newUsername)) {
      throw const ProfileException(ProfileError.usernameTaken);
    }
    this.profile = profile.copyWith(username: newUsername);
    return this.profile;
  }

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

Future<void> settle(WidgetTester tester, [int repetitions = 3]) async {
  for (var i = 0; i < repetitions; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }
}

void main() {
  test('bağlı oyuncu kullanıcı adı canlı profilden tazelenir', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = PlayerRepository(db.playerDao);
    await repo.addLinkedPlayer(const UserProfile(
        uid: 'u2',
        username: 'eski_ad',
        code: 'CT-AAAA22',
        displayName: 'Arkadaş'));
    final changed = await repo.refreshLinkedUsernames((uid) async =>
        const UserProfile(
            uid: 'u2',
            username: 'yeni_ad',
            code: 'CT-AAAA22',
            displayName: 'Arkadaş'));
    expect(changed, 1);
    final players = await repo.loadActiveOnce();
    expect(players.single.linkedUsername, 'yeni_ad');
    // Çevrimdışı hata eski adı bozmaz.
    final changed2 = await repo
        .refreshLinkedUsernames((uid) async => throw StateError('offline'));
    expect(changed2, 0);
    expect((await repo.loadActiveOnce()).single.linkedUsername, 'yeni_ad');
  });

  test('kural: sahip etiketteki ownerUsername alanını güncelleyebilir', () {
    final rules = File('firestore.rules').readAsStringSync();
    // Sahip kullanıcı adını tazelerken eski gerçek ad/fotoğrafı da
    // temizleyebilir; fotoğraf yeniden yazılamaz.
    expect(rules, contains("'ownerUsername', 'ownerName',"));
    expect(rules, contains("'ownerPhotoUrl', 'updatedAt'"));
    expect(rules, contains("!('ownerPhotoUrl' in request.resource.data)"));
    final source =
        File('lib/features/account/profile_service.dart').readAsStringSync();
    expect(source, contains('_propagateUsername'));
    expect(source, contains("collection('tags')"));
    expect(source, contains("collection('sharedSessions')"));
  });

  testWidgets('kullanıcı adı hesap ekranından değiştirilir', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final fake = _FakeProfileService();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        firebaseReadyProvider.overrideWith(() => FirebaseReadyNotifier(true)),
        accountServiceProvider.overrideWithValue(_FakeAccountService()),
        profileServiceProvider.overrideWithValue(fake),
        myBlocksProvider.overrideWith((ref) => Stream.value(const [])),
      ],
      child: const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AccountScreen(),
      ),
    ));
    await settle(tester);
    expect(find.text('@eski_ad'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('profile-change-username')));
    await settle(tester);
    await tester.enterText(
        find.byKey(const ValueKey('profile-change-username-input')), 'yeni_ad');
    await settle(tester);
    await tester
        .tap(find.byKey(const ValueKey('profile-change-username-save')));
    await settle(tester);
    expect(fake.profile.username, 'yeni_ad');
    expect(find.text('@yeni_ad'), findsWidgets);
  });

  testWidgets('Küt seçim mesajı altta sabit, liste seçimde zıplamaz',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    final repo = PlayerRepository(db.playerDao);
    for (var i = 1; i <= 4; i++) {
      await repo.addPlayer('Oyuncu$i', '');
    }
    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: KutSetupScreen(),
      ),
    ));
    await settle(tester);
    final firstRowY = tester.getTopLeft(find.text('Oyuncu1')).dy;
    // Mesaj listenin altında (alt bilgi satırı).
    final message = find.textContaining('en az 2 oyuncu');
    expect(message, findsOneWidget);
    expect(tester.getTopLeft(message).dy, greaterThan(firstRowY));
    // İki oyuncu seç: uyarı belirse bile ilk satır yeri değişmez.
    await tester.tap(find.text('Oyuncu1'));
    await settle(tester);
    await tester.tap(find.text('Oyuncu2'));
    await settle(tester);
    expect(tester.getTopLeft(find.text('Oyuncu1')).dy, firstRowY);
    // Satır içi ekleme düğmesi kurulumda (ayrı ekrana gitmez).
    expect(find.byKey(const ValueKey('kut-setup-add-player')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
