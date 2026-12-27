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
    return 'Kalan: $points';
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

  @override
  String get kutRoundResultTitle => 'Tur Sonucu';

  @override
  String kutRoundOfTotal(int round, int total) {
    return 'Oyun $round / $total';
  }

  @override
  String get kutRoundPoints => 'Tur Puanı';

  @override
  String kutBreakdownFormat(int remaining, int penalty) {
    return 'Kalan $remaining + Ceza $penalty';
  }

  @override
  String kutBreakdownBonusFormat(String points) {
    return 'Konuşan bonusu: $points';
  }

  @override
  String get kutExitTitle => 'Oyundan çıkılsın mı?';

  @override
  String get kutExitConfirm =>
      'Oyun kaydedildi; ana sayfadan devam edebilirsiniz.';

  @override
  String get kutExit => 'Çık';

  @override
  String get historyAll => 'Tümü';

  @override
  String get historyEmpty => 'Henüz bitmiş oyun yok.';

  @override
  String get historyDetailTitle => 'Oyun geçmişi';

  @override
  String historyOffset(Object points) {
    return 'Başlangıç ofseti: $points';
  }

  @override
  String get historyCumulative => 'Kümülatif';

  @override
  String get historyRounds => 'Eller';

  @override
  String get historyEditRound => 'Eli düzenle';

  @override
  String get historyEditHistory => 'Düzenleme geçmişi';

  @override
  String get historyNoEdits => 'Henüz düzenleme yok.';

  @override
  String historyAuditEntry(
      Object name, Object newValue, Object oldValue, Object round) {
    return 'El $round · $name: $oldValue → $newValue';
  }

  @override
  String historyKingBalance(Object total) {
    return 'King sıfır dengesi: $total';
  }

  @override
  String historyRoundLine(Object penalty, Object score, Object total) {
    return '$score ($penalty) = $total';
  }

  @override
  String get statsTotalGames => 'Toplam oyun';

  @override
  String get statsTotalRounds => 'Toplam el';

  @override
  String get statsUniquePlayers => 'Benzersiz oyuncu';

  @override
  String get statsMostPlayed => 'En çok oynanan';

  @override
  String get statsPlayed => 'Oynanan';

  @override
  String get statsBest => 'En iyi';

  @override
  String get statsWorst => 'En kötü';

  @override
  String get statsAverage => 'Ortalama';

  @override
  String get statsGames => 'Oyun';

  @override
  String get toolsDice => 'Zar';

  @override
  String toolsDiceCount(Object count) {
    return '$count zar';
  }

  @override
  String get toolsRoll => 'At';

  @override
  String toolsDiceResult(Object values) {
    return 'Zar sonucu: $values';
  }

  @override
  String get toolsCoin => 'Yazı tura';

  @override
  String get toolsHeads => 'Yazı';

  @override
  String get toolsTails => 'Tura';

  @override
  String get toolsFlip => 'At';

  @override
  String get toolsTimer => 'Sayaç';

  @override
  String toolsMinutes(Object count) {
    return '$count dk';
  }

  @override
  String get toolsStart => 'Başlat';

  @override
  String get toolsPause => 'Duraklat';

  @override
  String get toolsReset => 'Sıfırla';

  @override
  String get toolsTimerDone => 'Süre doldu!';

  @override
  String get toolsNamePicker => 'İsim seçici';

  @override
  String get toolsPick => 'Seç';

  @override
  String get toolsNamePickerEmpty => 'Önce oyuncu ekle.';

  @override
  String toolsPickedName(Object name) {
    return 'Seçilen: $name';
  }

  @override
  String get guideTitle => 'Rehber';

  @override
  String get guideKut =>
      'Amaç:\nEn düşük toplam puana ulaşan kazanır.\nOyuncular:\nEn az 2 oyuncu; 3–5 oyuncu önerilir. Koltuk sırası düzenlenebilir, ilk konuşan seçilir.\nSeriler:\n6 hazır seri ya da özel seri kullanılır. Her seride görevlerin ardından final eli (Elden Bitiş) oynanır.\nGörevler:\nSeçmeli modda görevler oyun sırasında seçilir; final eli tüm görevler bitmeden kilitlidir. Sıralı modda sıra sabittir.\nPuanlama:\nHer oyuncu el sonucunu kendisi girer; yalnız rakam kullanılır, boş alan geçersizdir. Bitiren oyuncu 0 yazar.\nİşler cezası:\nİş atan oyuncuya el başına belirlenen ceza eklenir.\nKonuşan bonusu:\nAçıksa konuşan bitirirse bonus düşülür, açamazsa eklenir.\nBitiş:\nTüm görevler ve final eli oynanınca oyun biter, en düşük toplam kazanır; \'Şimdi bitir\' ile erken de bitirilebilir.';

  @override
  String get guideKing =>
      'Amaç:\n20 el sonunda en yüksek puana ulaşan kazanır.\nBölümler:\nEl, Kupa, Erkek, Kız, Koz, Rıfkı ve Son İki bölümleri sırayla oynanır.\nPuanlar:\nEl, Kupa, Erkek, Kız, Rıfkı ve Son İki eksi (ceza) puandır; Koz artı puandır.\nSeçimli mod:\nSeçen oyuncu bölümü belirler; ceza ve koz hakları sınırlıdır. İlk 4 elde koz seçilemez.\nKing Tek Başına:\nKoz elinde yeterli el alan King yapar; kurala göre el yok sayılır, sayılır ya da kutlanır.\nBitiş:\nSabit sırada 20 el oynanır veya oyun erken bitirilebilir.';

  @override
  String get guideOkey101 =>
      'Amaç:\nEli bitiren en az cezayı alır; diğer oyuncular kalan taşlara göre ceza yazar.\nOyuncular:\nTekli 2–4 oyuncu; eşli tam 4 oyuncu. Eşli takımlar koltuk sırasına göre kurulur.\nElde bitiş:\nBitiren ceza yazmaz; diğerleri durumlarına göre (açtı, açamadı, çift açtı...) ceza alır.\nÇarpanlar:\nNormal ×1; okey, çift veya elden bitiş ×2; okeyli çift ya da elden ×4.\nDeste biterse:\nKurala göre yarım ceza uygulanır veya herkes 0 yazar.\nKazanan:\nTeklide en yüksek cezayı alanlar kaybeder; eşlide düşük takım toplamı kazanır.\nCeza kalemleri:\nİşlek taş, okey atma, geri toplama ve okey alınması ayrı ceza olarak eklenebilir.';

  @override
  String get guideClassicOkey =>
      'Amaç:\nYarışta başlangıç puanından sıfıra ilk düşen kaybeder; sabit elde en yüksek toplam kazanır.\nOyuncular:\nTekli 2–4 oyuncu; eşli tam 4 oyuncu.\nPuanlama:\nEli bitiren 0 alır; diğerleri el tipine göre düşme puanı yazar.\nDüşme bazı:\nProfil (1/2, 2/4 veya özel) el tipi çarpanıyla çarpılır.\nGösterge:\nAçıksa gösteren oyuncu dışındakiler gösterge puanı yazar.\nBitiş:\nSabit el sayısı dolunca veya yarışta biri sıfıra ulaşınca oyun biter.';

  @override
  String get guideBatak =>
      'Amaç:\nEn yüksek puana ulaşan kazanır.\nModlar:\nİhale (4), eşli (4), koz maça (4) ve gömmeli (3).\nİhale:\nİhaleci aldığı el sayısına göre puan alır; ihaleyi yapamazsa ceza yazar.\nEller:\nHer elde alınan el toplamı 13 (gömmeli 16) olmalıdır.\nYandan batma:\nİhaleci dışında el alamayanlar kurala göre ceza yazar.\nKoz maça:\nSözlü kozdan az el alan ya da kozu geçen ceza yazar; sözsüzde her el ×10 puandır.\nBitiş:\nBelirlenen el sayısı dolunca veya hedefe ulaşınca oyun biter.';

  @override
  String get guidePisti =>
      'Amaç:\nEn yüksek puana ulaşan kazanır (varsayılan hedef 101).\nOyuncular:\nTekli tam 2 oyuncu; eşli tam 4 oyuncu.\nPişti:\nAynı sayıda kartla pişti yapılır; vale piştisi daha değerlidir.\nPuanlar:\nPişti 10, vale piştisi 20; as, vale, sinek 2, karo 10 ve en çok kart puanları eklenir.\nKart sayısı:\nEn çok kartı alan taraf puan alır; eşitlikte kimse puan almaz.\nBitiş:\nHedefe ulaşan kazanır; hedefte beraberlikte bir el daha oynanır.';

  @override
  String get guideTavla =>
      'Amaç:\nEn yüksek puana ulaşan kazanır (varsayılan hedef 5).\nOyuncular:\nTam 2 oyuncu.\nEl tipleri:\nNormal 1, mars 2, katmerli 3 puan değerindedir (ayarlanabilir).\nKüp:\nKüp açıksa teklif edilir; kabul edilirse puan küp değeriyle çarpılır, pas geçilirse normal sayılır.\nCrawford:\nHedefe bir kalan oyuncu için küp bir el yasaklanır; ölü küp de bu kurala dahildir.\nBitiş:\nHedefe ulaşan veya el sayısı dolan kazanır.';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageSystem => 'Sistem';

  @override
  String get settingsLanguageTr => 'Türkçe';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsSound => 'Ses';

  @override
  String get settingsVibration => 'Titreşim';

  @override
  String get settingsKeepScreenOn => 'Ekranı açık tut';

  @override
  String get settingsBackup => 'Yedek';

  @override
  String get backupExport => 'Yedeği dışa aktar';

  @override
  String get backupImport => 'Yedeği içe aktar';

  @override
  String get backupExported => 'Yedek kaydedildi.';

  @override
  String get backupExportFailed => 'Yedek kaydedilemedi.';

  @override
  String get backupImportFailed => 'Yedek içe aktarılamadı.';

  @override
  String get backupImported => 'Yedek geri yüklendi.';

  @override
  String get backupInvalid => 'Yedek dosyası geçersiz.';

  @override
  String get backupTooLarge => 'Dosya 10 MB sınırını aşıyor.';

  @override
  String get backupPreviewTitle => 'Yedeği içe aktar';

  @override
  String backupPreviewPlayers(Object count) {
    return 'Oyuncu: $count';
  }

  @override
  String backupPreviewGames(Object count) {
    return 'Oyun: $count';
  }

  @override
  String backupPreviewActive(Object count) {
    return 'Aktif oyun: $count';
  }

  @override
  String backupPreviewRounds(Object count) {
    return 'El: $count';
  }

  @override
  String get backupOverwriteWarning =>
      'Mevcut verilerin tamamı bu yedekle değiştirilecek.';

  @override
  String get backupImportConfirm => 'İçe aktar';

  @override
  String get settingsFeedback => 'Geri bildirim';

  @override
  String get settingsPrivacy => 'Gizlilik politikası';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String versionLabel(Object version) {
    return 'Sürüm $version';
  }

  @override
  String get privacyOpenFailed => 'Bağlantı açılamadı.';

  @override
  String get feedbackTitle => 'Geri bildirim';

  @override
  String get feedbackCategory => 'Kategori';

  @override
  String get feedbackCategorySuggestion => 'Öneri';

  @override
  String get feedbackCategoryComplaint => 'Şikayet';

  @override
  String get feedbackCategoryOther => 'Diğer';

  @override
  String get feedbackName => 'İsim (isteğe bağlı)';

  @override
  String get feedbackMessage => 'Mesaj';

  @override
  String get feedbackMessageRequired => 'Mesaj alanı boş bırakılamaz.';

  @override
  String get feedbackSend => 'Gönder';

  @override
  String get feedbackSuccess => 'Teşekkürler!';

  @override
  String get feedbackSuccessDesc => 'Geri bildirimin gönderildi.';

  @override
  String get feedbackError => 'Geri bildirim gönderilemedi.';

  @override
  String get feedbackSendEmail => 'E-postayla gönder';

  @override
  String get feedbackEmailFailed => 'E-posta uygulaması açılamadı.';

  @override
  String feedbackSubject(Object category) {
    return 'Çetele geri bildirim: $category';
  }

  @override
  String get scoreSettings => 'Puan ayarları';

  @override
  String get setupIncompatibleMode =>
      'Seçilen mod, oyuncu sayısıyla uyumsuz. Modu değiştirin veya oyuncu seçimine dönün.';

  @override
  String get handsCount => 'El sayısı';

  @override
  String get lossRule => 'Kaybeden kuralı';

  @override
  String get lossLast1 => 'Son 1';

  @override
  String get lossLast2 => 'Son 2';

  @override
  String get penaltyPoints => 'Ceza puanı';

  @override
  String get pairsNotOpenRule => 'Çift açamama kuralı';

  @override
  String get ruleFlat => 'Sabit';

  @override
  String get ruleMultiplied => 'Çarpanlı';

  @override
  String get deckOutRule => 'Deste biterse';

  @override
  String get deckFull => 'Tam ceza';

  @override
  String get deckHalf => 'Yarım ceza';

  @override
  String get deckCancel => 'El iptal';

  @override
  String get kafaRule => 'Kafa';

  @override
  String get optionOn => 'Açık';

  @override
  String get optionOff => 'Kapalı';

  @override
  String get eldenPartner => 'Elden bitişte eş';

  @override
  String get partnerPenalty => 'Ceza yazar';

  @override
  String get partnerZero => '0 yazar';

  @override
  String get finisherPoints => 'Bitiren puanı';

  @override
  String get notOpenPoints => 'Açamayan puanı';

  @override
  String get jokerLeftPoints => 'Elde kalan okey puanı';

  @override
  String get endMode => 'Bitiş';

  @override
  String get endRace => 'Yarış';

  @override
  String get endFixedHands => 'Sabit el';

  @override
  String get endTarget => 'Hedef puan';

  @override
  String get endFree => 'Serbest';

  @override
  String get endValue => 'Bitiş değeri';

  @override
  String get startPoints => 'Başlangıç puanı';

  @override
  String get dropProfile => 'Düşme profili';

  @override
  String get optionCustom => 'Özel';

  @override
  String get dropBase => 'Düşme bazı';

  @override
  String get indicator => 'Gösterge';

  @override
  String get teamScoring => 'Eşli hesaplama';

  @override
  String get teamTotalScoring => 'Takım toplamı';

  @override
  String get individualScoring => 'Bireysel';

  @override
  String get indicatorPoints => 'Gösterge puanı';

  @override
  String get scoringProfile => 'Puan profili';

  @override
  String get profileElKadar => 'El kadar';

  @override
  String get profileX10 => 'x10';

  @override
  String get zeroPenalty => 'Yandan batma';

  @override
  String get zeroMode => 'Yandan batma hesabı';

  @override
  String get zeroBid => 'İhale kadar';

  @override
  String get zeroFixed => 'Sabit puan';

  @override
  String get zeroOff => 'Yok';

  @override
  String get kozSoz => 'Sözlü koz maçı';

  @override
  String get kozOver => 'Kozu geçme cezası';

  @override
  String get teamDefenderScoring => 'Savunan takım hesabı';

  @override
  String get othersPerTrick => 'Diğerleri el başına';

  @override
  String get zeroFixedPoints => 'Sabit yandan batma puanı';

  @override
  String get kingFirstFourPenalty => 'İlk 4 el koz yasağı';

  @override
  String get kingBatanRule => 'Batan sınırı';

  @override
  String get batanMinus10 => '-10 ve altı';

  @override
  String get batanBelowZero => '0 altı';

  @override
  String get kingThreshold => 'King yapma el sınırı';

  @override
  String get pointsSuffix => 'puanı';

  @override
  String get pistiPoints => 'Pişti puanı';

  @override
  String get pistiValePoints => 'Vale piştisi puanı';

  @override
  String get pistiAcePoints => 'As puanı';

  @override
  String get pistiJackPoints => 'Vale puanı';

  @override
  String get pistiSinek2Points => 'Sinek 2 puanı';

  @override
  String get pistiKaro10Points => 'Karo 10 puanı';

  @override
  String get pistiMostCardsPoints => 'En çok kart puanı';

  @override
  String get tavlaPreset => 'Tavla kuralı';

  @override
  String get presetTraditional => 'Geleneksel';

  @override
  String get presetModern => 'Modern';

  @override
  String get cube => 'Katlama küpü';

  @override
  String get katmerli => 'Katmerli';

  @override
  String get crawford => 'Crawford';

  @override
  String get tavlaNormalPoints => 'Normal puan';

  @override
  String get tavlaMarsPoints => 'Mars puanı';

  @override
  String get tavlaKatmerliPoints => 'Katmerli puanı';

  @override
  String get customGames => 'Özel oyunlar';

  @override
  String get createCustomGame => 'Özel oyun oluştur';

  @override
  String get customGameName => 'Oyun adı';

  @override
  String get customNameRequired => 'Oyun adı zorunlu.';

  @override
  String get noCustomGames => 'Henüz özel oyun yok.';

  @override
  String get minPlayers => 'En az oyuncu';

  @override
  String get maxPlayers => 'En çok oyuncu';

  @override
  String get winnerDirection => 'Kazanan';

  @override
  String get winnerHigh => 'En yüksek puan';

  @override
  String get winnerLow => 'En düşük puan';

  @override
  String get startingScore => 'Başlangıç skoru';

  @override
  String get quickButtons => 'Hızlı tuşlar';

  @override
  String get penaltyPresets => 'Ceza presetleri';

  @override
  String get presetLabel => 'Etiket';

  @override
  String get presetPoints => 'Puan';

  @override
  String get addPreset => 'Satır ekle';

  @override
  String get deleteCustomGame => 'Özel oyunu sil';

  @override
  String get deleteCustomGameConfirm =>
      'Bu özel oyun tanımı silinsin mi? Açılmış oyunlar etkilenmez.';

  @override
  String playerRange(int min, int max) {
    return '$min–$max oyuncu';
  }

  @override
  String get customSetupSummary =>
      'Tanım seçenekleri kurulumda değiştirilemez.';

  @override
  String selectionOrder(int order) {
    return 'Seçim sırası $order';
  }

  @override
  String get totalsTitle => 'Toplam Puanlar';

  @override
  String get inHandPenalties => 'El İçi Cezalar';

  @override
  String get delete => 'Sil';

  @override
  String get penaltyDeleteTitle => 'Ceza silinsin mi?';

  @override
  String penaltyDeleteConfirm(String label, int points) {
    return '$label cezası ($points puan) silinecek.';
  }

  @override
  String get penaltyIslekTas => 'İşlek Taş Atma';

  @override
  String get penaltyOkeyAtma => 'Okey Atma';

  @override
  String get penaltyGeriToplama => 'Açtığını Geri Toplama';

  @override
  String get penaltyOkeyAlinmasi => 'İşlediğin Okeyin Alınması';

  @override
  String get penaltyElGosterme => 'El Gösterme';

  @override
  String get penaltyIslerAtma => 'İşler Atma';

  @override
  String get speakerBonusTitle => 'Konuşan Bonusu';

  @override
  String kingSelector(String name) {
    return 'Seçen: $name';
  }

  @override
  String kingTaker(String name) {
    return 'Konuşan: $name';
  }

  @override
  String kingUnitPoints(int points) {
    return 'Birim: $points puan';
  }

  @override
  String get kingCountsHint => 'Her oyuncunun aldığı el/kart sayısını girin';

  @override
  String kingRightsChoice(String name, int penalties, int trumps) {
    return '$name — Ceza hakkı: $penalties, Koz hakkı: $trumps';
  }

  @override
  String kingRightsFixed(String name, int count) {
    return '$name — kalan koz hakkı: $count/2';
  }

  @override
  String leaderGap(String name, int gap) {
    return 'Lider: $name · Fark: $gap';
  }

  @override
  String get homeTagline => 'Skor defteri · Tally Night';

  @override
  String get homeNewGameSub => 'Oyun seç ve başlat';

  @override
  String get homeHistorySub => 'Tamamlanan oyunlar';

  @override
  String get homeStatisticsSub => 'Oyuncu ve oyun istatistikleri';

  @override
  String get homeSettingsSub => 'Dil, tema ve uygulama ayarları';

  @override
  String get toolsSubtitle => 'Zar, yazı-tura, sayaç ve isim kurası';

  @override
  String homeFooter(String version) {
    return 'Çetele · Skor Defteri v$version';
  }

  @override
  String playersRegistered(int count) {
    return '$count oyuncu kayıtlı';
  }

  @override
  String get playersSearchHint => 'Oyuncu ara';

  @override
  String get shareColumnPlayer => 'OYUNCU';

  @override
  String get shareColumnScore => 'PUAN';

  @override
  String shareWinnerFormat(String names) {
    return 'Kazanan: $names';
  }

  @override
  String get shareFooter => 'Çetele · Skor Defteri';

  @override
  String get shareChooserTitle => 'Skoru paylaş';
}
