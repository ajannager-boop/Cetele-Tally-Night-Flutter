# Çetele - Tally Night — Yayın Notları (Paket 13)

## Genel bilgiler

- Uygulama adı: **Çetele - Tally Night**
- Paket / Bundle ID: **com.nagerlabs.cetele**
- Sürüm: `pubspec.yaml` → `version: 1.0.2+3` (versionName 1.0.2, versionCode 3)
- Veri konumu: tüm veriler cihazda (SQLite). Hesap, bulut senkronu, reklam,
  analitik, push yoktur. Ağ yalnızca isteğe bağlı geri bildirim formu
  (Formspree) ve gizlilik politikası bağlantısı için kullanılır.

## PWA / Firebase Hosting

- Derleme: `flutter build web --release --web-content-hash --no-web-resources-cdn`
  → çıktı `build/web/`. `--web-content-hash` giriş dosyaları dışındaki
  varlıklara içerik hash'i ekler ve `precache_manifest.json` üretir
  (custom service worker bunu okur); `--no-web-resources-cdn` CanvasKit/Wasm
  kaynaklarını CDN yerine uygulamaya gömer (çevrimdışı için şart).
- Drift web (Wasm): `web/sqlite3.wasm` (sqlite3 3.9.4 sürümü) ve
  `web/drift_worker.js` (drift 2.36.0) `AppDatabase` içindeki
  `DriftWebOptions` ile kullanılır; build çıktısına kopyalanır ve
  `precache_manifest.json` üzerinden service worker önbelleğine girer.
- `firebase.json`: `public: build/web`, SPA rewrite (`**` → `/index.html`),
  cache başlıkları (`index.html` / `flutter_bootstrap.js` / `service_worker.js` /
  `precache_manifest.json` / `flutter_service_worker.js` → no-cache;
  `*.js`/`*.wasm` → 1 saat; `/assets/**` → 1 gün).
- Hosting projesi `.firebaserc` ile bağlıdır (`default` → `cetele-tally-night`).
  Canlı URL: **https://cetele-tally-night.web.app**. Güncelleme için:
  1. `flutter build web --release --web-content-hash --no-web-resources-cdn`
  2. `firebase deploy --only hosting`
- PWA manifesti: `web/manifest.json` — ad, kısa ad, `id`, `start_url`, `scope`,
  `display: standalone`, `theme_color` / `background_color: #06130B`,
  192/512 + maskable ikonlar. `index.html` içinde `theme-color` meta etiketi var.
- Service worker: Flutter 3.50'nin ürettiği `flutter_service_worker.js`
  yalnızca eski kaydı kaldıran bir stub olduğundan uygulama kendi
  `web/service_worker.js` dosyasını kullanır ve `index.html` içinden kaydeder.
  `web/flutter_bootstrap.js` `serviceWorkerSettings` olmadan `_flutter.loader.load()`
  çağırır. `service_worker.js` kurulumda `precache_manifest.json`'daki tüm
  dosyaları (sqlite3.wasm, drift_worker.js, ikonlar, fontlar, canvaskit)
  önbelleğe alır; giriş dosyaları (index.html, flutter_bootstrap.js, manifest)
  ağ-öncelikli, hash'li varlıklar önbellek-önceliklidir; gezinme istekleri
  çevrimdışıyken önbellekteki `index.html`'e düşer. Yeni deploy'da
  index.html/flutter_bootstrap.js ağdan taze alınır ve yeni hash'li varlıklar
  önbelleğe eklenir.
- Lighthouse kurulabilirlik kontrolü: Chrome DevTools → Application →
  Manifest + Service Workers; Lighthouse "Installable" kategorisi.
- Çevrimdışı açılış testi (not): İlk açılışta service worker tüm varlıkları
  (wasm, gif, ikonlar dahil) önbelleğe alır. İkinci açılışta ağ kapatılıp sayfa
  yenilendiğinde uygulama açılır; veriler tarayıcının IndexedDB/OPFS
  deposunda korunur. Site verileri temizlenirse veriler de silinir (yedek JSON
  alınmalıdır).

## Android — Play Store'da mevcut uygulamanın güncellenmesi

1. Paket adı aynı: `com.nagerlabs.cetele` (`android/app/build.gradle.kts`).
2. İmza: Play'deki mevcut uygulamanın **upload keystore**'u kullanılır.
   `android/key.properties.example` dosyasını `android/key.properties` olarak
   kopyalayıp keystore yolu ve şifreleri girilir. Dosya `.gitignore`'dadır
   (repoya girmez). Dosya yoksa release derlemesi geliştirme için debug
   imzasına düşer — mağaza yüklemesi için `key.properties` zorunludur.
3. Sürüm: `pubspec.yaml` içindeki `version: 1.0.2+N`. **N (versionCode)
   Play Console'daki mevcut versionCode'dan büyük olmalıdır**; gerekirse artırın.
4. Derleme: `flutter build appbundle --release` →
   `build/app/outputs/bundle/release/app-release.aab`
   (veya `flutter build apk --release`).
5. Play Console → uygulama → **Yeni sürüm oluştur** → AAB'yi yükle → inceleme
   notları → gönder.
6. İzinler: yalnız `INTERNET` (geri bildirim POST'u). Konum, kamera, kişiler
   vb. izin istenmez.
7. **Data safety** formu: "Veri toplanmıyor / paylaşılmıyor" seçilir.
   İstisna: kullanıcının kendi isteğiyle gönderdiği geri bildirim formu
   (kategori, isteğe bağlı isim, mesaj, cihaz bilgisi) — isteğe bağlı,
   kullanıcı tarafından sağlanan içerik; HTTPS ile iletilir (Formspree);
   hesap yoktur, silme talebi e-posta ile.

## iOS — App Store

1. Bundle ID: `com.nagerlabs.cetele` (Xcode → Runner → Signing &
   Capabilities; Apple Developer hesabında App ID).
2. Görünen ad: `Çetele - Tally Night`, bundle adı `Çetele`
   (`ios/Runner/Info.plist`). Uygulama ikon seti tek kaynak
   `assets/images/cetele_icon.png`'den üretildi:
   `dart run tool/generate_ios_icons.dart` (AppIcon.appiconset).
3. Sürüm: `CFBundleShortVersionString` / `CFBundleVersion` =
   `FLUTTER_BUILD_NAME` / `FLUTTER_BUILD_NUMBER` (pubspec'ten, dinamik).
4. İzin metinleri: uygulama hiçbir sistem izni istemez (kamera, konum,
   kişiler, takip yok); bu nedenle `Info.plist`'e kullanım açıklaması
   eklenmedi.
5. App Store Connect:
   - Yeni uygulama oluştur (ad, birincil dil, bundle ID).
   - Fiyat: Ücretsiz.
   - **App Privacy**: "Data Not Collected" seçilir; yalnız kullanıcı geri
     bildirim formunu gönderirse içerik Formspree'ye iletilir (isteğe bağlı,
     kullanıcı tarafından sağlanan içerik).
   - İnceleme notları: hesap girişi yok; reklam yok; uygulama içi satın alma
     yok; veriler cihazda; geri bildirim isteğe bağlı ve internet ister.
   - Ekran görüntüleri (iPhone 6.7" ve 6.5" en az) + açıklama + anahtar kelimeler.
6. Xcode → Archive → App Store Connect'e yükle → TestFlight → incelemeye
   gönder.

## Bilinen kabuller

- Gizlilik politikası adresi ve geri bildirim e-posta yedeği şartnamede
  verilmediğinden `lib/core/app_links.dart` içinde ürün adresleriyle
  dolduruldu; gerçek adreslerle değiştirilmelidir.
- Sürüm metni uygulamada dinamiktir (`package_info_plus`); Ayarlar → Hakkında
  bölümünde gösterilir.
- Firebase Auth / Firestore / App Check / analitik eklenmedi (kapsam dışı).
