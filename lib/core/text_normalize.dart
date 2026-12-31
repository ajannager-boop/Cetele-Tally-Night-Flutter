/// Türkçe duyarlı metin normalizasyonu: Dart toLowerCase 'I'→'i' ve
/// 'İ'→'i̇' (birleşik nokta) üretir; arama/sıralama/baş harfte yanlış.
/// Burada I→ı, İ→i, i→İ, ı→I eşlemesi açıkça yapılır.
String turkishLower(String value) =>
    value.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

String turkishUpper(String value) =>
    value.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Arama anahtarı: Türkçe küçük harf + aksan katlama (ş→s, ğ→g, ü→u,
/// ö→o, ç→c, ı→i) böylece "isik" araması "Işık"ı bulur.
String searchFold(String value) {
  const fold = {
    'ş': 's',
    'ğ': 'g',
    'ü': 'u',
    'ö': 'o',
    'ç': 'c',
    'ı': 'i',
    'â': 'a',
    'î': 'i',
    'û': 'u',
  };
  final lower = turkishLower(value.trim());
  return lower.split('').map((ch) => fold[ch] ?? ch).join();
}

bool turkishContains(String haystack, String needle) =>
    searchFold(haystack).contains(searchFold(needle));

/// Firestore kuralındaki metin boyutu sınırına uydurur (12. tur çapraz
/// kontrol): kural `size()` kod noktası sayar, Dart `length` UTF-16
/// birimi; kırpma rune bazlı yapılır ki vekil çift bölünmesin. Sınırı
/// aşan görünen ad/oyun adı bütün belgeyi permission-denied ile
/// düşürmesin diye yazma sınırında uygulanır.
String? clampText(String? value, int maxRunes) {
  if (value == null) return null;
  final runes = value.runes;
  if (runes.length <= maxRunes) return value;
  return String.fromCharCodes(runes.take(maxRunes));
}

/// Fotoğraf URL'si kural sınırını aşıyorsa kırpmak adresi bozar;
/// alan hiç yazılmaz.
String? clampPhotoUrl(String? value) =>
    (value == null || value.length > 2048) ? null : value;
