# Çetele gece özeti — 31 Aralık 2026 sabahı

## Önce en önemlisi: push bekliyor ⚠️
Gece çalışması **yalnız bu ortamda yerel commit** olarak duruyor; GitHub'a
push edilmedi, canlıya çıkmadı. Canlı sürüm hâlâ `f3768e7` (biten oyun
düzeltmesi). Onay verirsen 9 commit birlikte push edilir, ardından
hosting + Firestore kuralları aynı yayında deploy edilir ve canlıda
doğrulanır. Kurallar ile istemci birlikte yayınlanmalı; biri olmadan
diğeri eksik kalır.

- Sürüm: **1.1.0+4** (pubspec)
- Yerel baş: `de05a07`
- Tam regresyon (10. tur): `flutter analyze` temiz, **378/378 test yeşil**
- 10. turda yeni özellik eklenmedi, kritik hata bulunmadı.

## Gece yapılanlar (9 commit, 105 dosya)
1. `c69ae90` Kullanıcı adı değiştirme + etiketlere/aynalara yansıma;
   Küt oyuncu seçim mesajları alta taşındı; Android akış paritesi
   (detay: `cetele-akis-karsilastirma.md`).
2. `ef407e3` 2. tarama: kural güvenliği, senkron LWW/tombstone,
   üst bar ve akış paritesi.
3. `e732b38` 3. tarama: kural/senkron kenar durumları, a11y, performans.
4. `b4ef086` 4. tarama: motor kenar durumları, etiket/yedek,
   performans ve metin.
5. `056a6f5` 5. tarama: ölü ARB temizliği, siz üslubu, EN çoğullar,
   geçmiş özet sorgusu, PWA/cache.
6. `c07bc87` 6. tarama: kural sıkılaştırma, hesap sahipliği, resume
   senkronu, hata metinleri, onboarding, parite.
7. `de94e69` 7. tarama: tam yolculuk testleri (kurulum→oyun→bitiş→
   rövanş, 8 oyun), paylaşım/araçlar/ayarlar, rehber doğruluğu.
8. `6fba911` 8. tarama: takım paylaşım sıralaması, geçmişten paylaşım,
   uzun isim/odak/boş durum.
9. `de05a07` 9. tarama: release hazırlığı, adaptive ikon, yedek
   kuralları, gizlilik/Data Safety taslakları (`docs/` altında).

## Senin kontrolün (öncelik sırası)
1. Push + deploy onayı (tek adımda hepsi gider).
2. İki hesapla canlı etiket testi: ekle → etiket → kabul → canlı skor
   → bitiş → final tablosu; ikinci oyunda red + paylaşım kapalı.
3. Kullanıcı adı değiştirme + arama; hesabın bağlı olduğu oyunda
   adın güncellendiğini gör.
4. Web hesap silme re-auth canlı testi.
5. Gerçek Android yedeği import + tablet görünümü.

## Kalan riskler / açıklar
- **Canlı doğrulama yok:** gece işi test + kod incelemesiyle doğrulandı;
  gerçek telefon/iki hesap/Firestore emülatör kural testi yapılmadı.
  Kural senaryoları kural-metni + mantık testleriyle kapsandı.
- **Android Google girişi:** SHA-1/SHA-256 kayıtları (debug + upload +
  Play App Signing) ve taze `google-services.json` olmadan çalışmaz
  (Y1 işi).
- **Y1 yayın hazırlığı:** Data Safety/privacy/mağaza metinleri
  taslakları hazır ama Console'a işlenmedi; 2027-01-04 üretim
  başvurusu ve ilk üretim Android 1.0.2 ile, Flutter sonra aynı paket
  güncellemesi olarak gidecek.
- **Sunucu işi gerektirenler:** günlük etiket spam sınırı istemcide
  (sunucu sayacı/Cloud Functions kararı), hesap silmede başkalarının
  ayna/engel kayıtlarındaki anlık görüntüler istemciyle silinemez
  (cascade için Cloud Function), paylaşım aç-kapa eski kabulü
  canlandırıyor mu ürün onayı bekliyor, etiket silip yeniden etiket
  tam engeli sunucu sayacı ister.
- **Bilinçli farklar:** Küt oyun/görev/skor ekranı yapısı panel içi,
  ana ekran widget'ı yok, serif font platform farkı, hesap/senkron/
  etiket ekstraları Android'de yok.
- API anahtarı kısıtlamaları + App Check kararı (zorlama başta kapalı).

## Sıradaki adım
Onayını ver, push + hosting/kural deploy + canlı doğrulama yapayım;
sonra yukarıdaki iki hesap testini birlikte yaparız.
