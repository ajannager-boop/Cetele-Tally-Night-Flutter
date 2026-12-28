import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/settings/settings.dart';
import 'features/account/account_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  // Firebase başlatılamazsa (çevrimdışı ilk açılış, yapılandırma hatası)
  // uygulama misafir/offline tam çalışır; hesap ekranı durumu söyler.
  var firebaseReady = false;
  AccountError? initialAccountError;
  var pendingAccountReturn = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 8));
    firebaseReady = true;
    // Önceki sürümde popup hatasından redirect'e düşülmüş olabilir. Dönüş
    // sonucunu ilk kareden önce topla ki oturum durumu UI'da doğru görünsün.
    // Hata misafir/offline kullanımı engellemez.
    // Redirect dönüşü işareti: sonuç ne olursa olsun işaret temizlenir ve
    // kullanıcı hesap ekranına döner (başarıda profili, hatada hata metni).
    pendingAccountReturn =
        preferences.getBool(pendingAccountReturnKey) ?? false;
    if (pendingAccountReturn) {
      await preferences.remove(pendingAccountReturnKey);
    }
    try {
      await FirebaseAccountService()
          .completeRedirectSignIn()
          .timeout(const Duration(seconds: 8));
    } on AccountException catch (e) {
      initialAccountError = e.error;
    } catch (_) {
      initialAccountError = AccountError.unknown;
    }
  } catch (_) {
    firebaseReady = false;
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        firebaseReadyProvider.overrideWithValue(firebaseReady),
        initialAccountErrorProvider.overrideWithValue(initialAccountError),
        pendingAccountReturnProvider.overrideWithValue(pendingAccountReturn),
      ],
      child: const CeteleApp(),
    ),
  );
}
