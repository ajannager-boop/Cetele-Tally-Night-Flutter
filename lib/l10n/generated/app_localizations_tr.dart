// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get homeTitle => 'Çetele';

  @override
  String get newGame => 'Yeni oyun';

  @override
  String get loadingMessage => 'Çaylar demleniyor…';

  @override
  String get continueGame => 'Devam et';

  @override
  String otherActiveGames(Object count) {
    return 'Diğer aktif oyunlar ($count)';
  }

  @override
  String gameRoundCount(Object count) {
    return '$count el';
  }

  @override
  String get players => 'Oyuncular';

  @override
  String get history => 'Geçmiş';

  @override
  String get statistics => 'İstatistik';

  @override
  String get tools => 'Araçlar';

  @override
  String get settings => 'Ayarlar';

  @override
  String get playerListTitle => 'Oyuncular';

  @override
  String get addPlayer => 'Oyuncu ekle';

  @override
  String get editPlayer => 'Oyuncuyu düzenle';

  @override
  String get firstName => 'Ad';

  @override
  String get lastName => 'Soyad';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get archivePlayer => 'Oyuncuyu kaldır';

  @override
  String get archivePlayerConfirm => 'Bu oyuncuyu arşivlemek istiyor musun?';

  @override
  String get duplicatePlayer => 'Bu isimde bir oyuncu zaten var.';

  @override
  String get requiredName => 'Ad alanı boş bırakılamaz.';

  @override
  String get noPlayers => 'Henüz oyuncu yok.';

  @override
  String get profile => 'Oyuncu profili';

  @override
  String get completedGames => 'Bitmiş oyun';

  @override
  String get wins => 'Galibiyet';

  @override
  String get headToHead => 'Karşılaşmalar';

  @override
  String get noHeadToHead => 'Henüz birlikte bitmiş oyun yok.';

  @override
  String activeGameDate(Object count, Object date) {
    return '$date · $count el';
  }

  @override
  String get deleteGame => 'Oyunu sil';

  @override
  String get deleteGameConfirm => 'Bu aktif oyunu silmek istiyor musun?';

  @override
  String get loadingError => 'İçerik yüklenemedi.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get gameNameKut => 'Küt';

  @override
  String get gameNameKing => 'King';

  @override
  String get gameNameOkey101 => '101 Okey';

  @override
  String get gameNameClassicOkey => 'Klasik Okey';

  @override
  String get gameNameBatak => 'Batak';

  @override
  String get gameNamePisti => 'Pişti';

  @override
  String get gameNameTavla => 'Tavla';

  @override
  String get gameNameCustom => 'Özel oyun';
}
