import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/features/account/account_screen.dart';
import 'package:cetele/features/account/account_service.dart';
import 'package:cetele/features/account/profile_service.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

class _FakeAccountService implements AccountService {
  _FakeAccountService(this._user);

  AccountUser? _user;
  final _controller = StreamController<AccountUser?>.broadcast();
  int signInCalls = 0;
  int redirectResultCalls = 0;
  int signOutCalls = 0;
  int deleteCalls = 0;

  @override
  Stream<AccountUser?> watchUser() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  Future<AccountUser?> completeRedirectSignIn() async {
    redirectResultCalls++;
    return _user;
  }

  @override
  Future<AccountUser?> signInWithGoogle() async {
    signInCalls++;
    _user = const AccountUser(
      uid: 'u1',
      email: 'ercan@example.com',
      displayName: 'Ercan',
    );
    _controller.add(_user);
    return _user;
  }

  @override
  Future<void> startWebGoogleSignIn({
    required void Function(AccountException error) onError,
  }) async {}

  @override
  Future<void> signOut() async {
    signOutCalls++;
    _user = null;
    _controller.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    deleteCalls++;
    _user = null;
    _controller.add(null);
  }
}

class _FakeProfileService implements ProfileService {
  @override
  Future<UserProfile?> loadProfile(String uid) async => UserProfile(
      uid: uid,
      username: 'ercan',
      code: 'CT-7K4P2M',
      displayName: 'Ercan');
  @override
  Future<bool> isUsernameAvailable(String username) async => true;
  @override
  Future<UserProfile> claimProfile(
          {required AccountUser user,
          required String username,
          required bool searchable}) async =>
      UserProfile(uid: user.uid, username: username, code: 'CT-7K4P2M');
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

Future<Widget> _app(_FakeAccountService service) async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      firebaseReadyProvider.overrideWith(() => FirebaseReadyNotifier(true)),
      accountServiceProvider.overrideWithValue(service),
      profileServiceProvider.overrideWithValue(_FakeProfileService()),
    ],
    child: const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AccountScreen(),
    ),
  );
}

void main() {
  test('dil seçimi yoksa varsayılan sistem dili (Android paritesi)',
      () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = SettingsRepository(preferences).read();
    expect(settings.language, 'system');
    expect(settings.locale, isNull);
  });

  testWidgets('başlatma sürerken yapılandırma uyarısı gösterilmez',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          accountServiceProvider.overrideWithValue(_FakeAccountService(null)),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AccountScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('yapılandırılmamış'), findsNothing);
    expect(find.text('Google ile giriş yap'), findsOneWidget);
  });

  test('web girişi GIS: ID token Firebase oturumuna bağlanır', () async {
    AuthCredential? used;
    await signInWithGoogleIdToken('token-123', (credential) async {
      used = credential;
      throw FirebaseAuthException(code: 'invalid-credential');
    }).then((_) {}, onError: (Object e) {
      expect(e, isA<AccountException>());
      expect((e as AccountException).code, 'invalid-credential');
    });
    expect(used, isNotNull);

    // Token yoksa sessiz kalmaz.
    await expectLater(
      signInWithGoogleIdToken(null, (c) async => throw StateError('x')),
      throwsA(isA<AccountException>()
          .having((e) => e.code, 'code', 'no-id-token')),
    );

    // Kaynakta Firebase popup/redirect girişi kalmadı; GIS var.
    final source =
        File('lib/features/account/account_service.dart').readAsStringSync();
    expect(source, isNot(contains('signInWithPopup')));
    expect(source, isNot(contains('signInWithRedirect')));
    expect(source, contains('authenticationEvents'));
    expect(source, contains('googleWebClientId'));
  });

  test('service worker Firebase Auth işleyicisine dokunmaz', () {
    final sw = File('web/service_worker.js').readAsStringSync();
    expect(sw, contains("startsWith('/__/')"));
  });

  test('hosting COOP/COEP başlığı yok (Elver deseni)', () {
    final config = jsonDecode(File('firebase.json').readAsStringSync())
        as Map<String, dynamic>;
    final headers = ((config['hosting'] as Map<String, dynamic>)['headers']
            as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final keys = [
      for (final entry in headers)
        for (final header in (entry['headers'] as List<dynamic>)
            .cast<Map<String, dynamic>>())
          header['key'] as String,
    ];
    expect(keys, isNot(contains('Cross-Origin-Opener-Policy')));
    expect(keys, isNot(contains('Cross-Origin-Embedder-Policy')));
  });

  test('hata eşleme: ağ, popup, yapılandırma, iptal', () {
    expect(
        mapFirebaseAuthError('network-request-failed'), AccountError.offline);
    expect(mapFirebaseAuthError('popup-blocked'), AccountError.popupBlocked);
    expect(mapFirebaseAuthError('unauthorized-domain'),
        AccountError.notConfigured);
    expect(mapFirebaseAuthError('requires-recent-login'),
        AccountError.requiresRecentLogin);
    expect(mapGoogleSignInError(GoogleSignInExceptionCode.canceled),
        AccountError.cancelled);
    expect(
        mapGoogleSignInError(
            GoogleSignInExceptionCode.clientConfigurationError),
        AccountError.notConfigured);
  });

  testWidgets('hesap ekranı: misafirde giriş + hesapsız devam eşit görünür',
      (tester) async {
    final service = _FakeAccountService(null);
    await tester.pumpWidget(await _app(service));
    await tester.pumpAndSettle();

    expect(find.text('Hesapsız kullanıyorsunuz'), findsOneWidget);
    expect(find.text('Google ile giriş yap'), findsOneWidget);
    expect(find.text('Hesapsız devam et'), findsOneWidget);

    await tester.tap(find.text('Google ile giriş yap'));
    await tester.pumpAndSettle();
    expect(service.signInCalls, 1);
    // Gizlilik: isim-soyisim/e-posta görünmez, yalnız @nickname.
    expect(find.text('Ercan'), findsNothing);
    expect(find.text('ercan@example.com'), findsNothing);
    expect(find.text('@ercan'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Çıkış yap'), 200);
    expect(find.text('Çıkış yap'), findsOneWidget);
    expect(find.text('Hesabı sil'), findsOneWidget);
  });

  testWidgets('hesap ekranı: çıkış onay ister, yerel veri notu gösterir',
      (tester) async {
    final service = _FakeAccountService(const AccountUser(
      uid: 'u1',
      email: 'ercan@example.com',
      displayName: 'Ercan',
    ));
    await tester.pumpWidget(await _app(service));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Çıkış yap'), 200);
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Çıkış yapılsın mı?'), findsOneWidget);
    expect(
      find.textContaining('oyun kayıtlarınız silinmez'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Çıkış yap'));
    await tester.pumpAndSettle();
    expect(service.signOutCalls, 1);
    expect(find.text('Hesapsız kullanıyorsunuz'), findsOneWidget);
  });

  testWidgets('hesap ekranı: silme onay + yeniden doğrulama notu',
      (tester) async {
    final service = _FakeAccountService(const AccountUser(
      uid: 'u1',
      email: 'ercan@example.com',
      displayName: 'Ercan',
    ));
    await tester.pumpWidget(await _app(service));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Hesabı sil'), 200);
    await tester.ensureVisible(find.text('Hesabı sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hesabı sil'));
    await tester.pumpAndSettle();
    expect(find.text('Hesabın silinsin mi?'), findsOneWidget);
    expect(find.textContaining('yeniden doğrulama'), findsOneWidget);

    await tester.tap(find.text('Hesabı kalıcı olarak sil'));
    await tester.pumpAndSettle();
    expect(service.deleteCalls, 1);
    expect(find.text('Hesapsız kullanıyorsunuz'), findsOneWidget);
  });
}
