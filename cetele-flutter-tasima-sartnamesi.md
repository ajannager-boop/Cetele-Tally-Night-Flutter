# Çetele — Flutter Taşıma Şartnamesi

Hazırlanma: 26 Aralık 2026. Kaynak: Kotlin/Jetpack Compose uygulaması, repo
`Cetele-Tally-Night`, main `ce2baf3`, sürüm 1.0.2 (167 birim + 39 UI testi).
Hedef: Flutter ile tek kod tabanından **Android + iOS + PWA** (Elver altyapısı:
Flutter + Firebase Hosting). Uygulama kimliği: **Çetele - Tally Night**,
paket `com.nagerlabs.cetele`.

Bu belge, taşıma işini VS Code'da ücretsiz dil modelleriyle (Cline/DeepSeek/
Ember) yapacak kişi içindir. Çalışma biçimi: her görev paketi (§7) ayrı
branch'te, tek oturumda uygulanır; Muse her paketin diff'ini bu şartnameye
göre denetler. Şartname ile kod çelişirse **kod + testler** esastır, fark
denetimde raporlanır.

---

## 1. Ürün kapsamı

### 1.1 Kapsam içi (birebir taşınacak)

- 8 oyun: **Küt / Amerikano, King, Okey 101, Klasik Okey, Batak, Pişti,
  Tavla, Özel Oyun** (kullanıcının tanımladığı serbest skor oyunu).
- Oyuncu kayıtları (arşivleme = soft-delete), oyuncu profili (kafa kafaya),
  oyun geçmişi + detay (kümülatif grafik, el düzenleme + audit log),
  istatistikler, araçlar (zar, yazı-tura, sayaç, isim seçici), rehber
  (7 oyun, TR/EN), ayarlar, geri bildirim (Formspree), skor kartı paylaşımı
  (PNG + metin yedeği), JSON yedek dışa/içe aktarma (önizlemeli, atomik).
- Ana sayfa "Devam et": son 10 aktif oyun, en yenisi açık kart, diğerleri
  katlı liste; aktif oyun silme (onaylı).
- **İki adımlı kurulum standardı** (tüm oyunlarda): 1. adım oyuncu seçimi,
  2. adım kurulum seçenekleri. Küt'te akış daha uzundur (oyuncu → seçenekler
  → koltuk sırası → ilk konuşan → hazır özeti) ve aynen korunur.
- **Küt puan girişi yalnız sayı**: negatif yok, `+`/`-` ifadesi yok, boş alan
  geçersiz. (Ürün kararı; ifade desteği geri getirilmeyecek.)
- El kaydı sonrası snackbar + **Geri al**; kalıcı geri alma butonu (onaylı);
  geri almada giriş formu geri alınan elin verisiyle dolu açılır.
- Erken bitirme her oyunda (onaylı). Rövanş.
- TR + EN dil, koyu tema varsayılan (açık/sistem seçenek), tablet iki sütun.
- Açılış GIF'i ("Çaylar demleniyor…", 3 sn, dokunmayla atlanır), çay bardağı
  ikonu/kimliği.

### 1.2 Kapsam dışı (yapılmayacak)

- **Ana ekran widget'ı** (Android'de var; Flutter'da platform kanalı ister —
  ayrı kalem, bu taşımada yok).
- **PDF/Excel çıktısı** (kullanıcı kararı: gereksiz).
- Hesap, bulut senkronu, reklam, takip/analitik, push bildirimi.
  Konum korunur: **hesapsız, reklamsız, çevrimdışı, veri cihazda.**
  Firebase'den yalnızca Hosting (PWA) kullanılır; Auth/Firestore yok.
- Yeni oyun, yeni dil, dinamik renk (Material You), kayıtlı oyuncu grupları
  (şemadaki ölü `saved_squads` tablosu taşınmaz), tur notu, çok adımlı
  geri alma/redo.
- Eski Android DB dosyasının doğrudan göçü: veri taşıma yolu **yedek JSON**
  içe aktarmadır (§3.4). Eski yedek dosyası Flutter sürümünde açılabilmelidir.

### 1.3 Kurallar politikası (ürün kararı, tüm oyunlarda)

1. **En yaygın kurallar varsayılandır.**
2. **Özel/ev kuralları yalnızca opt-in seçenek** olarak gelir.
3. Kaynaklarda puanlar farklıysa yaygın değer varsayılan olur ama **puanlar
   kurulumda elle ayarlanabilir** ("Puan ayarları" bölümü).
4. Eski oturum/yedek uyumu: config'de anahtar yoksa **eski davranış** geçerlidir;
   yeni varsayılan yalnız yeni oyuna uygulanır (§4.0 ve oyun bölümlerindeki
   "eski uyum" notları). Bu kural veri uyumunun bel kemiğidir; varsayılanları
   tek yerden güncellemek eski oyunların hesabını değiştirir, yasaktır.

---

## 2. Mimari

### 2.1 Teknoloji seçimleri

| Konu | Seçim | Gerekçe |
|---|---|---|
| Framework | Flutter (Elver ile aynı sürüm çizgisi, Dart SDK ≥3.6) | Android+iOS+PWA tek kod |
| State | **Riverpod** (`flutter_riverpod`) | Elver'de kullanılıyor; test edilebilir |
| Yerel DB | **Drift** (SQLite) | İlişkisel şema birebir (§3), UNIQUE/FK kısıtları, migration, web'de Wasm SQLite. Hive reddedildi: ilişkisel sorgu (aktif özet, istatistik, FK bütünlüğü) ve kısıtlar yok |
| Ayarlar | `shared_preferences` | DataStore karşılığı; 5 anahtar (§3.5) |
| i18n | `flutter_localizations` + ARB (`generate: true`) | Elver ile aynı; TR+EN, 584'er string |
| Paylaşım | `share_plus` + `RepaintBoundary`/canvas PNG | Skor kartı |
| Dosya seçimi | `file_picker` / `file_selector` | Yedek içe/dışa (web uyumlu olmalı) |
| Hosting | Firebase Hosting (yeni proje veya Elver projesinde ayrı site) | PWA; App Check/Auth yok |
| Lint | `flutter_lints`, `dart analyze` temiz | Her pakette kapı |

Bağımlılık eklemek pakette gerekçelendirilir; Elver'de olmayan ağır paket
(örn. Firebase Auth/Firestore, ML Kit) eklenmez.

### 2.2 Klasör yapısı

```
lib/
  main.dart                 # bootstrap, tema/dil yükleme, splash GIF
  app.dart                  # MaterialApp, router, tema
  core/
    db/                     # Drift tabloları, DAO'lar, migration
    model/                  # GameType, GameDefinitions (varsayılanlar, kazanan)
    meta_codec.dart         # key=value; codec (§3.2) — tek yerden
    backup/                 # yedek dışa/içe + doğrulama
    settings/               # ayarlar deposu
    theme/                  # renkler, tipografi, marka arka planı
    widgets/                # ortak bileşenler (kart, avatar, boş durum…)
  games/
    kut/  king/  okey101/  okey_classic/  batak/  pisti/  tavla/  custom/
                            # her oyunda: engine.dart (saf Dart), panel.dart
  features/
    home/ players/ profile/ history/ statistics/ tools/ guide/
    settings/ feedback/ setup/ game/ result/
  l10n/                     # app_tr.arb, app_en.arb
test/                       # altın testler (§6), lib/ yapısını yansıtır
```

Kurallar:
- **Motorlar saf Dart'tır**: `games/*/engine.dart` Flutter, DB ve l10n
  import etmez; girdi config + el verisi, çıktı skorlar/kazanan. Altın
  testler bunları doğrudan koşar.
- UI, motor hesabını kopyalamaz; tek hesap yeri motordur.
- Config/meta anahtar adları Kotlin'dekiyle **birebir aynı string'lerdir**
  (§3.2, §4). Dart tarafında sabitlerle tanımlanır ama değer değişmez.

### 2.3 Tema ve kimlik

- Varsayılan **koyu tema ("gece masası")**; Sistem/Açık/Koyu seçilebilir.
  Dinamik renk kapalı.
- Marka renkleri: yeşil `#096526`, derin yeşil `#052E14`, gece `#06130B`,
  altın `#F2C14E`, krem `#FFF3E0`, çay kızılı `#7A1E0E`, açık çay `#E07A4A`,
  nane `#7FD6A4`. Tam Material3 şemaları (koyu+açık) Kotlin kaynağından
  birebir alınır: `ui/theme/Color.kt` (koyu: primary altın/on `#2E1F00`,
  background `#06130B`, surface `#0B1F12`, onSurface krem; açık: primary
  `#096526`, background `#F7F3E8`, surface `#FFFCF4`).
- Arka plan: dikey degrade + sağ üstte altın, sol altta yeşil radyal ışıma +
  silik çetele çentikleri (`ui/design/Brand.kt:BrandBackground`).
- Kartlar 26dp köşe, elevasyon 0; şekiller XS10/S14/M20/L28/XL36.
  Başlıklarda serif, gövdede sans, skor rakamları kalın.
- Oyun vurgu degradeleri: Küt `#096526→#12A150`, King `#8F6B14→#F2C14E`,
  101 `#0E5A6E→#1B9AAA`, Klasik `#14532D→#7FD6A4`, Batak `#3B2E6E→#7C6BD9`,
  Pişti `#7A1E0E→#E07A4A`, Tavla `#6E3B12→#D98E4A`, Özel `#5A2E6E→#B06BD9`.
- Avatar: baş harfler krem, 8 degrade (kontrast ≥4.5:1, testli):
  `#0B4A24→#0E7A3C`, `#6E520E→#8A650F`, `#7A1E0E→#B44A1F`, `#0E5A6E→#14707E`,
  `#3B2E6E→#5F4FC4`, `#6E2E4A→#B23A6E`, `#14532D→#1E7A4C`, `#37474F→#546E7A`.
  `colorIndex = (max+1) % 8`.
- Altın metin temaya duyarlı: koyuda `#F2C14E`, açıkta `#8F6B14`.

### 2.4 Adaptif düzen (tablet)

Breakpoint'ler: dar <600dp, geniş ≥600, çok geniş ≥840, kısa yükseklik <480.
İçerik ortalanır: liste/form max 840, kart ızgaraları max 1080, diyalog max
560. ≥600: oyuncular/rehber/oyun seçimi/diğer aktif oyunlar 2 sütun, araçlar
2×2. ≥840: **oyun ekranı iki sütun** (solda başlık+toplamlar+aksiyonlar,
sağda sabit 400dp giriş paneli+cezalar); ana sayfa kartları 4'ü tek satır;
oyun seçimi 3 sütun (≥1200'de 4). Dar↔geniş geçişte form durumu korunur.

### 2.5 Ortak davranış sözleşmeleri

- **Çift dokunma koruması**: yazma işlemleri (el kaydı, tur açma, ceza,
  oyuncu ekle/düzenle/arşivle, oyun başlatma, rövanş, paylaşım) sürerken
  ikinci çağrı sessizce yok sayılır; butonlar `busy` ile kilitlenir.
  Navigasyonda aynı ekran üst üste eklenmez; kök pop edilmez.
- **Form durumu dayanıklılığı**: giriş formları rotasyon/süreç ölümünde
  korunur; anahtar oturum+panel+alan içerir (başka oturumun formu sızmaz);
  (oturum, el, undo) değişince sıfırlanır → yeni el boş, undo sonrası form
  geri alınan elden dolu.
- **Yükleme durumları**: veri gelmeden boş-durum flaşı yok (spinner+metin);
  yükleme hatasında hata metni + **Tekrar dene**; oyun bulunamazsa
  **Ana sayfa** yolu. Küt alt ekranlarında aktif oyun geri yüklenene kadar
  içerik çizilmez.
- **Ses/titreşim**: el kaydı/ceza/oyun bitişinde kısa geri bildirim,
  ayarlara saygılı.
- **Skor girişi**: manuel skor boş=0, ±1.000.000 dışı/geçersiz → Kaydet
  kapalı (sessizce 0 kaydedilmez); sanitize başta tek `-`, ≤7 hane.
  Küt: yalnız rakam ≤7 hane. 101 kalan taş: yalnız rakam ≤4 hane.
- **Sürüm metni dinamik** (`pubspec` version), hardcode yasak.

---

## 3. Veri modeli

Kaynak: `core/data/Entities.kt`, `AppDatabase.kt` (Room, `cetele.db`, v5).
Drift şeması tablo/kısıtlarıyla birebir kurulur. Zaman damgaları epoch ms
`int`, puanlar işaretli `int`, PK'lar autoincrement.

### 3.1 Tablolar

| Tablo | Alanlar | Kısıtlar/not |
|---|---|---|
| `players` | id, firstName, lastName="", colorIndex=0, createdAt, archived=false | soft-delete yalnız burada; hard-delete yok |
| `game_sessions` | id, gameType (enum adı string), configJson="{}", status="ACTIVE"/"FINISHED", createdAt, finishedAt? | |
| `session_players` | id, sessionId, playerId, seatOrder, teamIndex? (hep null, ölü alan) | FK CASCADE ×2; UNIQUE(sessionId,playerId), INDEX(playerId) |
| `rounds` | id, sessionId, roundIndex (1 tabanlı), metaJson="{}", note? (hep null, ölü), createdAt | FK CASCADE; UNIQUE(sessionId,roundIndex) |
| `score_entries` | id, roundId, sessionPlayerId, points, breakdownJson="{}" (ölü), createdAt, updatedAt | FK CASCADE ×2; UNIQUE(roundId,sessionPlayerId) |
| `penalty_entries` | id, roundId, sessionPlayerId, typeKey, label, points, createdAt | FK CASCADE ×2; benzersizlik yok |
| `custom_series` | id, name, taskKeysJson (virgüllü Küt görev anahtarları), createdAt | |
| `custom_games` | id, name, configJson, createdAt | config içinde sanitize `name` anahtarı da var |
| `audit_logs` | id, sessionId, roundIndex, playerId (FK değil), field="score", oldPoints, newPoints, createdAt | FK session CASCADE |

Taşınmayacak: `saved_squads` tablosu (ölü). Ölü alanlar (`teamIndex`,
`note`, `breakdownJson`) şemada tutulabilir ya da atılabilir; atılırsa eski
yedek içe aktarımında yok sayılmaları gerekir (§3.4).
Oyun türleri: `KUT, KING, OKEY_101, OKEY_CLASSIC, BATAK, PISTI, TAVLA,
CUSTOM`. Bilinmeyen tür aktif özet listesinden sessizce düşer.
Takım koltuk paritesinden türetilir: `teamOf(i) = i % 2` (0+2=A, 1+3=B).

### 3.2 config/meta kodlaması (kritik)

Adı "Json" olsa da format JSON değildir; düz **key=value** listesidir:

```
encode: entries.join(";") { "$key=$value" }        # boş map → ""
decode: raw boş veya "{}" ise boş map
        ";" ile böl; ilk "=" ayraç; "=" yoksa/başta ise parça düşer
        değer "=" içerebilir; tekrarlı anahtarda son değer kazanır
```

Kaçış yoktur: değer `;` içeremez. Serbest metin yazan yerler sanitize eder
(`; = , |` → boşluk, trim): özel oyun adı, hızlı puan/ceza etiketleri,
Küt `customName` (yalnız `;` ve `=`). `"{}"` eski sentinel'dir, decode
ikisini de boş map sayar.
Alt formatlar: virgüllü liste (Küt `tasks`, `taskKeysJson`); `id:değer`
haritası virgülle (King `counts`, Batak `hands/contracts`, 101
`statuses/jokerCounts/remaining`); preset listesi `Etiket|puan,Etiket2|puan`
(son `|`'dan böl, puan ±1.000.000 clamp, bozuk parça düşer,
`typeKey=custom_preset`); Pişti `sides` tarafları `|` ile ayrılır
(`side0=pisti:valePisti:as:vale:sinek2:karo10:enÇokKart:cards:<sayı|null>`).
Boolean'lar karışık: `"true"/"false"`, `"on"/"off"`, `"1"` — aynen korunur.
Sayısal okumalar savunmacı: bozuk değer crash değil varsayılan üretir.

### 3.3 Repository davranışları

- Oturum oluşturma: oturum + session_players tek transaction; seatOrder =
  liste indeksi.
- Snapshot: koltuk sırasında oyuncular (**arşivliler dahil**), turlar
  roundIndex sırasında, tur başına skorlar + cezalar.
- "Skor girilmiş tur" = en az bir skor kaydı olan tur. Ceza için açılmış
  skorsuz tur el sayılmaz; el kaydedilirken aynı tur yeniden kullanılır
  (meta güncellenir). İstisna: King "ignored" eli skorsuzdur,
  `meta.kingMade=1` ile tanınır ve geri alma hedefidir.
- Aktif özetler: son 10, `createdAt DESC`, roundCount = skorlu tur sayısı.
  Bitmişler: `finishedAt DESC`. Oyuncu listesi: arşivsiz, ad sıralı
  (Türkçe duyarsız karşılaştırma).
- **Toplam = ham toplam** (tüm skorlar + tüm cezalar, skorsuz turdaki ceza
  dahil). **Başlangıç ofseti DB'ye yazılmaz**: Özel'de `start`, Klasik
  yarışta `startPoints`; gösterim + bitiş kontrolü ofsetidir. Ofseti toplama
  gömmek eski yedek uyumunu bozar, yasaktır.
- Skor yazımı: transaction içinde oyuncu başına sil+ekle; map'te olmayan
  oyuncuya dokunulmaz. Küt'te eski `speaker_bonus` kalemi silinip yenisi
  yazılır (çift yazılmaz; bonus 0 ise kalem yok).
- **Geri alma (jenerik)**: son skorlu (veya kingMade) tur skorları+cezalarıyla
  tamamen silinir; form meta+skorlardan dolu geri gelir; oyun bitmişse
  yeniden açılır, `kingMadeWinnerId` temizlenir. Bayat snackbar koruması:
  beklenen sessionId/roundIndex eşleşmezse işlem yok.
- **Geri alma (Küt)**: yalnız az önce kaydedilen el; tur silinmez, skorlar +
  bonus silinir, **işler cezaları kalır**, aynı el yeniden girilir.
- Bitirme koşulsuz `FINISHED + finishedAt=now`; erken bitirme UI onayıyladır,
  kazanan o anki toplamlardan hesaplanır, özel işaret yazılmaz.
- **Rövanş (jenerik)**: aynı tür/oyuncular/sıra/config ile yeni oturum,
  `kingMadeWinnerId` çıkarılır, arşivli oyuncu da taşınır.
  **Rövanş (Küt)**: kurulum önceden dolar (seri/mod/ceza/bonus/koltuklar),
  ilk konuşan başa döner, arşivli oyuncu düşer.
- Oyuncu: arşivden çıkarma yok; aynı isimle yeni oyuncu eklenebilir;
  mükerrer kontrolü normalize tam ad (Türkçe küçük harf, boşluk tekilleştirme),
  arşivliler sayılmaz. Güncelleme yalnız ad/soyad.
- **Audit log tek yazma yolu**: geçmiş detayından el skoru düzenleme; yalnız
  puanı değişen oyuncuya kayıt (`field="score"`). El kaydı/ceza/undo/bitirme
  audit yazmaz.
- Özel seri/oyun: mükerrer kontrolü yok, güncelleme yok (sil+yeni), hard
  delete; tanım silinse de açılmış oturumlar etkilenmez (config kopyadır).

### 3.4 Yedek JSON (eski yedek açılabilmeli)

- Üst alanlar: `version: 1`, `app: "cetele"`, 9 dizi: `players, sessions,
  sessionPlayers, rounds, scores, penalties, customSeries, customGames,
  auditLogs`. Elemanlar entity alanlarının aynısı, id'ler korunur, null'lar
  açık yazılır. Dosya adı `cetele-yedek.json`, MIME `application/json`.
  **Ayarlar ve saved_squads yedeğe dahil değil.**
- İçe aktarma: **önce tam doğrula, sonra atomik tam değiştir** (merge yok).
  Önizleme (oyuncu/oyun/aktif oyun/el sayıları + üzerine yazma uyarısı) aynı
  doğrulamadan geçer; geçmezse diyalog açılmaz, mevcut veriye dokunulmaz.
  Sınırlar: dosya ≤10 MB, JSON derinliği ≤100. Kabul: `application/json`,
  `text/plain`.
- Doğrulama özeti: `app` tam `"cetele"`; `version` JSON tamsayısı ve 1;
  9 dizinin hepsi zorunlu; katı tipler (Double/`"1"` reddedilir); id'ler
  pozitif+benzersiz; FK bütünlüğü + skor/cezanın turuyla aynı oturumda
  olması; `(sessionId,playerId)`, `(sessionId,seatOrder)`,
  `(sessionId,roundIndex)`, `(roundId,sessionPlayerId)` benzersiz;
  `status ∈ {ACTIVE,FINISHED}`; zaman damgaları ≥0. Bilinmeyen ek alanlar
  yok sayılır. Kontrol edilmeyenler bilinçli boşluktur (puan büyüklüğü,
  bilinmeyen gameType, config içeriği, status/finishedAt tutarlılığı) —
  aynen korunur.
- Eski uyum: `archived`'sız yedek kabul (arşivsiz sayılır); opsiyonel alanlar
  eksik olabilir (varsayılanlar Kotlin `BackupManager.kt`'deki gibidir).
  Dizi eksikse (çok eski yedek) reddedilir; bu davranış korunur.
- Flutter sürümünün ürettiği yedek de aynı formatta olur (Android sürümüyle
  karşılıklı açılabilir).

### 3.5 Ayarlar

`shared_preferences`, anahtarlar ve varsayılanlar:

| Anahtar | Varsayılan | Değerler |
|---|---|---|
| `language` | `system` | system/tr/en (bilinmeyen → system) |
| `theme` | `dark` | system/light/dark (bilinmeyen → dark) |
| `sound` | true | |
| `vibration` | true | |
| `keep_screen_on` | false | |

Ayarlar yedeğe dahil değil; içe aktarma ayarları değiştirmez. Bozuk ayar
dosyası çökertmez, varsayılanlara düşülür.

---

## 4. Oyun motorları

Kaynaklar: `games/*`, `core/model/GameDefinitions.kt` (varsayılanlar,
kazanan, oyuncu sayıları), `ui/genericgame/GenericGameScreen.kt` (paneller),
`ui/kut/KutGameViewModel.kt`. "Yeni varsayılan" = `defaultsFor()` ile
config'e yazılan; "anahtar yoksa" = eski oturum/yedek davranışı. İkisi çoğu
oyunda farklıdır, aynen korunur; yeni oyunlar anahtarları açıkça yazar.

### 4.0 Ortak kurallar (Küt hariç)

- Koltuk sırası = seçim sırası; eşli takım = koltuk % 2.
- İki adımlı kurulum 1. adım geçerli sayıları: King 4, Batak 3/4, Pişti 2/4,
  Okeyler 2/3/4, Tavla 2, Özel aralık. 2. adıma geçişte mod sayıya uydurulur
  (Batak 3→gömmeli, 4+gömmeli→ihale; Pişti 4→teams, 2+teams→single;
  Okeyler 4 değil+teams→single); uyan seçim korunur. 2. adımda mod
  uyumsuz değiştirilirse Başlat kapanır + kırmızı hata.
- Kazanan yönü: yüksek = King, Batak, Pişti, Tavla, Klasik Okey; düşük =
  101; Özel config'e bağlı. Eşlide takım toplamı; eşit en iyi takımların
  hepsi kazanır. Sıralama bireysel toplamlara göre.
- Bitiş el kaydı sonrası: sabit el sayısı dolunca biter (beraberlikte ek el
  yok). Hedefli: yüksekte biri `>=hedef`, düşükte (Özel) biri `>hedef`
  olunca biter; **kazanan konumunda beraberlik varsa bir el daha**.
  ⚠️ Hedef tetiği bireysel toplamlara, beraberlik kontrolü eşlide takım
  toplamlarına bakar (Pişti/eşli Batak'ta takım toplamı bireyselin iki
  katıdır; aynen taşınır). expectedRounds 0..1000, hedef 0..1.000.000 clamp.
- Erken bitirme her oyunda onaylı; 0 elde bile kazanan ilan edilir.
- Geri alma yalnız son el (§3.3). Rövanş aynı config (§3.3).
- El skoru/ceza ±1.000.000 clamp. Ceza presetleri yalnız 101 ve Özel'de;
  ayrı kalem, tek tek silinebilir, el kaydedilmeden eklenebilir.

### 4.1 Küt / Amerikano

- Oyuncu ≥2, üst sınır yok; 3–5 dışı yalnız uyarı. Koltuk sırası düzenlenebilir.
- Config: `series=1`, `mode=SELECTABLE|SEQUENTIAL` (varsayılan SELECTABLE),
  `firstSpeaker` (oyuncu id), `tasks` (virgüllü görev anahtarları),
  `customSeries`, `customName`, `islerPenalty=25` (çipler 25/50/75 + stepper
  0..500), `speakerBonus=false`, `speakerBonusPoints=50` (stepper 0..500).
- 6 hazır seri (görevler + otomatik son el `final_round` "Elden Bitiş";
  toplam = görev+1): 1 Masa Standardı 12 el, 2 Hızlı 5 6 el, 3 Kahvehane 14,
  4 Üçlüler 9, 5 Gelişmiş 17, 6 Maraton 24. Görev anahtar listeleri
  `games/kut/KutSeries.kt`'den birebir alınır (49 görev + kombinasyonlar,
  `KutTasks.kt`). Özel seri: isim zorunlu, ≥1 görev, aynı görev iki kez
  seçilemez, havuz 51 görev; `arabitis` yalnız eski oturumda ad gösterir,
  yeni oyunda seçilemez.
- Konuşan her el döner: `seat[(firstSpeakerIndex + roundIndex - 1) % n]`.
  Seçmeli modda `final_round` tüm görevler bitmeden kilitli; sıralı modda
  sıra sabit, son el yine final.
- El girişi: her oyuncuya negatif olmayan sayı (yalnız rakam, ≤7 hane,
  0..1.000.000); boş geçersiz, Kaydet hata gösterir. "Bitirdi" çipi 0 yazar.
  Bitiren/toplam doğrulaması yok (çok 0 / hiç 0 serbest). Skor manueldir.
- İşler atma cezası: dokundukça `+islerPenalty` ayrı kalem
  (`typeKey=isler_atma`), tek tek silinebilir. Konuşan bonusu açıksa sonuç
  seçimi: bitirdi `−bonus` / açtı 0 / açamadı `+bonus`
  (`typeKey=speaker_bonus`, §3.3 çift yazma koruması).
- Kazanan: en düşük toplam; minimumu paylaşanlar ortak kazanan (>1 ise
  "Beraberlik"). Bitiş: son el sonrası sonuç ekranından "Oyunu bitir"
  (otomatik değil) veya erken bitirme.
- Eski uyum: `islerPenalty` yoksa **50** (negatif de 50, üst sınır 1000);
  bonus yoksa kapalı, puanı yoksa 50; `mode` bozuksa SELECTABLE; `series`
  bilinmiyorsa Seri 1 ama görevler `tasks`'tan; `firstSpeaker` yoksa ilk
  koltuk. Tur meta: `task, speaker, mode`.

### 4.2 King

- Tam 4 oyuncu, maç her zaman **20 el**.
- Config (yeni varsayılan): `kingMode=choice|fixed`, `kingFirstFourPenalty=on`
  (yalnız seçimlide gösterilir), `kingBatanRule=minus10|belowZero`,
  `threshold=10` (10/11/12/13), `kingMadeRule=ignored|counted|celebrate`,
  puanlar `kingElPoints=-50, kingKupaPoints=-30, kingErkekPoints=-60,
  kingKizPoints=-100, kingRifkiPoints=-320, kingSonIkiPoints=-180,
  kingKozPoints=50` (aralıklar: el/kupa/erkek −500..0, kız/son iki −1000..0,
  rıfkı −2000..0, koz 0..500).
- Bölümler: El (13, −50/el), Kupa (13, −30), Erkek (8, −60), Kız (4, −100),
  Rıfkı (tek seçim, −320), Son İki (12.+13. sahipleri, kişi başı −180; aynı
  kişi ikisini de alabilir −360), Koz (13, +50/el). Varsayılan el toplamları
  −650/−390/−480/−400/−320/−360/+650; maç toplamı 0. Sonuçta beklenen toplam
  `2×Σceza + 8×koz` denetlenir (yalnız uyarı; erken bitişte uyarı yerine
  bilgi notu).
- Sabit sıra: 2 tur × [El, Kupa, Erkek, Kız, Koz, Rıfkı, Son İki, Koz, Koz,
  Koz]. "Alan" koltuğu bilgi amaçlı döner.
- Seçimli: seçen = `elIndex % 4`; hak 3 ceza + 2 koz/oyuncu; aynı oyuncu
  aynı cezayı iki kez seçemez; her ceza oyunda toplam en çok 2 kez;
  ilk-4 kuralı açıkken ilk 4 elde koz yok. Kilitlenme koruması: seçilebilir
  bölüm kalmazsa koz → seçenin seçmediği en az oynanmış cezalar → tüm
  cezalar. Haklar skorlu el meta'larından türetilir; undo hakları geri getirir.
- Giriş: sayı bölümlerinde stepper 0..13; toplam uyuşmazsa uyarı + onay
  diyaloğu, **"yine de kaydet" mümkün**. Rıfkı 1, Son İki 2 seçim zorunlu.
  Koz rengi (`trump`, varsayılan spades) yalnız meta.
- **King Tek Başına**: koz elinde el sayısı `>=threshold` olan King yapar.
  `celebrate`: el yazılır, oyun devam. `counted`: el yazılır, oyun biter,
  kazanan King yapan. `ignored` (yeni varsayılan): **elin skorları yazılmaz**
  (tur `kingMade=1` meta'sıyla durur; önceden eklenmiş ceza toplamda kalır),
  oyun biter, kazanan King yapan. Kazanan `kingMadeWinnerId` config'ine
  yazılır; rövanşta taşınmaz, undo'da silinir.
- Kazanan en yüksek; eşitlik ortak. Durum etiketi gösterimlik: ≥0 "çıktı",
  minus10'da −9..−1 arası, ≤−10 "batan"; belowZero'da <0 "batan".
- Eski uyum: `kingMode` yoksa **fixed**; `kingMadeRule` yoksa **celebrate**;
  `kingBatanRule` yoksa belowZero; ilk-4 yoksa açık; threshold yoksa 10.
- Meta: `section, takerSeat, counts=id:sayı,...` veya `rifki=id` /
  `twelfth=id,thirteenth=id`; seçimlide `selector`, kozda `trump`,
  King'de `kingMade=1`. Ceza preseti yok.

### 4.3 Okey 101

- Tekli 2–4, eşli (`mode=teams`) tam 4.
- Config: `mode=single`, `hands=5` (3/5/7/9/11), `lossRule=last1|last2`
  (yalnız tekli), `penaltyPoints=101` (50/101/202), `kafa=off` (eşli),
  `eldenPartner=penalty|zero` (eşli), `pairsNotOpenRule=flat|multiplied`,
  `deckOutRule=full|half|cancel`, `finisherPoints=101` (1..500),
  `notOpenPoints=202` (1..1000), `jokerLeftPoints=101` (0..500).
- Giriş: bitiren veya "bitiren yok" (deste bitti). Bitiş tipi çarpanı:
  normal ×1; okey/pairs/elden ×2; pairs_okey/elden_okey ×4. Diğerlerine
  durum: open/pairs/notopen (varsayılan)/pairsnotopen; open/pairs ise kalan
  taş (0..1000) + elde kalan okey stepper 0..2. **Kaydı engelleyen
  doğrulama yok.**
- Formüller (F=finisherPoints, N=notOpenPoints, J=jokerLeftPoints, R=kalan,
  m=çarpan): bitiren `−F×m`; açan `R×m`; çift açan `2R×m`; açamayan `N×m`;
  çift açamayan flat ise düz `N`, multiplied ise `2N×m`. Elde kalan okey
  yalnız open/pairs'te, okey başına `+J`, çarpansız.
- Eşli: bitirenin eşi 0; elden bitişte eş de ceza yazar (`eldenPartner=zero`
  ise 0). Elden (kafa yok): bitiren hariç herkes `N×m` + okey cezası.
  Kafa (`kafa=on`, eşli, elden ve eş açmışsa): açan `R`, çift `2R`,
  açamayan/çift açamayan `2N` (+okey); ×4 bitişte bile `2N`'de kalır.
  Eş açmamışsa kafa uygulanmaz.
- Deste biterse: çarpan ×1; açan `R`, çift `2R`, çift açamayan flat `N`/
  multiplied `2N`; açamayan full `N`, half `N/2` (tam sayı bölmesi),
  cancel **herkes 0** (el yine skorlu sayılır).
- Kazanan (tekli): kaybedenler en yüksek last1=1/last2=2 oyuncu; sınırda
  eşitlerin hepsi kaybeden tarafında, kazananlar sınırın strict altında.
  ⚠️ Herkes eşitse kazanan yok (beraberlik); 2 kişide last2 her zaman
  kazanansız. Eşlide düşük takım toplamı, eşitlikte iki takım da kazanır.
- Bitiş: `hands` el (ek el yok) veya erken. Ceza presetleri:
  `islek_tas, okey_atma, geri_toplama, okey_alinmasi` = penaltyPoints.
- Eski uyum: `pairsNotOpenRule` yoksa **multiplied**; `eldenPartner` yoksa
  ceza; `deckOutRule` yoksa full; kafa yoksa kapalı; lossRule yoksa last1.
- Meta: `finisher?, finishType, statuses, jokerCounts, remaining` (id:değer).

### 4.4 Klasik Okey

- Tekli 2–4, eşli tam 4.
- Config: `mode=single`, `endMode=race|fixed`, `endValue=20`,
  `startPoints=20`, `dropProfile=2/4` (1/2, 2/4, custom), `dropBase=2`,
  `indicator=on`, `teamScoring=team`, `indicatorPoints=1` (0..20).
  Sabit el 7/9/11/13/15/17/19/21; yarış başlangıcı 12/20/30 + stepper
  1..200; düşme bazı 1..5 (seçilirse profile=custom).
- Giriş: bitiren/yok; tip normal ×1, okey/pairs ×2, pairs_okey ×4; gösterge
  açıksa gösteren/yok (her el elle, ön seçim yok). Doğrulama yok; ikisi de
  yoksa herkes 0, el sayılır.
- Formül: baz profil `1…`→1, `2…`→2, `custom:n`→n (1..20), bilinmeyen→2;
  düşme = baz×çarpan. Tekli: bitiren 0 diğerleri `−düşme`; gösteren 0
  diğerleri `−indicatorPoints`; üst üste biner.
- Eşli yeni hesap (`teamScoring=team`): kayıp takım başına bir kez; eş
  düşmez, rakip takım toplamda düşer, tutar iki eş arasında bölüşülür (tek
  sayıda ilk koltuk 1 fazla). Farklı takımlardaysa iki takım da düşer.
  ⚠️ Eski hesap (anahtar yok): eş de tam düşer; göstergede rakip iki oyuncu
  da tam düşer (takım −2×gösterge).
- Gösterim: yarışta `startPoints + ham toplam` (eşli yeni hesapta takım da
  böyle); sabit elde ofset 0. Kazanan en yüksek ham toplam.
- Bitiş: fixed el sayısı; race biri `<=0` (yeni eşlide takım toplamı).
  ⚠️ Yarış `startPoints`'e bakar, `endValue`'ya değil. Ceza preseti yok.
- Eski uyum: `teamScoring` yoksa eski hesap; indicator yoksa açık;
  dropProfile yoksa 2/4. ⚠️ `endMode` yoksa otomatik bitiş hiç çalışmaz;
  yarışta `startPoints` yoksa ofset 0.
- Meta: `finisher, finishType, indicator?, dropProfile` (custom çözülmüş).

### 4.5 Batak

- Modlar: `ihale` (4), `esli` (4), `koz_maca` (4), `gommeli` (3).
- Config: `mode=ihale`, `profile=el_kadar|x10` (koz maçada yok),
  `zeroPenalty=on`, `zeroMode=bid|fixed|off`, `kozSoz=on`, `kozOver=on`,
  `endMode=hands`, `endValue=11`, `teamDefenderScoring=team`;
  `othersPerTrick`/`zeroFixedPoints` ayarlanınca yazılır (stepper 0..50 /
  0..500). Bitiş el 5/7/10/11/15/20 veya hedef (koz maça 201, x10 501,
  el kadar 51 varsayılanları; geçersiz hedef mod değişince varsayılana çekilir).
- Giriş: koz maça hariç ihaleci zorunlu; ihale çipleri ihale 40–130, eşli
  70–130, gömmeli 50–160 (ön seçim eşli 90, diğer 70); koz rengi (koz
  maçada yok, meta'ya spades); el stepper 0..13 (gömmeli 0..16);
  **toplam tam 13 (gömmeli 16) değilse Kaydet kapalı**. Sözlü kozda söz
  stepper 1..13 (varsayılan 3). Canlı önizleme: ihaleci yokken ham el sayısı
  (ölçekli değil), varken yaptı/yapamadı.
- Formüller (ölçek s: el kadar 1, x10 10; bidEl=ihale/10):
  - Tekli/gömmeli: ihaleci el>=bidEl ise el kadar `+el`, x10
    `+10×bidEl+(el−bidEl)`; değilse `−bidEl×s`. Diğerleri
    `el×othersPerTrick` (anahtar yoksa s).
  - Yandan batma (ihaleci hariç, puana eklenir): el<1 (gömmeli el<2) ise
    bid `−bidEl×s`, fixed `−zeroFixedPoints` (yoksa `10×s`), off 0.
    Gömmeli'de 1 el alan hem puan alır hem ceza yer. İhaleci 0 el alsa da
    yandan batma almaz.
  - Eşli: takım eli iki eş toplamı; iki eş de aynı takım skorunu yazar.
    Savunanlar yeni hesapta **takım toplamı×othersPerTrick iki eşe de**
    (çift sayım ⚠️), eski hesapta kendi eli kadar. Yandan batma takım bazlı:
    rakip takım toplamı 0 ise iki savunana da ceza.
  - Koz maça sözlü (söz c, el e): e>=c → `10c+(e−c)`; e<c → `−10c`;
    kozOver açık ve e>=c+3 → yine `−10c` (önce kontrol). Sözsüz: `el×10`.
- Kazanan en yüksek; eşlide takım toplamı. Ceza preseti yok.
- Eski uyum: mode yoksa ihale; profile yoksa el_kadar; ⚠️ `zeroMode` yoksa
  **fixed**; `kozOver` yoksa **kapalı**; `teamDefenderScoring` yoksa bireysel.
  ⚠️ `endMode` yoksa otomatik bitiş yok; hands ama endValue yoksa **15** el.
- Meta: `mode, trump, teams=1?, bidder, bid, hands=id:el`, sözlüde
  `contracts=id:söz, kozSoz=1, kozOver=1?`.

### 4.6 Pişti

- Tekli tam 2; eşli tam 4, giriş taraf başınadır, **iki eş de taraf skorunun
  tamamını yazar** (takım toplamı çift sayılır ⚠️).
- Config: `mode=single`, `endMode=target`, `endValue=101` (51/101/151; el
  seçeneği yalnız tek el=1), puanlar `pistiPoints=10, pistiValePoints=20,
  pistiAcePoints=1, pistiJackPoints=1, pistiSinek2Points=2,
  pistiKaro10Points=3, pistiMostCardsPoints=3` (aralıklar kurulumda).
- Giriş (taraf başına): pişti 0..26, vale piştisi 0..2, as 0..4, vale 0..4,
  sinek2/karo10/en çok kart onay kutuları, isteğe bağlı kart sayısı.
  İki tarafın kartı da girilirse en çok kart otomatik (eşitlikte kimseye
  yok), kutu gizlenir.
- **Doğrulama hata varken Kaydet kapalı**: fiziksel sınırlar; kart toplamı
  ya ikisi boş ya 52; as/vale toplamları ≤4; sinek2 ve karo10 tam bir
  tarafta; en çok kart iki tarafta olamaz; vale piştisi yapanın vale sayısı
  `>=2×vale piştisi`; kart sayısı değerli karttan ve `2×pişti toplamı`ndan
  az olamaz; piştiler hariç puan toplamı tam
  `4×as+4×vale+sinek2+karo10+enÇokKart` (varsayılan 16; kartlar eşitse 13).
  Kart girilmezse eşitlik sayılmaz; varsayılan puanlarla en çok kartın tam
  bir tarafta işaretlenmesi fiilen zorunludur.
- Formül (taraf): `pişti×10 + valePişti×20 + as + vale + (sinek2?2:0) +
  (karo10?3:0) + (enÇokKart?3:0)` (puanlar config'den).
- Kazanan en yüksek; hedefte beraberlikte ek el; tek elde ortak kazanan.
  Ceza preseti yok.
- Eski uyum: puanlar yoksa yaygın değerler; ⚠️ `endMode` yoksa otomatik
  bitiş yok; target ama endValue yoksa hedef 0; hands ama endValue yoksa 1.
- Meta: `sides=side0=...|side1=...` (ayraç `|` zorunlu).

### 4.7 Tavla

- Tam 2 oyuncu.
- Config: `endMode=target`, `endValue=5` (1/3/5/7/9/11/13/15/21/25; el
  5/10/15/20; `free` hedefsiz), `tavlaPreset=traditional|modern|custom`,
  `cube=off, katmerli=off, crawford=off` (geleneksel üçü kapalı, modern üçü
  açık; karışım custom), puanlar normal 1/mars 2/katmerli 3 (0..20).
- Giriş: kazanan zorunlu (ön seçim yok), tip normal/mars (+katmerli açıksa
  katmerli, +küp açık ve kilitli değilse drop=pas), küp 1/2/4/8/16/32/64.
  Kaybeden 0; kazanan `baz×küp` (pas = normal baz, küp teklif öncesi değer).
- Crawford/ölü küp (crawford+cube açık, hedef>1): biri tam `hedef−1`'de ve
  Crawford eli oynanmamışsa küp 1'e kilitli, pas yok, meta `crawford=1`;
  ikisi de hedef−1 ise ölü küp, meta `deadCube=1`. Karşılaştırma tam eşitlik.
- Kazanan en yüksek. Ceza preseti yok.
- Eski uyum: ⚠️ cube/katmerli/crawford anahtarları yoksa **üçü de açık**;
  preset yoksa üçlüden türetilir; `endMode` yoksa otomatik bitiş yok;
  hands ama endValue yoksa 10 el.
- Meta: `winner, type, cube, crawford=1?, deadCube=1?`.

### 4.8 Özel Oyun

- Tanım: isim zorunlu; `minP=2` (2..8), `maxP=4` (minP..8),
  `winnerHigh=true`, `endMode=target|hands|free`, `endValue=101`
  (0 hedef = otomatik bitiş yok), `start=0` (±1.000.000), `quick` hızlı
  tuşlar + `penalties` presetleri (boş etiket/geçersiz satır atılır).
- Preset kodlaması `Etiket|puan,...`; etiket sanitize; typeKey custom_preset.
- Oturum config'i tanım kopyası + `name` (+varsa `customGameId`); kurulumda
  seçenek değişmez. Oyuncu sayısı minP..maxP (motor clamp 1..20).
- Giriş: oyuncu başına manuel skor (boş=0); hızlı tuşlar değere **eklenir**;
  ceza presetleri ayrı kalem.
- Gösterilen toplam = ham + start. Bitiş: target+yüksek `>=hedef`;
  ⚠️ target+düşük biri hedefi **aşınca** (`>`) biter, en düşük kazanır;
  tepede/dipte beraberlikte ek el; hands el sayısı; free yalnız erken.
- Eski uyum: winnerHigh yoksa yüksek; minP/maxP yoksa 2/8; start yoksa 0;
  ⚠️ endMode yoksa otomatik bitiş yok. Meta boş.

### 4.9 Kritik tuzaklar (özet)

1. Anahtar yoksa ≠ yeni varsayılan (King fixed/celebrate/belowZero; 101
   multiplied; Klasik eski eşli; Batak fixed/kozOver kapalı/bireysel;
   Tavla üçlü açık; Küt işler 50).
2. Tam beraberlikte kazanan yok (101 herkes eşit; 2 kişide last2).
3. King Tek Başına toplamı ezer; ignored'da skor yazılmaz.
4. Eşli takım toplamı oyuna göre değişir (101 gerçek toplam; Klasik bir kez
   bölüşülür/eski iki kat; Batak savunma + Pişti çift sayım; hedef tetiği
   bireysel, beraberlik takım).
5. Doğrulama sertliği oyuna göre: Batak/Pişti engeller; King onay ile aşılır;
   101/Klasik/Tavla/Özel'de neredeyse engel yok; Küt'te boş/negatif engel.
6. Undo yalnız son el, formu doldurur; Küt'te işler kalır, jenerikte elin
   cezaları da silinir. Skorsuz ceza turu el sayılmaz ama toplamdadır.
7. `endMode` yoksa otomatik bitiş yok; endValue yoksa varsayılanlar kurulum
   varsayılanlarından farklı olabilir (Batak 15, Tavla/Özel 10, Pişti 1).

---

## 5. Ekranlar

Navigasyon: tek back stack; aynı ekran üst üste eklenmez; kök pop edilmez;
oyun başlayınca stack köke temizlenir (geri tuşu kuruluma dönmez); Küt
bitişinde geri tuşu ana sayfaya gider; Küt tur sonucu → "sonraki tur" oyun
ekranına kadar pop eder.

| Ekran | Davranış / doğrulama |
|---|---|
| Açılış (splash) | Soğuk açılışta bir kez; GIF tam ekran, zemin `#096526`, 3000 ms, dokunma atlar; rotasyonda tekrar oynamaz. EN'de de aynı GIF (metin Türkçe gömülü; bilinen sınırlama) |
| Ana sayfa | "Yeni oyun" hero; Devam et: son 10 aktif oyun, en yenisi açık kart (ad, oyuncular koltuk sırasında, tarih + el sayısı), diğerleri "Diğer aktif oyunlar (n)" katlı (durum kalıcı); karta dokunma kaldığı yerden açar, çöp onaylı siler. Kartlar: Oyuncular (sayaç alt yazı), Geçmiş, İstatistik, Araçlar; ayarlar; dinamik sürüm |
| Oyun seçimi | Rehber kartı + 8 oyun kartı; Küt→oyuncu seçimi, Özel→özel oyunlar, diğerleri→iki adımlı kurulum |
| Oyuncular | Türkçe duyarsız arama; ekle/düzenle diyalogları (ad zorunlu, mükerrer reddi, gönderimde kilit); kaldırma = arşivleme (onaylı); karta dokunma → profil |
| Oyuncu profili | Toplam bitmiş oyun, galibiyet; kafa kafaya (benim–rakibin galibiyeti, karşılaşmaya göre sıralı); yalnız bitmiş oyunlar; beraberlikte iki taraf da galibiyet alır |
| Araçlar | Zar 1–6 (varsayılan 2, taşmadan sarar, a11y açıklaması değer içerir); yazı-tura (₺ altın para); sayaç 1/5/10/15/30 dk (varsayılan 5, başlat/duraklat/sıfırla, bitiş damgasıyla çalışır, rotasyonda sıfırlanmaz); isim seçici (boşsa hata) |
| Rehber | 7 oyun akordeon (tek kart açık); `:` ile biten kısa satırlar altın bölüm başlığı; metinler TR/EN string'lerde |
| Geçmiş | Yalnız bitmiş; tür filtresi (mevcut türler + Tümü); kartta tarih (uygulama dili), oyuncular, kupa ile kazanan(lar) (boş kümede satır yok) |
| Geçmiş detayı | Toplamlar (ofset dahil), King sıfır dengesi göstergesi, ≥2 elde kümülatif grafik (cezalar dahil, renk+lejant), el el skorlar (`skor (+ceza) = toplam`), el düzenleme diyaloğu (geçersizse Kaydet kapalı; audit log + "düzenleme geçmişi" listesi) |
| İstatistik | Toplam oyun/el/benzersiz oyuncu/en çok oynanan; oyuncu kartları (galibiyet, sonra oynanan); tür bazlı satırlar (ortalama 1 ondalık, en iyi, en kötü, sayı). **En iyi/en kötü yönü kazanan yönüne göre** (yüksekte en iyi=max, düşükte en iyi=min; yön config'den, aynı türde değişmişse en son oyunun yönü; ofset eklenir) |
| Ayarlar | Dil Sistem/TR/EN; tema Sistem/Açık/Koyu (varsayılan Koyu); ses/titreşim/ekranı açık tut toggle'ları; yedek dışa (`cetele-yedek.json`) / içe (önizleme diyaloğu, 10 MB, bozukta hata + veri korunur); geri bildirim kartı; gizlilik politikası bağlantısı; hakkında + dinamik sürüm |
| Geri bildirim | Kategori çipleri (Öneri/Şikayet/Diğer, varsayılan Öneri), isteğe bağlı isim, zorunlu mesaj. Formspree `POST https://formspree.io/f/mljnblzk`, form-urlencoded, alanlar `category/name/message/device/_subject`; device = uygulama+sürüm, platform sürümü, model, dil; timeout 10 sn; başarı ekranı; hata → Tekrar dene / E-postayla gönder (mailto yedeği, adres UI'da gösterilmez) |
| Küt oyuncu seçimi | Checkbox + satıra dokunma; ≥2 olmadan Devam kapalı; 3–5 dışı uyarı (engel değil); yerinde ekleme (mükerrer reddi, eklenince seçili) |
| Küt seçenekler | Hazır seriler radyo + detay diyaloğu; özel seriler (seç/detay/onaylı sil); oluşturma girişi; mod seçilebilir/sıralı; işler cezası çipler+stepper; bonus toggle (kapalı) + puan stepper |
| Küt özel seri oluştur | İsim + sıralı görev seçimi (tekrar eklenemez, tek tek çıkarılır); Kaydet isim + ≥1 görevde açık |
| Küt koltuk sırası / ilk konuşan / hazır | Oklarla sıralama + Karıştır; ilk konuşan seçilmeden Devam kapalı; özet (seri, mod, ceza, bonus, ilk konuşan işaretli oyuncu listesi); Başlat çift dokunma korumalı |
| Küt oyun | Tur göstergesi, görev kartı (seçilmediyse ipucu), konuşan, toplamlar + lider yıldızı (hepsi 0 ise lider yok), ceza çipleri (onaylı silme). Aksiyonlar: Görev seç / Skor gir + Ceza ekle / Şimdi bitir (onaylı). Geri → çıkış onayı. sessionId veya son aktif oyun geri yüklenir |
| Küt görev seçimi | Kullanılabilir görevler; final kilitli (metin gösterilir) |
| Küt skor girişi | Yalnız rakam alanları, "bitirdi" çipi 0, tur cezası çipi, toplam; bonus açıksa üçlü sonuç seçimi; tüm alanlar geçerli değilse hata, kayıt yok |
| Küt tur sonucu | Tur/toplam tablosu (kalan + ceza ± bonus); snackbar "El kaydedildi" + Geri al (bir kez tüketilir, dönüşte tekrar çıkmaz); Sonraki tur / Oyunu bitir / Şimdi bitir / Skorları düzenle / Paylaş |
| Küt bitiş | Kazanan veya Beraberlik; final sıralaması; Paylaş, Rövanş (kuruluma gider), Ana sayfa |
| Jenerik kurulum | İki adım (§4.0); adım 1 seçim sırası rozeti, yerinde ekleme; adım 2 oyuna özel çipler + katlanabilir "Puan ayarları" stepper'ları; uzun etiketler sarar, kırpılmaz; geri adım 1'e döner, seçimler korunur |
| Özel oyunlar / oluştur | Liste (isim, aralık, yön), onaylı silme, dokunma → kurulum. Oluştur: isim zorunlu; min 2–8, max min–8; yön; bitiş + değer; başlangıç; hızlı/ceza preset satırları (boş/geçersiz atılır) |
| Jenerik oyun | Başlık (özelde config adı), el göstergesi, oyuna özel başlık bilgisi (King seçen+haklar/bölüm; Klasik yarışta kalan puan), lider farkı (beraberlikte yok; eşlide takım), toplamlar (eşlide takım+bireysel), giriş paneli, ceza bölümü, Geri al (onaylı; skorlu el yoksa kapalı) / Paylaş / Şimdi bitir. El kaydı snackbar'ı + Geri al; oyun bitince snackbar kapanır. Skorsuz ceza turu el sayısını artırmaz, formu sıfırlamaz |
| Giriş panelleri | King: bölüm seçimi (hak dolmuş/seçenin cezası pasif; koz rengi kayıttan önce), sayaç uyumsuzluğunda "yine de kaydet" onayı, Rıfkı/Son İki zorunlu seçim. Batak: ihaleci+ihale (eşlide eş ipucu; koz maçada söz, koz seçici yok), koz, eller; önizleme; imkânsız toplam kaydedilemez. Pişti: taraf sayaçları, kart girilirse en çok kart otomatik/salt-okunur, hata varken Kaydet kapalı + uyarı listesi. 101: bitiren (yok dahil), tip, durumlar, kalan, joker sayacı. Klasik: bitiren, tip, gösterge (ön seçim yok). Tavla: kazanan (ön seçim yok), tip, küp; Crawford/ölü küpte küp gizlenir + not; pas yalnız küp varken kilitsizken. Özel: manuel skor, hızlı tuşlar ekler. Cezalar: preset çipleri oyuncu başına, tek tek onaylı silme |
| Jenerik sonuç | Kazanan/Beraberlik (boş küme veya eşlide iki takım → beraberlik); eşlide önce takım kartları sonra bireysel sıralama; King Made banner'ı; erken bitişte bilgi notu, normalde denge; ofset notu. Paylaş / Ana sayfa / Rövanş / Geri al (oyunu aktifleştirir) |
| Paylaşım kartı | 1080px PNG: zemin `#06130B`, altın şerit/vurgu `#F2C14E`, krem metin, serif başlık, 🏆 kazanan satırı (boş kümede beraberlik), tarih-saat uygulama diliyle, sıralı satırlar (kazanan altın+kalın+🏆). Arka planda çizilir; başarısızsa metin paylaşımına düşer. Çift dokunmada ikinci paylaşım açılmaz |

String envanteri: TR ve EN 584'er string (`values/strings.xml`,
`values-en/strings.xml`) ARB'ye birebir taşınır; rehber metinleri dahil.
Küt ifade (+/−) anlatımı string'lerde yoktur, geri getirilmez.

---

## 6. Altın testler

İlke: **önce test, sonra kod**. Her motor paketi, Kotlin testlerinin Dart
karşılığını yazıp yeşile çevirmeden tamamlanmış sayılmaz. Test sayısı
azalmaz; senaryo silmek/değiştirmek denetimde reddedilir (§8). Kotlin
testlerindeki girdi/beklenen değerler aynen taşınır; test adı İngilizce
`given_when_then` veya Kotlin adının çevirisi olabilir ama senaryo birebir.

### 6.1 Birim test envanteri (167 → Dart `test/`)

| Kotlin dosyası | Test | Dart karşılığı / kilit |
|---|---|---|
| GameDefinitionsTest | 33 | oyuncu sayıları, adım-1 sayıları + mod uyumlama; kazananlar (101 last1/last2, sınır beraberliği genişler, **herkes eşit → kazanan yok**, eşli parite + beraberlik iki yön, King Made ignored/counted/celebrate); preset encode/decode; varsayılan config'ler; King seçim hakları; hedef/beraberlik (yüksek/düşük/eşli) |
| TileOkeyScoringTest | 19 | 101 tüm bitiş tipleri/çarpanlar, eş 0, çift joker, çift açamama flat/multiplied, deste bitimi; Klasik gösterge, eşli yeni/eski hesap, profil fallback |
| BatakEngineTest | 17 | profiller, yandan batma (gömmeli 2 el şartı), koz maça sözlü/sözsüz + kozOver, eşli takım yargısı + savunan toplamı, 70 zorunluluğu, gömmeli 16 |
| KutEngineTest | 14 | seri tur sayıları, görev anahtarları, konuşan dönüşü, işler 25/eski fallback, bonus işaretleri, özel seri round-trip |
| EngineBoundsTest | 14 | clamp/sınır kilitleri, yanlış oyuncu sayısında crash yok, bilinmeyen bitiren/gösterge |
| PistiEngineTest | 14 | skor bileşenleri, en çok kart otomatik/beraberlik, doğrulama kurallarının tamamı (toplam puan kontrolü pişti varken de) |
| KingEngineTest | 11 | 20 tur sekansı, ilk 4 ceza, bölüm toplamları sıfır dengesi, seçimli haklar (global 2), batan eşikleri + eski fallback, King Made eşik |
| BackupParseTest | 12 | eski biçim kabul; bozuk JSON/yanlış app/eksik version/dizi/tip katılığı/bozuk FK reddi; derin JSON crash'siz red |
| BackupValidationTest | 10 | tutarlı+boş kabul; mükerrer id/koltuk/tur, bilinmeyen FK, başka oturum skoru, kötü status, boş isim reddi |
| TavlaEngineTest | 7 | puanlar, küp, pas, bilinmeyen tip/küp reddi, presetler, eski varsayılanlar |
| PlayerTest | 5 | isim birleştirme, baş harfler, normalizasyon, mükerrer anahtarı |
| DoubleTapGuardTest | 4 | ikinci acquire reddi; manuel skor sınırları (ifade reddi); sanitize; **Küt sayı girişi** (boş/negatif/ifade/>1M null, `50+35→5035`) |
| StatsBestWorstTest | 4 | en iyi/en kötü yönü yüksek/düşük/boş |
| AuditMediumFixesTest | 3 | Küt rövanş korunumu; paylaşım beraberlik satırı; avatar kontrastı (AA) |

### 6.2 UI/widget test envanteri (39 → Dart `test/` widget + gerekirse integration)

Bellek içi Drift DB ile gerçek ekran+state koşulur, cihaz verisine
dokunulmaz.

| Kotlin dosyası | Test | Kilit |
|---|---|---|
| GenericFlowUiTest | 10 | her oyunda kurulum→seç→başlat→el kaydet→bitir→sonuç; **iki adımlı kurulum**; **yükleme hatası ekranı**; **snackbar geri alma** (tur 1→0) |
| AuditMediumUiTest | 6 | süreç ölümü: Küt alt ekranları geri yüklenir; Küt sayı girişi; **final öncesi erken bitirme**; Küt snackbar undo; 6 zar taşmaz |
| BackupMigrationTest | 5 | **yedek round-trip birebir**; bozuk dosya reddi + veri bozulmaz; önizleme sayıları; archived'sız eski yedek; **migration** (eski şema → yeni, veri korunur) |
| ResultContentUiTest | 5 | **tam beraberlik** (genel/101/eşli Batak) başlığı; eşli takım kartları; King erken bitiş notu+banner |
| ScreensFlowUiTest | 6 | oyuncu ekle/arşivle (DB'de arşivli kalır); araçlar; ayar tema/dil kalıcılığı; rehber; geçmiş/istatistik/profil; özel oyun oluşturma |
| PanelsUiTest | 3 | Batak önizleme ham el; **Pişti undo formu doldurur**; Batak paneli restore dayanıklılığı |
| ActiveGameSummaryTest | 1 | aktif özet koltuk sırası + akış tazelenir |
| HomeActiveGamesUiTest | 1 | devam et: en yeni açık, diğerleri katlı |
| KingSetupUiTest | 1 | King Made üç seçenek görünür (kırpılma regresyonu) |
| StatisticsUiTest | 1 | istatistik yönü UI'da (Batak en iyi 120, 101 en iyi 300) |

### 6.3 Kritik senaryolar (her pakette ilgili olanı yeşil olmalı)

1. Tam beraberlik her yüzeyde "Beraberlik" (sonuç, paylaşım, geçmiş).
2. Erken bitirme her oyunda; King Made'de denge uyarısı yerine bilgi notu.
3. Snackbar undo + form restorasyonu; bitmiş oyundan undo aktifleştirir.
4. Yedek round-trip + bozuk dosya + önizleme + 10 MB + eski biçim.
5. Migration: eski şema verisi korunur, yazma çalışır.
6. Rotasyon/süreç ölümü form koruma; dar↔geniş geçişte form korunur.
7. Çift dokunma: yazma yollarının tamamında ikinci çağrı yok sayılır.

---

## 7. Görev paketleri

Kullanım: her paketin prompt'u olduğu gibi modele verilir. Prompt'taki
"şartname" bu dosyadır; modele dosyanın tamamı değil, ilgili bölümler +
paket prompt'u verilir (bağlam sınırı). Her paket ayrı branch:
`flutter/paket-<no>-<kısa-ad>`. Paket bitince model şunları raporlar:
değişen dosyalar, koşulan testler + sayıları, `dart analyze` sonucu,
şartnameden sapmalar (varsa gerekçesiyle).

### Paket 0 — İskelet

```
Çetele uygulamasını Flutter'a taşıyoruz. Şartname bölümleri: §1, §2.
Görev: yeni Flutter projesi iskeleti kur.
- Paket adı com.nagerlabs.cetele, uygulama adı "Çetele - Tally Night".
- Klasör yapısı şartname §2.2'deki gibi; boş feature klasörleri README ile.
- Riverpod, Drift, shared_preferences, flutter_localizations (ARB, tr+en),
  flutter_lints. Firebase YOK (hosting son pakette).
- Tema: §2.3 renkleriyle koyu (varsayılan) + açık ColorScheme, serif başlık
  tipografisi, marka arka planı bileşeni, kart/şekil değerleri.
- Ana sayfa yer tutucu ekranı (başlık + "Yeni oyun" kartı) marka arka
  planıyla; dil/tema ayarları shared_preferences'tan okunur (§3.5),
  varsayılan koyu tema.
- İkon ve açılış GIF'i assets'e kopyalanır (sana verilen dosyalar), splash
  3 sn + dokunmayla atlama.
Yapma: oyun motoru, DB tablosu, ekran akışı yazma. Bağımlılık uydurma;
sürüm çakışırsa raporla.
Kabul: flutter analyze temiz; uygulama Android ve web'de açılır; koyu tema
varsayılan; bir widget testi (ana sayfa başlığı) yeşil.
```

### Paket 1 — Veri katmanı + meta codec + yedek

```
Şartname §3 (tamamı) ve §6.1'deki BackupParse/BackupValidation/Player
testleri. Görev: Drift şeması (§3.1 tabloları, FK/UNIQUE/index birebir),
meta codec (§3.2), repository'ler (§3.3 davranışları), yedek dışa/içe +
doğrulama + önizleme (§3.4), ayarlar deposu (§3.5).
Önce altın testleri Dart'a çevir (yedek parse 12 + validation 10 + player 5
+ codec testleri), sonra kodu yaz. Eski yedek örneği (sana verilen
cetele-yedek.json) içe aktarılabilmeli; round-trip birebir olmalı.
Yapma: UI ekranı yazma (önizleme diyaloğu hariç, o ayarlar paketinde);
şemaya alan ekleme/çıkarma (ölü alan kararı şartnamedeki gibi); doğrulama
kuralı gevşetme.
Kabul: ilgili testlerin tamamı yeşil; bozuk yedek mevcut veriyi bozmuyor
(testle kanıtlı); analyze temiz.
```

### Paket 2 — Ortak oyun çekirdeği (GameDefinitions)

```
Şartname §4.0 + §1.3. Görev: GameType, defaultsFor, oyuncu sayıları,
adım-1 geçerli sayıları, mod uyumlama, isTeams, winnerHighest,
expectedRounds, targetPoints/targetReached/isTiedAtTarget, penaltyPresets,
preset encode/decode, winners, ranking, teamOf/teamTotals — saf Dart,
UI/DB importu yok. Config anahtarları birebir aynı string'ler.
Önce GameDefinitionsTest (33) + StatsBestWorstTest (4) Dart'a çevrilir.
Yapma: varsayılan değer değiştirme; anahtar yoksa davranışını "düzeltme".
Kabul: 37 test yeşil; analyze temiz.
```

### Paket 3 — Motorlar I: Küt + King

```
Şartname §4.1, §4.2. Görev: games/kut/engine.dart (seriler, görevler,
konuşan dönüşü, bonus/işler hesabı) ve games/king/engine.dart (bölümler,
sekans, seçim hakları, batan, King Tek Başına) saf Dart.
Önce KutEngineTest (14) + KingEngineTest (11) çevrilir; seri görev
anahtarları Kotlin KutSeries.kt'den birebir.
Yapma: görev anahtarı uydurma/çevirme; King Made kurallarını sadeleştirme.
Kabul: 25 test yeşil; analyze temiz.
```

### Paket 4 — Motorlar II: Okey 101 + Klasik Okey

```
Şartname §4.3, §4.4. Görev: score101 ve scoreClassic saf Dart fonksiyonları
(config + el girdisi → oyuncu puanları). TileOkeyScoringTest (19) önce
çevrilir. Kafa, elden, deste bitimi, eşli yeni/eski hesap birebir.
Yapma: formülü "mantıklı" diye değiştirme (örn. kafa ×4'te 2N'de kalır).
Kabul: 19 test yeşil; analyze temiz.
```

### Paket 5 — Motorlar III: Batak + Pişti + Tavla + Özel

```
Şartname §4.5–§4.8. Görev: batak/pisti/tavla motorları + özel oyun skor
yardımcıları saf Dart. Önce BatakEngineTest (17) + PistiEngineTest (14) +
TavlaEngineTest (7) + EngineBoundsTest (14) çevrilir.
Yapma: Pişti doğrulamasını gevşetme; eşli çift sayımı "düzeltme";
endMode yoksa davranışını değiştirme.
Kabul: 52 test yeşil; analyze temiz. Bu paketle birim altın testlerin
tamamı (167) Dart'ta yeşil olmalı; eksik varsa raporla.
```

### Paket 6 — Ortak UI + ana sayfa + oyuncular/profil

```
Şartname §2.3–2.5, §5 (ana sayfa, oyun seçimi, oyuncular, profil).
Görev: ortak bileşenler (marka arka planı, kart, avatar, boş durum,
yükleme/hata durumları, çift dokunma koruması, form durumu), navigasyon
iskeleti (tek stack, dedupe, kök pop yok), ana sayfa (devam et katlı
liste dahil), oyun seçimi, oyuncular CRUD+arşiv, profil (kafa kafaya).
String'ler ARB'den (TR+EN); hardcode metin yasak.
Yapma: oyun ekranı/panel yazma; tema rengi uydurma.
Kabul: HomeActiveGames + oyuncu akışı widget testleri yeşil; analyze temiz;
telefon + geniş (≥840) düzende taşma yok.
```

### Paket 7 — Jenerik kurulum + oyun ekranı iskeleti + sonuç

```
Şartname §4.0, §5 (jenerik kurulum, oyun, sonuç, paylaşım kartı).
Görev: iki adımlı kurulum (adım-1 doğrulaması, mod uyumlama, puan
ayarları), oyun ekranı iskeleti (toplamlar, lider farkı, ceza bölümü,
geri al/paylaş/şimdi bitir, snackbar undo, form restorasyonu), sonuç
içeriği (beraberlik, takım kartları, King banner/notları), paylaşım kartı
PNG + metin yedeği. Paneller bu pakette yer tutucu (manuel skor) olabilir.
Yapma: panel kurallarını iskelete gömme; undo'yu çok adımlı yapma.
Kabul: GenericFlow iskelet testleri (iki adım, snackbar undo, yükleme
hatası) + ResultContent (beraberlik) yeşil; analyze temiz.
```

### Paket 8 — Paneller I: King + Batak + Pişti

```
Şartname §5 giriş panelleri + §4.2/4.5/4.6. Görev: üç panelin tam
davranışı (doğrulamalar, önizleme, hata listeleri, form restorasyonu,
undo sonrası dolu form). PanelsUiTest (3) + KingSetupUiTest (1) çevrilir.
Yapma: Batak toplam/Pişti doğrulamasını gevşetme; King "yine de kaydet"i
kaldırma.
Kabul: ilgili widget testleri + her panelde uçtan uca akış testi yeşil.
```

### Paket 9 — Paneller II: 101 + Klasik + Tavla + Özel

```
Şartname §5 + §4.3/4.4/4.7/4.8. Görev: dört panel + özel oyun
liste/oluştur ekranları. GenericFlowUiTest'in oyun akışları tamamlanır.
Yapma: gösterge/kazanan ön seçimi ekleme; Crawford/ölü küp notlarını atlama.
Kabul: 7 oyunda uçtan uca akış testleri yeşil; analyze temiz.
```

### Paket 10 — Küt akışı (tam)

```
Şartname §4.1 + §5 Küt ekranları. Görev: oyuncu seçimi → seçenekler →
özel seri oluştur → koltuk sırası → ilk konuşan → hazır → oyun → görev
seçimi (final kilidi) → skor girişi (yalnız sayı) → tur sonucu (snackbar
undo) → bitiş/rövanş. AuditMediumUiTest Küt testleri çevrilir.
Yapma: ifade girişi ekleme; işler cezasını undo'da silme; final kilidini
kaldırma.
Kabul: Küt uçtan uca + erken bitirme + undo testleri yeşil; analyze temiz.
```

### Paket 11 — Geçmiş, istatistik, araçlar, rehber

```
Şartname §5 ilgili satırlar. Görev: geçmiş + detay (grafik, el düzenleme +
audit listesi), istatistik (yön kuralı), araçlar (zar/yazı-tura/sayaç/isim),
rehber akordeonu. StatisticsUiTest + ScreensFlow ilgili testleri çevrilir.
Yapma: istatistikte türleri tek ortalamada birleştirme; grafik kütüphanesi
ağırsa canvas ile çiz, gerekçelendir.
Kabul: ilgili testler yeşil; analyze temiz.
```

### Paket 12 — Ayarlar, yedek UI, geri bildirim

```
Şartname §3.4, §3.5, §5 ayarlar/geri bildirim. Görev: ayarlar ekranı
(dil/tema/toggle'lar), yedek dışa/içe UI (önizleme diyaloğu, 10 MB, hata
mesajları), geri bildirim formu (Formspree + mailto yedeği), gizlilik
bağlantısı. BackupMigrationTest (5) çevrilir (migration dahil).
Yapma: ayarları yedeğe ekleme; Formspree alan adlarını değiştirme; e-posta
adresini UI'da gösterme.
Kabul: yedek round-trip + bozuk dosya + önizleme testleri yeşil.
```

### Paket 13 — PWA + Firebase Hosting + mağaza hazırlığı

```
Şartname §1, §2.1. Görev: PWA manifesti (ad, ikonlar, tema rengi #06130B,
standalone), service worker ile çevrimdışı açılış, Firebase Hosting
yapılandırması (SPA rewrite, cache başlıkları), web'de Drift Wasm
çalışırlığı ve yedek dosya akışının web'de testi. Android/iOS build
yapılandırması: paket adı, ikon, sürüm; iOS için gerekli izin metinleri
(izin istenmiyorsa ekleme). Mağaza notları dosyası: Play'de mevcut
uygulamanın güncellenmesi (aynı paket + imza), App Store için hesap/inceleme
adımları listesi (uygulama içi satın alma/reklam yok beyanları, gizlilik
etiketi: veri toplanmıyor, geri bildirim istisnası).
Yapma: Firebase Auth/Firestore/App Check ekleme; analitik ekleme; hosting'e
deploy etme (deploy kullanıcı onayıyla ayrıca yapılır).
Kabul: flutter build web + build apk/appbundle başarılı; PWA Lighthouse
kurulabilirlik geçer; çevrimdışı açılışta veri korunur (test notu).
```

### Paket sırası ve paralellik

0 → 1 → 2 → (3, 4, 5 sıralı; motorlar birbirinden bağımsız ama aynı
çekirdeğe dayanır) → 6 → 7 → (8, 9, 10) → 11 → 12 → 13. Bir paket
denetimden geçmeden sonrakine başlanmaz; özellikle motor paketleri (3–5)
yeşil olmadan UI paketlerine geçilmez.

---

## 8. Denetim süreci

1. **Branch kuralı**: her paket `flutter/paket-<no>-<ad>` branch'inde;
   main'e doğrudan commit yok. Paket, önceki paketin denetimden geçmiş
   hâli üzerine açılır.
2. **Muse diff incelemesi**: her paket sonrası Muse diff'i bu şartnameye
   ve Kotlin kaynağa göre inceler; bulgular [Hata] / [Şartname sapması] /
   [Kapsam dışı ekleme] diye sınıflanır. Düzeltmeler aynı branch'te yapılır,
   yeniden denetlenir.
3. **Test silme yasağı**: altın test senaryosu silinemez, gevşetilemez,
   beklenen değeri değiştirilemez. Test yanlışsa gerekçe yazılır, karar
   kullanıcı/Muse verir; model kendi başına test değiştirmez. Test sayısı
   her pakette raporlanır, azalma kabul edilmez.
4. **Kapılar**: `dart analyze` temiz + ilgili testler yeşil olmadan paket
   "bitti" sayılmaz. Model test koşamadıysa bunu açıkça söyler, "geçti"
   demez.
5. **Kapsam disiplini**: şartnamede olmayan özellik eklenmez (widget, PDF,
   hesap, analitik, yeni oyun/dil). Model önerisi varsa kod yerine rapor
   notu olarak gelir.
6. **Veri uyumu kilidi**: config/meta anahtarları, yedek formatı ve
   "anahtar yoksa eski davranış" kuralları denetimde tek tek kontrol edilir;
   eski yedek örneği her veri paketinde içe aktarılıp doğrulanır.
7. **Sürüm/imza**: Android'de aynı paket adı + mevcut upload keystore ile
   imzalanır (Play'de güncelleme olarak çıkar); keystore ve şifresi modele
   verilmez, imzalama kullanıcı makinesinde yapılır.
