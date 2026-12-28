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

Future<Widget> _app(_FakeAccountService service) async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      firebaseReadyProvider.overrideWith(() => FirebaseReadyNotifier(true)),
      accountServiceProvider.overrideWithValue(service),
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
  test('dil seçimi yoksa varsayılan Türkçe (sistem İngilizce olsa da)',
      () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = SettingsRepository(preferences).read();
    expect(settings.language, 'tr');
    expect(settings.locale, const Locale('tr'));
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

  test('web girişi popup birincil; engellenirse redirect yedeği', () async {
    // Popup başarılıysa kullanıcı senkron döner, redirect başlamaz.
    var redirectStarted = false;
    final user = await signInWithWebPopup(
      popup: () async => const AccountUser(uid: 'u1'),
      redirect: () async => redirectStarted = true,
    );
    expect(user?.uid, 'u1');
    expect(redirectStarted, isFalse);

    // Popup engellenirse redirect'e düşülür.
    final fallback = await signInWithWebPopup(
      popup: () async =>
          throw FirebaseAuthException(code: 'popup-blocked'),
      redirect: () async => redirectStarted = true,
    );
    expect(fallback, isNull);
    expect(redirectStarted, isTrue);

    // Kullanıcı popup'ı kapatırsa hata sessiz yutulmaz.
    await expectLater(
      signInWithWebPopup(
        popup: () async =>
            throw FirebaseAuthException(code: 'popup-closed-by-user'),
        redirect: () async {},
      ),
      throwsA(isA<AccountException>()
          .having((e) => e.error, 'error', AccountError.cancelled)
          .having((e) => e.code, 'code', 'popup-closed-by-user')),
    );
  });

  test('service worker Firebase Auth işleyicisine dokunmaz', () {
    final sw = File('web/service_worker.js').readAsStringSync();
    expect(sw, contains("startsWith('/__/')"));
  });

  test('hosting başlıkları redirect dönüşünü engellemez', () {
    final config = jsonDecode(File('firebase.json').readAsStringSync())
        as Map<String, dynamic>;
    final headers = ((config['hosting'] as Map<String, dynamic>)['headers']
            as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final globalHeaders =
        headers.firstWhere((entry) => entry['source'] == '**');
    final values = {
      for (final header in (globalHeaders['headers'] as List<dynamic>)
          .cast<Map<String, dynamic>>())
        header['key'] as String: header['value'] as String,
    };

    expect(values['Cross-Origin-Opener-Policy'], 'same-origin-allow-popups');
    expect(values['Cross-Origin-Embedder-Policy'], 'credentialless');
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

    expect(find.text('Hesapsız kullanıyorsun'), findsOneWidget);
    expect(find.text('Google ile giriş yap'), findsOneWidget);
    expect(find.text('Hesapsız devam et'), findsOneWidget);

    await tester.tap(find.text('Google ile giriş yap'));
    await tester.pumpAndSettle();
    expect(service.signInCalls, 1);
    expect(find.text('Ercan'), findsOneWidget);
    expect(find.text('ercan@example.com'), findsOneWidget);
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

    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Çıkış yapılsın mı?'), findsOneWidget);
    expect(
      find.textContaining('oyun kayıtların silinmez'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Çıkış yap'));
    await tester.pumpAndSettle();
    expect(service.signOutCalls, 1);
    expect(find.text('Hesapsız kullanıyorsun'), findsOneWidget);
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

    await tester.tap(find.text('Hesabı sil'));
    await tester.pumpAndSettle();
    expect(find.text('Hesabın silinsin mi?'), findsOneWidget);
    expect(find.textContaining('yeniden doğrulama'), findsOneWidget);

    await tester.tap(find.text('Hesabı kalıcı olarak sil'));
    await tester.pumpAndSettle();
    expect(service.deleteCalls, 1);
    expect(find.text('Hesapsız kullanıyorsun'), findsOneWidget);
  });
}
