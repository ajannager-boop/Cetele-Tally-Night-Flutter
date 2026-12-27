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

  @override
  String get setupTitle => 'Oyun kurulumu';

  @override
  String get setupPlayers => 'Oyuncuları seç';

  @override
  String get setupOptions => 'Oyun seçenekleri';

  @override
  String get next => 'İleri';

  @override
  String get back => 'Geri';

  @override
  String get gameMode => 'Mod';

  @override
  String get startGame => 'Oyunu başlat';

  @override
  String get invalidPlayerCount => 'Bu oyun için geçerli oyuncu sayısını seç.';

  @override
  String roundLabel(Object count) {
    return '$count. el';
  }

  @override
  String get saveRound => 'Eli kaydet';

  @override
  String get undo => 'Geri al';

  @override
  String get finishGame => 'Oyunu bitir';

  @override
  String get resultTitle => 'Oyun sonucu';

  @override
  String get tieResult => 'Beraberlik';

  @override
  String get winnerResult => 'Kazanan';

  @override
  String get totals => 'Toplamlar';

  @override
  String get shareResult => 'Sonucu paylaş';

  @override
  String get copyResultText => 'Sonuç metnini kopyala';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get manualScore => 'Skor gir';

  @override
  String get kingMadeResult => 'King yaptı';

  @override
  String get earlyFinishNote => 'Oyun erken bitirildi.';

  @override
  String scoreValue(Object name) {
    return '$name için skor';
  }

  @override
  String get modeChoice => 'Seçimli';

  @override
  String get modeFixed => 'Sabit';

  @override
  String get modeSingle => 'Tekli';

  @override
  String get modeTeams => 'Eşli';

  @override
  String get modeAuction => 'İhale';

  @override
  String get modeKozMaca => 'Koz maçı';

  @override
  String get modeGommeli => 'Gömmeli';

  @override
  String get modeSelectable => 'Seçilebilir';

  @override
  String get modeSequential => 'Sıralı';

  @override
  String get roundSaved => 'El kaydedildi';

  @override
  String get confirmFinish => 'Oyunu bitirmek istediğinize emin misiniz?';

  @override
  String get confirmUndo => 'Son eli geri almak istediğinize emin misiniz?';

  @override
  String get confirmDeletePenalty =>
      'Bu cezayı silmek istediğinize emin misiniz?';

  @override
  String get rematch => 'Rövanş';

  @override
  String get homeButton => 'Ana sayfa';

  @override
  String get returnToGame => 'Oyuna geri dön';

  @override
  String get penalty => 'Ceza';

  @override
  String get penalties => 'Ceza';

  @override
  String get leader => 'Önde';

  @override
  String leadsBy(Object name, Object points) {
    return '$name $points puan önde';
  }

  @override
  String get noLeader => 'Lider yok';

  @override
  String get gameNotFound => 'Oyun bulunamadı.';

  @override
  String get goHome => 'Ana sayfaya dön';

  @override
  String get shareFailed => 'Sonuç paylaşılamadı.';

  @override
  String get copiedClipboard => 'Panoya kopyalandı';

  @override
  String get sectionEl => 'El';

  @override
  String get sectionKupa => 'Kupa';

  @override
  String get sectionErkek => 'Erkek';

  @override
  String get sectionKiz => 'Kız';

  @override
  String get sectionKoz => 'Koz';

  @override
  String get sectionRifki => 'Rıfkı';

  @override
  String get sectionSonIki => 'Son İki';

  @override
  String currentSection(Object name) {
    return 'Bölüm: $name';
  }

  @override
  String remainingPoints(Object points) {
    return 'Kalan puan: $points';
  }

  @override
  String teamLabel(Object number) {
    return 'Takım $number';
  }

  @override
  String get saveInvalid => 'Geçerli bir skor girin.';

  @override
  String get confirmFinishDesc => 'Kazanan mevcut toplamlardan belirlenir.';

  @override
  String get finish => 'Bitir';

  @override
  String get addPenalty => 'Ceza ekle';

  @override
  String get bidder => 'İhaleci';

  @override
  String get bid => 'İhale';

  @override
  String get trumpSuit => 'Koz rengi';

  @override
  String get handCount => 'El';

  @override
  String get preview => 'Önizleme';

  @override
  String rawHands(Object count) {
    return 'Alınan el: $count';
  }

  @override
  String get bidMade => 'ihaleyi yaptı';

  @override
  String get bidFailed => 'ihaleyi yapamadı';

  @override
  String handsMustTotal(Object total) {
    return 'El toplamı $total olmalı.';
  }

  @override
  String sideLabel(Object number) {
    return 'Taraf $number';
  }

  @override
  String get pistiCount => 'Pişti';

  @override
  String get valePisti => 'Vale piştisi';

  @override
  String get aceCount => 'As';

  @override
  String get valeCount => 'Vale';

  @override
  String get sinek2 => 'Sinek 2';

  @override
  String get karo10 => 'Karo 10';

  @override
  String get mostCards => 'En çok kart';

  @override
  String get cardsTaken => 'Kart sayısı';

  @override
  String get fixErrors => 'Kaydetmek için hataları düzeltin.';

  @override
  String get soz => 'Söz';

  @override
  String get validationErrors => 'Hatalar';

  @override
  String pointsPreview(Object points) {
    return 'Puan: $points';
  }

  @override
  String get selectorLabel => 'Seçen';

  @override
  String remainingRights(Object penalties, Object trumps) {
    return 'Kalan hak: $penalties ceza, $trumps koz';
  }

  @override
  String get saveAnyway => 'Yine de kaydet';

  @override
  String countsMismatch(Object total) {
    return 'Toplam beklenen değeri tutmuyor ($total). Yine de kaydedilsin mi?';
  }

  @override
  String get rifkiRequired => 'Rıfkıyı alanı seçin.';

  @override
  String get sonIkiRequired => 'Son İki alanlarını seçin.';

  @override
  String get kingMadeRule => 'King yapma kuralı';

  @override
  String get kingMadeIgnored => 'Yok say';

  @override
  String get kingMadeCounted => 'Say';

  @override
  String get kingMadeCelebrate => 'Kutla';

  @override
  String get suitSpades => 'Maça';

  @override
  String get suitHearts => 'Kupa';

  @override
  String get suitDiamonds => 'Karo';

  @override
  String get suitClubs => 'Sinek';

  @override
  String get kutSeatOrder => 'Koltuk sırası';

  @override
  String get kutFirstSpeaker => 'İlk konuşan';

  @override
  String get kutReady => 'Hazır';

  @override
  String get kutShuffle => 'Karıştır';

  @override
  String get kutSummary => 'Özet';

  @override
  String get kutSeries => 'Seri';

  @override
  String get kutCustomSeries => 'Özel seri';

  @override
  String get kutCustomSeriesCreate => 'Özel seri oluştur';

  @override
  String get kutCustomSeriesName => 'Seri adı';

  @override
  String get kutCustomSeriesNameRequired => 'Seri adı zorunlu.';

  @override
  String get kutCustomSeriesAtLeastOneTask => 'En az bir görev seç.';

  @override
  String get kutIslerPenalty => 'İşler cezası';

  @override
  String get kutSpeakerBonus => 'Konuşan bonusu';

  @override
  String get kutSpeakerBonusPoints => 'Bonus puanı';

  @override
  String get kutWarningOutOfRange => '3–5 oyuncu önerilir.';

  @override
  String get kutTask => 'Görev';

  @override
  String get kutTaskHint => 'Görev seçilmedi';

  @override
  String get kutFinal => 'Elden Bitiş';

  @override
  String get kutFinalLocked => 'Final, tüm görevler bitmeden kilitli.';

  @override
  String get kutSpeakerLabel => 'Konuşan';

  @override
  String get kutScoreEntry => 'Skor gir';

  @override
  String get kutFinishChip => 'Bitir';

  @override
  String get kutRoundPenalty => 'Tur cezası';

  @override
  String get kutTotalLabel => 'Toplam';

  @override
  String get kutOutcomeFinished => 'Bitirdi';

  @override
  String get kutOutcomeOpened => 'Açtı';

  @override
  String get kutOutcomeNotOpened => 'Açamadı';

  @override
  String get kutOutcomeSelect => 'Konuşan sonucu';

  @override
  String get kutFinishNow => 'Şimdi bitir';

  @override
  String get kutNextRound => 'Sonraki tur';

  @override
  String get kutEditScores => 'Skorları düzenle';

  @override
  String get kutInvalidScores => 'Tüm alanlar geçerli değil.';

  @override
  String get kutNoTasks => 'Kullanılabilir görev yok.';

  @override
  String get kutSeriesName1 => 'Masa Standardı';

  @override
  String get kutSeriesName2 => 'Hızlı 5';

  @override
  String get kutSeriesName3 => 'Kahvehane';

  @override
  String get kutSeriesName4 => 'Üçlüler';

  @override
  String get kutSeriesName5 => 'Gelişmiş';

  @override
  String get kutSeriesName6 => 'Marathon';

  @override
  String kutSeriesDetail(Object name) {
    return 'Seri: $name';
  }

  @override
  String get kutModeLabel => 'Mod';

  @override
  String get kutIslerPenaltyPoints => 'İşler cezası puanı';

  @override
  String get kutBonusEnabled => 'Açık';

  @override
  String get kutBonusDisabled => 'Kapalı';

  @override
  String kutCurrentSpeaker(Object name) {
    return 'Konuşan: $name';
  }

  @override
  String kutTaskLabel(Object name) {
    return 'Görev: $name';
  }

  @override
  String get kutAvailableTasks => 'Kullanılabilir görevler';

  @override
  String get kutFinalRound => 'Final eli';

  @override
  String get kutLeaderStar => 'Lider';

  @override
  String kutCurrentRound(Object count) {
    return '$count. el';
  }

  @override
  String kutIslerPenaltyChip(Object points) {
    return 'İş +$points';
  }

  @override
  String kutSpeakerBonusChip(Object points) {
    return 'Bonus $points';
  }

  @override
  String kutScoreValue(Object name) {
    return '$name için skor';
  }

  @override
  String get kutSaveRoundTask => 'Eli kaydet';
}
