# Çetele - Tally Night

Çetele skor defterinin Flutter sürümü (Android + iOS + PWA).

## Geliştirme

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter run -d android
```

Ürün şartnamesi: [`cetele-flutter-tasima-sartnamesi.md`](cetele-flutter-tasima-sartnamesi.md).

## Yayın / build

- Web (PWA): `flutter build web --release --web-content-hash --no-web-resources-cdn`
  → `build/web/`. Drift web için `web/sqlite3.wasm` ve `web/drift_worker.js`
  gereklidir (repoda mevcut). Çevrimdışı önbellek: `web/service_worker.js`
  (`precache_manifest.json`'ı önbelleğe alır) ve `web/flutter_bootstrap.js`.
  Firebase Hosting ayarı: [`firebase.json`](firebase.json); SPA rewrite +
  cache başlıkları. Canlı adres: **https://cetele-tally-night.web.app**
  (`cetele-tally-night` projesi, `.firebaserc`). Güncelleme:
  `firebase deploy --only hosting`.
- Android: `flutter build appbundle --release`. Mağaza imzası için
  `android/key.properties` (örnek: `android/key.properties.example`,
  `.gitignore`'da) — Play'de mevcut upload keystore'u ile imzalanır.
- iOS: `ios/` Xcode projesi; bundle ID `com.nagerlabs.cetele`. İkonlar
  `dart run tool/generate_ios_icons.dart` ile üretilir.
- Mağaza adımları, veri güvenliği/gizlilik etiketi ve çevrimdışı test notu:
  [`docs/store-notes.md`](docs/store-notes.md).
