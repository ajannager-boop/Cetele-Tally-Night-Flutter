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
