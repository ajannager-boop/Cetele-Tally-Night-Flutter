import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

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

  /// Başarıda kullanıcı; kullanıcı vazgeçerse ya da web redirect başladıysa
  /// null. Hata [AccountException] olarak fırlar.
  Future<AccountUser?> signInWithGoogle();

  Future<void> signOut();

  /// Yeniden kimlik doğrulama + bulut verisi + Auth hesabı silme.
  Future<void> deleteAccount();
}

class FirebaseAccountService implements AccountService {
  FirebaseAccountService({
    FirebaseAuth? auth,
    CloudDataDeleter cloudDataDeleter = const NoCloudDataDeleter(),
  })  : _auth = auth ?? FirebaseAuth.instance,
        _cloudDataDeleter = cloudDataDeleter;

  final FirebaseAuth _auth;
  final CloudDataDeleter _cloudDataDeleter;
  bool _googleInitialized = false;

  AccountUser? _map(User? user) => user == null
      ? null
      : AccountUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
        );

  @override
  Stream<AccountUser?> watchUser() => _auth.authStateChanges().map(_map);

  GoogleAuthProvider get _provider => GoogleAuthProvider()
    ..addScope('email')
    ..addScope('profile');

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    // Android'de google-services.json'daki web OAuth istemcisi kullanılır;
    // SHA-1 kayıtları ve güncel google-services.json şarttır (§2.1).
    await GoogleSignIn.instance.initialize();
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
        try {
          final cred = await _auth.signInWithPopup(_provider);
          return _map(cred.user);
        } on FirebaseAuthException catch (e) {
          // COOP başlığı (Drift Wasm için same-origin) popup'ı engelleyebilir;
          // PWA'da da redirect yedeği kullanılır (§2.2).
          if (e.code == 'popup-blocked' ||
              e.code == 'popup-closed-by-user' ||
              e.code == 'cancelled-popup-request' ||
              e.code == 'operation-not-supported-in-this-environment') {
            await _auth.signInWithRedirect(_provider);
            return null; // Sayfa yönleniyor; dönüşte oturum sessiz yüklenir.
          }
          rethrow;
        }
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
      throw AccountException(mapFirebaseAuthError(e.code), e.code);
    } catch (e) {
      throw AccountException(AccountError.unknown, '$e');
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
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
        throw const AccountException(AccountError.cancelled, 'reauth-cancelled');
      }
      throw AccountException(mapGoogleSignInError(e.code), e.code.name);
    } on FirebaseAuthException catch (e) {
      throw AccountException(mapFirebaseAuthError(e.code), e.code);
    }
  }
}

AccountError mapFirebaseAuthError(String code) => switch (code) {
      'network-request-failed' => AccountError.offline,
      'popup-blocked' || 'cancelled-popup-request' => AccountError.popupBlocked,
      'popup-closed-by-user' || 'user-cancelled' => AccountError.cancelled,
      'operation-not-allowed' ||
      'unauthorized-domain' ||
      'invalid-api-key' =>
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
final firebaseReadyProvider = Provider<bool>((ref) => false);

final accountServiceProvider = Provider<AccountService>(
  (ref) => FirebaseAccountService(),
);

final accountUserProvider = StreamProvider<AccountUser?>((ref) {
  if (!ref.watch(firebaseReadyProvider)) {
    return Stream<AccountUser?>.value(null);
  }
  return ref.watch(accountServiceProvider).watchUser();
});
