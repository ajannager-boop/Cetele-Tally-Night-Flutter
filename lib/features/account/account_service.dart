import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/sync/sync_service.dart';
import '../../firebase_options.dart';

/// Hesap kullanıcısı (şartname v2 §2.2). E-posta yalnız kullanıcının
/// kendisine, hesap ekranında gösterilir; profile/buluta yazılmaz.
class AccountUser {
  const AccountUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  @override
  bool operator ==(Object other) =>
      other is AccountUser &&
      other.uid == uid &&
      other.email == email &&
      other.displayName == displayName &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode => Object.hash(uid, email, displayName, photoUrl);
}

/// Hesap işlemlerinde UI'ya taşınan hata türü; metin l10n'den gelir.
enum AccountError {
  cancelled,
  offline,
  popupBlocked,
  notConfigured,
  requiresRecentLogin,
  unknown,
}

class AccountException implements Exception {
  const AccountException(this.error, [this.code]);

  final AccountError error;
  final String? code;

  @override
  String toString() => 'AccountException($error, $code)';
}

/// Bulut verisi silme kancası. H1'de senkron yok, silinecek bulut verisi de
/// yok; H2 senkronla birlikte gerçek silme buraya bağlanır. Hesap silme
/// sırası kilitli: yeniden doğrulama → bulut verisi → Auth hesabı (§2.2).
abstract interface class CloudDataDeleter {
  Future<void> deleteCloudData(String uid);
}

class NoCloudDataDeleter implements CloudDataDeleter {
  const NoCloudDataDeleter();

  @override
  Future<void> deleteCloudData(String uid) async {}
}

abstract interface class AccountService {
  Stream<AccountUser?> watchUser();

  /// Web'de daha önce başlatılmış redirect girişinin sonucunu toplar.
  /// Uygulama açılışında bir kez çağrılmalıdır; redirect yoksa null döner.
  Future<AccountUser?> completeRedirectSignIn();

  /// Başarıda kullanıcı; kullanıcı vazgeçerse ya da web redirect başladıysa
  /// null. Hata [AccountException] olarak fırlar.
  Future<AccountUser?> signInWithGoogle();

  /// Web GIS akışını başlatır: düğme GIS tarafından çizilir, sonuç
  /// authenticationEvents üzerinden gelip signInWithCredential'a
  /// bağlanır. Hata [onError] ile UI'ya taşınır. Bir kez kurulur.
  Future<void> startWebGoogleSignIn({
    required void Function(AccountException error) onError,
  });

  Future<void> signOut();

  /// Yeniden kimlik doğrulama + bulut verisi + Auth hesabı silme.
  Future<void> deleteAccount();
}

/// Web OAuth istemci kimliği (gizli değildir; uygulamada taşınır).
/// Firebase Console'da Google sağlayıcısı açılınca oluşan
/// "Web client (auto created by Google Service)".
const googleWebClientId =
    '232872903013-e4c1idpadognglv512pmfn921nf708re.apps.googleusercontent.com';

class FirebaseAccountService implements AccountService {
  FirebaseAccountService({
    FirebaseAuth? auth,
    CloudDataDeleter? cloudDataDeleter,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _cloudDataDeleter = cloudDataDeleter ?? FirestoreCloudDataDeleter();

  final FirebaseAuth _auth;
  final CloudDataDeleter _cloudDataDeleter;
  bool _googleInitialized = false;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _webAuthSub;

  /// GIS dinleyicisi uygulama ömrü boyunca tek; hata alıcısı her açılışta
  /// tazelenir ki kapanmış ekranın ref'i kullanılmasın.
  void Function(AccountException error)? _webOnError;

  AccountUser? _map(User? user) => user == null
      ? null
      : AccountUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
        );

  @override
  Stream<AccountUser?> watchUser() {
    // İlk olay oturum geri yüklemesi bitince gelir; currentUser'ı hemen
    // yayınlamak girişli kullanıcıya bir an misafir ekranı gösteriyordu.
    return _auth.authStateChanges().map(_map).distinct();
  }

  @override
  Future<AccountUser?> completeRedirectSignIn() async {
    if (!kIsWeb) return _map(_auth.currentUser);
    try {
      // setPersistence burada ÇAĞRILMAZ: dönüşte kalıcılığı yeniden
      // ayarlamak bekleyen redirect sonucunu tüketebiliyor.
      final credential = await _auth.getRedirectResult();
      final user = _map(credential.user ?? _auth.currentUser);
      debugPrint('Çetele redirect sonucu: ${user?.uid ?? 'kullanıcı yok'}');
      return user;
    } on FirebaseAuthException catch (e) {
      throw accountExceptionFor(e.code);
    }
  }

  GoogleAuthProvider get _provider => GoogleAuthProvider()
    ..addScope('email')
    ..addScope('profile');

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    // Android'de google-services.json'daki web OAuth istemcisi kullanılır;
    // SHA-1 kayıtları ve güncel google-services.json şarttır (§2.1).
    await GoogleSignIn.instance.initialize(
      clientId: kIsWeb ? googleWebClientId : null,
      serverClientId: googleWebClientId,
    );
    _googleInitialized = true;
  }

  Future<AuthCredential> _androidCredential() async {
    await _ensureGoogleInitialized();
    final account = await GoogleSignIn.instance.authenticate(
      scopeHint: const ['email', 'profile'],
    );
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AccountException(AccountError.notConfigured, 'no-id-token');
    }
    return GoogleAuthProvider.credential(idToken: idToken);
  }

  @override
  Future<AccountUser?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // Web akışı GIS düğmesi üzerinden yürür (bkz.
        // startWebGoogleSignIn); bu çağrı yalnız dinleyiciyi kurar.
        // Firebase popup/redirect canlıda COOP/COEP altında sessizce
        // oturumsuz dönüyordu; GIS + signInWithCredential bu sınıfı
        // tamamen bypass eder.
        await startWebGoogleSignIn(
          onError: (e) => debugPrint('Çetele GIS hatası: ${e.code}'),
        );
        return _map(_auth.currentUser);
      }
      final credential = await _androidCredential();
      final cred = await _auth.signInWithCredential(credential);
      return _map(cred.user);
    } on AccountException {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw AccountException(mapGoogleSignInError(e.code), e.code.name);
    } on FirebaseAuthException catch (e) {
      throw accountExceptionFor(e.code);
    } catch (e) {
      throw AccountException(AccountError.unknown, '$e');
    }
  }

  @override
  Future<void> startWebGoogleSignIn({
    required void Function(AccountException error) onError,
  }) async {
    if (!kIsWeb) return;
    _webOnError = onError;
    if (_webAuthSub != null) return;
    await _ensureGoogleInitialized();
    _webAuthSub = GoogleSignIn.instance.authenticationEvents.listen(
      (event) async {
        if (event is! GoogleSignInAuthenticationEventSignIn) return;
        try {
          await signInWithGoogleIdToken(
            event.user.authentication.idToken,
            (credential) => _auth.signInWithCredential(credential),
          );
        } on AccountException catch (e) {
          _webOnError?.call(e);
        } catch (e) {
          _webOnError?.call(AccountException(AccountError.unknown, '$e'));
        }
      },
      onError: (Object e) {
        if (e is GoogleSignInException) {
          if (e.code == GoogleSignInExceptionCode.canceled) return;
          _webOnError?.call(
              AccountException(mapGoogleSignInError(e.code), e.code.name));
        } else {
          _webOnError?.call(AccountException(AccountError.unknown, '$e'));
        }
      },
    );
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw accountExceptionFor(e.code);
    } catch (e) {
      debugPrint('Çetele çıkış hatası: $e');
      throw AccountException(AccountError.unknown, '$e');
    }
    if (!kIsWeb) {
      try {
        await _ensureGoogleInitialized();
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Firebase oturumu kapandı; Google tarafı ikincil.
      }
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AccountException(AccountError.unknown, 'no-user');
    }
    try {
      // 1) Yeniden kimlik doğrulama (silme taze giriş ister).
      if (kIsWeb) {
        try {
          await user.reauthenticateWithPopup(_provider);
        } on FirebaseAuthException catch (e) {
          if (e.code == 'popup-blocked' ||
              e.code == 'operation-not-supported-in-this-environment') {
            throw const AccountException(
                AccountError.popupBlocked, 'reauth-popup-blocked');
          }
          rethrow;
        }
      } else {
        final credential = await _androidCredential();
        await user.reauthenticateWithCredential(credential);
      }
      // 2) Bulut verisi (H2'de gerçek silme bağlanır).
      await _cloudDataDeleter.deleteCloudData(user.uid);
      // 3) Auth hesabı en son silinir.
      await user.delete();
      if (!kIsWeb) {
        try {
          await GoogleSignIn.instance.disconnect();
        } catch (_) {}
      }
    } on AccountException {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AccountException(
            AccountError.cancelled, 'reauth-cancelled');
      }
      throw AccountException(mapGoogleSignInError(e.code), e.code.name);
    } on FirebaseAuthException catch (e) {
      throw accountExceptionFor(e.code);
    } catch (e) {
      debugPrint('Çetele hesap silme hatası: $e');
      throw AccountException(AccountError.unknown, '$e');
    }
  }
}

/// GIS'ten gelen ID token'ı Firebase oturumuna çevirir. Token yoksa
/// sessiz kalmaz, koduyla hata fırlar.
Future<void> signInWithGoogleIdToken(
  String? idToken,
  Future<UserCredential> Function(AuthCredential credential) signIn,
) async {
  if (idToken == null || idToken.isEmpty) {
    throw const AccountException(AccountError.notConfigured, 'no-id-token');
  }
  try {
    await signIn(GoogleAuthProvider.credential(idToken: idToken));
  } on FirebaseAuthException catch (e) {
    throw accountExceptionFor(e.code);
  }
}

/// Redirect dönüşünde hesap ekranının açılacağını belirten kalıcı işaret.
const pendingAccountReturnKey = 'pending_account_return';

/// Açılışta redirect dönüşü bekleniyor muydu? main() işareti okuyup
/// temizledikten sonra buraya yazar; splash hesap ekranını açar.
final pendingAccountReturnProvider = Provider<bool>((ref) => false);

/// Hata kodunu konsola yazar (kullanıcı raporunda kod görünür olmalı).
AccountException accountExceptionFor(String code) {
  debugPrint('Çetele hesap hatası: $code');
  return AccountException(mapFirebaseAuthError(code), code);
}

AccountError mapFirebaseAuthError(String code) => switch (code) {
      'network-request-failed' => AccountError.offline,
      'popup-blocked' || 'cancelled-popup-request' => AccountError.popupBlocked,
      'popup-closed-by-user' || 'user-cancelled' => AccountError.cancelled,
      'operation-not-allowed' ||
      'unauthorized-domain' ||
      'invalid-api-key' ||
      'api-key-not-valid' ||
      'app-not-authorized' ||
      'invalid-credential' =>
        AccountError.notConfigured,
      'requires-recent-login' => AccountError.requiresRecentLogin,
      _ => AccountError.unknown,
    };

AccountError mapGoogleSignInError(GoogleSignInExceptionCode code) =>
    switch (code) {
      GoogleSignInExceptionCode.canceled => AccountError.cancelled,
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
        AccountError.notConfigured,
      GoogleSignInExceptionCode.uiUnavailable => AccountError.popupBlocked,
      _ => AccountError.unknown,
    };

/// Firebase başlatılabildi mi? Başlatılamazsa uygulama misafir/offline
/// tam çalışır; hesap ekranı bunu anlaşılır mesajla söyler.
final firebaseReadyProvider =
    NotifierProvider<FirebaseReadyNotifier, bool>(FirebaseReadyNotifier.new);

class FirebaseReadyNotifier extends Notifier<bool> {
  FirebaseReadyNotifier([this._initial = false]);

  final bool _initial;

  @override
  bool build() => _initial;

  void set(bool value) => state = value;
}

/// Firebase'i başlatır; zaten başlatılmışsa (duplicate-app) hazır sayar.
/// Başlatma hatası yutulmaz, konsola yazılır ve false döner — hesap ekranı
/// butonu pasif bırakmak yerine girişte yeniden dener.
Future<bool> ensureFirebaseInitialized() async {
  if (Firebase.apps.isNotEmpty) return true;
  for (var attempt = 0; attempt < 2; attempt++) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ).timeout(const Duration(seconds: 8));
      return true;
    } on FirebaseException catch (e) {
      if (e.code == 'duplicate-app') return true;
      debugPrint('Çetele Firebase başlatma hatası: ${e.code} ${e.message}');
    } catch (e) {
      debugPrint('Çetele Firebase başlatma hatası: $e');
    }
  }
  return Firebase.apps.isNotEmpty;
}

/// Firebase başlatma kesin olarak başarısız oldu mu? Başlatma sürerken
/// false kalır; hesap ekranı "yapılandırılmamış" uyarısını yalnız
/// kesin başarısızlıkta gösterir (sürerken göstermek kullanıcıyı
/// yanıltıyordu).
final firebaseInitFailedProvider =
    NotifierProvider<FirebaseInitFailedNotifier, bool>(
        FirebaseInitFailedNotifier.new);

class FirebaseInitFailedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final accountServiceProvider = Provider<AccountService>(
  (ref) => FirebaseAccountService(),
);

/// Açılışta redirect sonucu toplanırken oluşan hata. Misafir kullanımı
/// engellemez; hesap ekranında kullanıcıya gösterilir.
final initialAccountErrorProvider =
    NotifierProvider<InitialAccountErrorNotifier, AccountException?>(
        InitialAccountErrorNotifier.new);

class InitialAccountErrorNotifier extends Notifier<AccountException?> {
  @override
  AccountException? build() => null;

  void set(AccountException? value) => state = value;
}

final accountUserProvider = StreamProvider<AccountUser?>((ref) {
  if (!ref.watch(firebaseReadyProvider)) {
    return Stream<AccountUser?>.value(null);
  }
  return ref.watch(accountServiceProvider).watchUser();
});
