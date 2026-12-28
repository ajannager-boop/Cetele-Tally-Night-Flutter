import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/settings/settings.dart';
import 'features/account/account_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  // Redirect dönüşü işareti senkron okunur; splash hesap ekranını açar.
  final pendingAccountReturn =
      preferences.getBool(pendingAccountReturnKey) ?? false;
  if (pendingAccountReturn) {
    unawaited(preferences.remove(pendingAccountReturnKey));
  }

  // Firebase başlatma ve redirect sonucu runApp'i BEKLETMEZ: dönüşte
  // bunlar takılırsa sayfa yeşil HTML arka planında kilitli kalıyordu.
  // Uygulama hemen açılır, hesap durumu arka planda güncellenir.
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      pendingAccountReturnProvider.overrideWithValue(pendingAccountReturn),
    ],
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CeteleApp(),
    ),
  );
  unawaited(_initAccount(container));
}

Future<void> _initAccount(ProviderContainer container) async {
  var ready = false;
  for (var attempt = 0; attempt < 3 && !ready; attempt++) {
    if (attempt > 0) {
      await Future<void>.delayed(Duration(seconds: 2 * attempt));
    }
    ready = await ensureFirebaseInitialized();
  }
  container.read(firebaseInitFailedProvider.notifier).set(!ready);
  if (!ready) return;
  container.read(firebaseReadyProvider.notifier).set(true);
  try {
    await FirebaseAccountService()
        .completeRedirectSignIn()
        .timeout(const Duration(seconds: 8));
  } on AccountException catch (e) {
    container.read(initialAccountErrorProvider.notifier).set(e.error);
  } catch (_) {
    container.read(initialAccountErrorProvider.notifier).set(AccountError.unknown);
  }
}
