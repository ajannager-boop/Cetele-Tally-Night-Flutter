import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase istemci yapılandırması (gizli değildir; güvenlik kurallardadır).
/// iOS devre dışıdır (şartname v2 §0): hedef Android + PWA.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Çetele Firebase yalnız Android ve web/PWA için yapılandırıldı.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDS1osmv-J6iXuKDTi7-kubaJE1pZWJHsA',
    appId: '1:232872903013:web:4e3d892ebc34eb1b9fe18c',
    messagingSenderId: '232872903013',
    projectId: 'cetele-tally-night',
    // authDomain uygulama alan adıyla aynı: Firebase Hosting __/auth
    // işleyicisini bu alan adında sunar. Farklı alan adı (firebaseapp.com)
    // Chrome'un üçüncü taraf depolama bölümlemesinde redirect dönüşünde
    // oturumun kaybolmasına yol açıyordu.
    authDomain: 'cetele-tally-night.web.app',
    storageBucket: 'cetele-tally-night.firebasestorage.app',
    measurementId: 'G-K7ZBF6ZFB6',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCwh3FICjeBghQyhofyCaOQt7JAIZTQ12s',
    appId: '1:232872903013:android:03c0fe5b3668b9ec9fe18c',
    messagingSenderId: '232872903013',
    projectId: 'cetele-tally-night',
    storageBucket: 'cetele-tally-night.firebasestorage.app',
  );
}
