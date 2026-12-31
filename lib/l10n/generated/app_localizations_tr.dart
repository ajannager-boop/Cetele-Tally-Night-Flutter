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
  String get newGame => 'Yeni Oyun';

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
    return '$date · El $count';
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
  String get genericScoreHint => 'Puan';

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
  String get pistiCount => 'Pişti sayısı';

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
  String get kingMadeIgnored =>
      'Koz Puanı Sayılmaz + Oyun Biter (King Tek Başına)';

  @override
  String get kingMadeCounted => 'Koz Puanı Sayılır + Oyun Biter';

  @override
  String get kingMadeCelebrate => 'Kutlama (Oyun 20 El Devam Eder)';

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
  String get kutShuffle => 'Rastgele';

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
  String get kutNextRound => 'Sonraki Oyun';

  @override
  String get kutEditScores => 'Skoru Düzenle';

  @override
  String get kutInvalidScores => 'Bazı alanlar geçerli değil.';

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
  String get kutAvailableTasks => 'Uygun Görevler';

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
  String kutBreakdownFormat(int arg1, int arg2) {
    return 'Kalan $arg1 + Ceza $arg2';
  }

  @override
  String kutBreakdownBonusFormat(String arg1) {
    return 'Konuşan bonusu: $arg1';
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
  String get historyDetailTitle => 'Oyun Detayı';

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
  String get statsTotalRounds => 'Toplam el/tur';

  @override
  String get statsUniquePlayers => 'Oyuncu sayısı';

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
  String get toolsDiceCount => 'Zar sayısı';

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
  String get guideTitle => 'Nasıl Oynanır';

  @override
  String get guideKut =>
      'Amaç:\nKüt, diğer adıyla Amerikano, her elinde farklı bir açılış şartı olan bir el açma oyunudur. Amaç, o elin şartını tamamlayıp elindeki kartları herkesten önce bitirmek ve bütün eller sonunda en düşük toplam puanda kalmaktır. Elde kalan her kart ceza puanıdır; erken açmak ve eldeki pahalı kartları azaltmak bitirmek kadar önemlidir.\nKurulum ve Dağıtım:\nOyun genellikle 3-5 kişiyle, iki iskambil destesi ve jokerlerle oynanır; masaya göre 2 veya 4 joker kullanılır. Her oyuncuya 13 kart dağıtılır, bir kart açık konularak çöp başlatılır, kalan kartlar kapalı deste olur. Oynanacak görevlerin listesi baştan bellidir: örneğin bir 3\'lü küt, iki 3\'lü seri, bir 4\'lü küt ve bir 4\'lü seri, 5-7 çift gibi şartlar giderek zorlaşır. Her el, sırası gelen konuşan oyuncu kalan görevlerden birini seçer; konuşma sırası her el bir sonraki oyuncuya geçer. Bazı masalarda konuşan için bonus uygulanır: eli bitirirse bonus kadar eksi, hiç açamazsa bonus kadar artı yazar. Bonusun olup olmadığı ve miktarı başlamadan anlaşılmalıdır; uygulamada konuşan bonusu varsayılan olarak kapalıdır, kurulumda isteğe bağlı açılabilir.\nOynanış:\nKüt, aynı sayıdan farklı renklerde en az üç karttır (örneğin üç 7). Seri, aynı renkten sıralı en az üç karttır (örneğin kupa 4-5-6); As hem A-2-3 hem Q-K-A serisinde kullanılabilir ama K-A-2 olmaz. Çift, iki desteden gelen birebir aynı iki karttır ve yalnızca çift görevlerinde geçerlidir. Joker, eksik kartın yerine geçer. Sırası gelen oyuncu desteden bir kart çeker ya da çöpün üstündeki açık kartı alır, oynayabiliyorsa oynar ve bir kart atarak turunu bitirir. Dağıtım sonrası ilk turda kimse açamaz. Açmak, elin şartındaki grupları tam istenen büyüklükte, tek seferde yere koymaktır; ilk açılış gruplarında joker kullanılmaz ve açılan turda başka kart işlenemez. Açtıktan sonraki turlarda oyuncu masadaki her gruba kart işleyebilir, yeni küt/seri açabilir ve yerdeki jokerin yerine gerçek kartını koyarak jokeri alabilir. Hiç açmamış oyuncu masaya kart işleyemez. Sırası gelmeyen oyuncu, atılan kartı desteden bir ceza kartı çekerek alabilir; bu hak bir elde genellikle en fazla dört kez kullanılır. Masadaki bir gruba işlenebilecek kartı atmak işler atmadır ve 25 ceza puanı yazar. Joker, son kart değilse atılamaz.\nPuanlama:\nBir oyuncu son kartını atıp elini bitirince el sona erer ve bitiren 0 yazar. Diğerleri ellerinde kalan kartların puanını yazar: 2-9 arası kartlar üzerindeki sayı kadar, 10, Vale, Kız ve Papaz 10\'ar, As 11, Joker 25 puandır. Hiç açamayan oyuncu elindeki bütün kartların puanını yazar. Bitiren son kart olarak joker atarsa diğer oyuncuların kart puanları iki katı yazılır. İşler atma cezaları ve varsa konuşan bonusu bu toplama ayrıca eklenir.\nOyun ve Maç Bitişi:\nListedeki bütün görevler birer kez oynanır. Son el her zaman Elden Bitiş\'tir: oyuncu, daha önce hiç açmadan, elindeki kartların birini atıp kalanını geçerli küt ve seriler hâlinde tek seferde yere koyarak bitirir. Son elden sonra puanlar toplanır; en düşük toplamı olan oyuncu oyunu kazanır. Eşitlikte birincilik paylaşılır ya da masa bir el daha oynar.';

  @override
  String get guideKing =>
      'Amaç:\nKing, dört kişinin herkes kendi adına oynadığı, 20 el süren bir iskambil oyunudur. Bazı ellerde amaç istenmeyen kartları veya elleri almamak (ceza oyunları), bazı ellerde olabildiğince çok el toplamaktır (koz oyunları). Yirmi el sonunda en yüksek toplam puana ulaşan oyuncu kazanır.\nKurulum ve Dağıtım:\n52 kartlık tek deste kullanılır, joker yoktur. Kartların büyüklük sırası As, Papaz, Kız, Vale, 10, 9, …, 2\'dir. Her oyuncuya 13 kart dağıtılır; dağıtım, seçim ve oyun saat yönünün tersine döner. En yaygın oynanış dejeneredir: her elde sırası gelen oyuncu eline bakarak o elin ne oynanacağını seçer ve ilk kartı atar. Her oyuncu oyun boyunca toplam 3 ceza ve 2 koz seçer; böylece 12 ceza ve 8 koz, toplam 20 el oynanır. Altı ceza oyununun her biri bütün oyunda en çok iki kez oynanabilir. Birçok masada ilk dört el yalnızca ceza seçilir; bu kural kurulumda kapatılabilir. İlk eli, karo 2\'si elinde olan oyuncu seçer.\nOynanış:\nBir el, her oyuncunun sırayla birer kart attığı dört kartlık oynayıştır; bir oyunda 13 el oynanır. Açılan renge uymak zorunludur. Eli, açılan renkteki en büyük kart alır; koz oyununda en büyük koz eli alır. Eli alan oyuncu sonraki eli açar. Koz oyununda seçen oyuncu koz rengini söyler; rengi olmayan oyuncu elinde koz varsa koz atmak zorundadır. Ceza oyunlarında koz yoktur; rengi olmayan oyuncu elinde ceza kartı varsa onu atmak zorundadır. Kupa almaz ve Rıfkı\'da, daha önce kupa atılmadıysa kupayla el açılamaz; elinde yalnızca kupa kalan oyuncu kupayla açabilir. Ceza kartlarının tamamı ortaya çıkınca el erken biter, kalan kartlar oynanmaz. Koz oyununda bir oyuncu 10 veya daha fazla el alırsa King yapmış olur ve parti o anda biter; o elin puanları sayılmaz, önceki toplamlar geçerli olur ve King yapan tek başına çıkmış sayılır.\nPuanlama:\nCeza oyunları eksi, koz oyunları artı puan getirir. El almazda alınan her el −50, Kupa almazda alınan her kupa −30, Erkek almazda alınan her Papaz ve Vale −60, Kız almazda alınan her Kız −100, Rıfkı\'da kupa Papazını almak −320, Son iki\'de son iki elin her biri −180 puandır. Koz oyununda alınan her el +50 puandır. Bu değerlerle altı cezanın ikişer kez oynanması toplam −5200, sekiz koz eli toplam +5200 eder; dört oyuncunun puanları toplandığında sıfır çıkar. Puan değerleri kurulumdaki Puan ayarlarından değiştirilebilir; toplam dengesi ayarlanan değerlere göre denetlenir.\nOyun ve Maç Bitişi:\nYirmi el oynanınca parti biter ve toplamlar karşılaştırılır. En yüksek toplamı olan oyuncu kazanır; eşitlikte birincilik paylaşılır. Toplamı 0 veya üzerinde olan oyuncular çıkmış, −10 ve altında kalanlar batmış sayılır; arası ne çıkmış ne batmıştır (kurulumda batan sınırı 0\'ın altı olarak da seçilebilir). Bir koz elinde King yapılması partiyi 20 el dolmadan da bitirebilir.';

  @override
  String get guideOkey101 =>
      'Amaç:\n101 Okey, dört kişiyle tekli ya da karşılıklı oturanların eş olduğu eşli biçimde oynanır. Puanlar ceza puanıdır: el sonunda herkes puan yazar, maç sonunda toplamı en düşük olan oyuncu ya da takım kazanır. Amaç, taşlarını masaya açıp elini ilk bitiren olmaktır.\nKurulum ve Dağıtım:\n106 taşla oynanır: kırmızı, sarı, mavi ve siyah renklerde 1\'den 13\'e kadar ikişer taş ve iki sahte okey. Başlayan oyuncu 22, diğerleri 21 taş alır. Ortaya bir taş açık konur; bu göstergedir. Göstergenin aynı renkte bir fazlası okeydir (gösterge 13 ise okey aynı rengin 1\'idir) ve her taşın yerine geçer. Sahte okey joker değildir; okey olan taşın kendisi gibi sayılır. Kalan taşlar ortada kapalı deste olarak durur.\nOynanış:\nSırası gelen oyuncu ortadan taş çeker ya da solundaki oyuncunun attığı taşı alır, sonra bir taş atar. Elini henüz açmamış oyuncu yandan taşı ancak aynı turda elini açacaksa alabilir. Açmak için tek turda, toplamı en az 101 olan seri ve gruplar (aynı renkte ardışık en az üç taş ya da aynı sayının farklı renklerinden en az üç taş) ya da en az 5 çift açılır; ikisi karıştırılmaz. Açan oyuncu sonraki turlarda masadaki perlere taş işleyebilir. Çift açan oyuncu seri açamaz; çiftlere ve perlere sınırlı sayıda taş işleyebilir. Yerdeki okey, yerine geçtiği taş konularak alınabilir. Bütün taşlarını açıp işleyen oyuncu son taşını atarak eli bitirir. Hiç kimse açmamışken tek turda açıp bitirmeye elden bitiş denir.\nPuanlama:\nNormal bitişte bitiren −101 yazar. Son taşı okey atarak, çift açmış olarak ya da elden bitirmek puanı ikiye katlar: bitiren −202 yazar. Çift açıp okey atarak ya da elden okey atarak bitiren −404 yazar. Açmış oyuncu elinde kalan taşların sayı toplamını, çift açmış oyuncu bu toplamın iki katını yazar; bu tutarlar bitiş çarpanıyla (×2 ya da ×4) çarpılır. Hiç açamayan oyuncu normal bitişte 202, çarpanlı bitişlerde 404 ya da 808 yazar. Çift gidip açamayan oyuncu düz 202 yazar (bazı masalarda 404 ve çarpan uygulanır). Elden bitişte bitiren dışındaki herkes 404, okeyli elden bitişte 808 yazar. Açmış oyuncunun elinde kalan her okey ayrıca +101 cezadır. Cezalı masada işlek taş atmak, okey atmak, açtığını geri toplamak ve işlediğin okeyin alınması +101 cezadır. Eşli oyunda bitirenin eşi 0 yazar; elden bitişte eşin de ceza yazması masaya göre değişir.\nOyun ve Maç Bitişi:\nEl, bir oyuncu bitirince ya da ortadaki deste tükenince biter. Deste biterse bitiren olmaz; açanlar kalan taşlarını, açamayanlar 202 yazar. Maç, önceden anlaşılan el sayısı (genellikle 5, 7 veya 11 el) sonunda biter; en düşük toplamlı oyuncu ya da takım kazanır.';

  @override
  String get guideClassicOkey =>
      'Amaç:\nKlasik okey (düz okey), dört kişiyle tekli ya da eşli oynanır. Amaç, elindeki taşların tamamını seri ve gruplara ya da yedi çifte dizip eli ilk bitirmektir. Masaya el açılmaz ve taş işlenmez; herkes taşlarını kendi ıstakasında dizer.\nKurulum ve Dağıtım:\n106 taşla oynanır: kırmızı, sarı, mavi ve siyah renklerde 1\'den 13\'e kadar ikişer taş ve iki sahte okey. Başlayan oyuncu 15, diğerleri 14 taş alır ve başlayan oyuncu taş çekmeden bir taş atarak oyunu açar. Ortaya bir taş açık konur; bu göstergedir. Göstergenin aynı renkte bir fazlası okeydir (gösterge 13 ise okey aynı rengin 1\'idir) ve her taşın yerine geçer. Sahte okey joker değildir; okey olan taşın kendisi gibi sayılır. Kalan taşlar ortada kapalı deste olarak durur.\nOynanış:\nSırası gelen oyuncu ortadan taş çeker ya da solundaki oyuncunun attığı taşı alır, sonra bir taş atar. Geçerli dizilimler şunlardır: aynı renkte ardışık en az üç taş (seri; 12-13-1 geçerlidir, 13-1-2 geçerli değildir) ve aynı sayının farklı renklerinden üç ya da dört taş (grup). Elindeki 14 taşın tamamı bu dizilimlere ayrılıyorsa 15. taşı atarak eli bitirirsin. 14 taş yedi çift (aynı renk ve sayıdan ikişer taş) olarak da dizilebilir; çiftle ve perlerle dizilim karıştırılmaz. Elinde göstergenin aynısı olan oyuncu, ilk turunda bunu gösterirse gösterge yapmış olur.\nPuanlama:\nHerkes genellikle 20 puanla başlar ve puanlar yalnızca düşer; eli bitiren puan kaybetmez. Normal bitişte diğer oyuncular 2 puan kaybeder. Son taş olarak okey atarak bitirmek ya da yedi çiftle bitirmek 4 puan, ikisini birden yapmak 8 puan kaybettirir. Gösterge yapan oyuncu puan kaybetmez, diğer herkes 1 puan kaybeder. Eşli oyunda bitirenin ya da gösterge yapanın eşi puan kaybetmez; kayıp rakip takıma bir kez yazılır (gösterge cezası da takım başına 1 puandır). Renkli okey masasında gösterge kırmızı ya da siyah gelirse o elin bütün düşümleri iki katına çıkar.\nOyun ve Maç Bitişi:\nOrtadaki deste biter ve kimse eli bitiremezse el berabere biter; bitiş puanı yazılmaz, gösterge puanı geçerliliğini korur. Bir oyuncunun puanı sıfıra ya da altına düştüğünde maç biter ve puanı en yüksek olan oyuncu ya da takım kazanır. Sabit el sayısıyla oynanırsa maç o el sayısının sonunda biter ve yine en yüksek puanlı kazanır.';

  @override
  String get guideBatak =>
      'Amaç:\nBatak, 52 kartlık desteyle oynanan, el alma ve söz tutma oyunudur. Kartlar büyükten küçüğe as, papaz, kız, vale, 10, 9, 8, 7, 6, 5, 4, 3, 2 diye sıralanır. İhaleli, eşli ve koz maça dört kişiyle, gömmeli üç kişiyle oynanır. Amaç, söylediğiniz kadar el almak ve maç sonunda en yüksek toplama ulaşmaktır.\nKurulum ve Dağıtım:\nDört kişilik oyunda herkese 13 kart dağıtılır. İhaleli ve eşli batakta oyuncular sırayla, önceki tekliften yüksek bir sayı söyler ya da pas der; pas diyen o dağıtımda bir daha ihaleye giremez. Tekli ihale en az 5, eşli ihale takım adına en az 8, en çok 13 olur; herkes pas derse ilk konuşan tekli oyunda 4, eşli oyunda takımı adına 7 el almak zorundadır. İhaleyi alan kozu seçer ve ilk eli açar. Eşli batakta karşılıklı oturanlar eştir ve eşlerin elleri toplanır. Koz maçada ihale yoktur, koz her zaman maçadır ve herkes 1 ile 13 arasında kaç el alacağını söyler. Gömmelide herkese 16 kart dağıtılır, 4 kart kapalı gömü olarak ortada kalır; ihale 5 ile 16 arasında yapılır, ihaleyi alan gömüyü eline alıp 4 kart gömer, sonra kozu seçer.\nOynanış:\nAçılan rengin kartı elinizde varsa o renkten atmak zorundasınız; yerdeki en büyük kartı geçebiliyorsanız daha büyük kart atmalısınız. Açılan renk elinizde yoksa koz atmak zorundasınız; yerde koz varsa ve daha büyük kozunuz varsa üstüne çıkmalısınız. Ne açılan renk ne koz varsa istediğiniz kartı atabilirsiniz. Koz kırılmadan, yani masaya ilk koz düşmeden kozla el açılamaz; elinizde yalnızca koz kaldıysa açabilirsiniz. Eli, varsa en büyük kozu, yoksa açılan rengin en büyük kartını atan alır ve sonraki eli o açar. Dağıtım 13, gömmelide 16 el sürer.\nPuanlama:\nPuanlama profili oyuna başlamadan seçilir. El kadar profilinde ihaleyi tutan aldığı el kadar, tutamayan ihalesi kadar eksi, diğerleri aldıkları el kadar yazar. On katı profilinde tutan 10 × ihale artı fazla aldığı her el için 1, tutamayan −10 × ihale yazar; diğerleri aldıkları her el için masaya göre 1 ya da 10 puan alır. Birçok masada yandan batma da vardır: ihaleyi almayan ve hiç el alamayan oyuncu, gömmelide 2 elden az alan oyuncu, eşlide toplam hiç el alamayan takım ihale kadar batar. Eşlide takımın puanı iki eşe de yazılır. Koz maçada sözünü tutan 10 × söz artı fazla el başına 1, sözünden az alan −10 × söz yazar; birçok masada sözünden 3 veya daha fazla el almak da batırır.\nOyun ve Maç Bitişi:\nMaç genellikle 11 dağıtım sürer; kısa maçta 7 dağıtım oynanır ya da önceden bir hedef puan belirlenir. Sonunda en yüksek toplama sahip oyuncu, eşlide en yüksek puanlı takım kazanır. Birincilikte eşitlik olursa bir dağıtım daha oynanır.';

  @override
  String get guidePisti =>
      'Amaç:\nPişti, 52 kartlık desteyle iki kişi ya da karşılıklı eşlerle dört kişi oynanan bir kart toplama oyunudur. Amaç, yerdeki yığını toplayarak değerli kartları ve piştileri kazanmak, maç sonunda en yüksek toplama ulaşmaktır. Kartın rengi değil, değeri önemlidir.\nKurulum ve Dağıtım:\nDağıtan, ortasına üçü kapalı, en üstteki açık dört kart koyar. Açılan kart vale çıkarsa desteye geri konur ve yerine yeni kart açılır. Sonra her oyuncuya dörder kart dağıtılır. Herkesin elindeki kartlar bitince desteden yeniden dörder kart dağıtılır; yere yeni kart konmaz. Tekli oyunda bir el altı, eşli oyunda üç dağıtımla tamamlanır. Dağıtıcı her elde değişir.\nOynanış:\nSırası gelen oyuncu elinden bir kartı yığının üstüne atar. Attığı kart, yığının en üstündeki kartla aynı değerdeyse bütün yığını alır. Vale, üstteki kart ne olursa olsun yığını alır; boş masaya atılan vale bir şey almaz ve yeni yığını başlatır. Yığını alamayan kart üstte kalır ve sıra sonraki oyuncuya geçer. Ortadaki üç kapalı kart, yığını ilk alan tarafa gider. Elin sonunda yerde kalan kartları, yığını en son alan taraf alır. Eşli oyunda eşlerin topladığı kartlar ve piştiler birlikte sayılır.\nPuanlama:\nYerde tek kart varken onu aynı değerde bir kartla almak piştidir ve 10 puan değerindedir. Yerdeki tek vale, valeyle alınırsa vale piştisi olur ve 20 puan verir. Tek kartı valeyle almak pişti sayılmaz; yalnızca kartlar toplanır. El bitince her as 1, her vale 1, sinek ikilisi 2, karo onlusu 3 puan eder. En çok kartı toplayan taraf 3 puan alır; kartlar eşitse, tekli oyunda 26-26 ise, bu puanı kimse almaz. Böylece piştiler dışında her elde toplam 16 puan paylaşılır; piştiler bu toplama ayrıca eklenir.\nOyun ve Maç Bitişi:\nMaç genellikle 101 puana oynanır; 51 ya da 151 puan da seçilebilir. Bir elin sonunda hedefe ulaşan ve en yüksek toplama sahip olan taraf maçı kazanır. İki taraf da aynı elde hedefi geçerse toplamı yüksek olan kazanır; toplamlar eşitse bir el daha oynanır.';

  @override
  String get guideTavla =>
      'Amaç:\nTavla iki kişiyle oynanır. Her oyuncu, 15 pulunu tahtada kendi evine doğru ilerletip evine getirmeye ve ardından pullarını tahtadan toplamaya çalışır. Pullarının tamamını ilk toplayan oyunu kazanır; maçta önceden belirlenen puan hedefine ilk ulaşan maçı kazanır.\nKurulum ve Dağıtım:\nTahtada altışar haneli dört bölümden oluşan 24 hane vardır; ortadaki çıkıntı bardır. Her oyuncu haneleri kendi tarafından sayar: 1-6 arası evidir. Pullar kendi tarafından 24. haneye 2, 13. haneye 5, 8. haneye 3 ve 6. haneye 5 pul olarak dizilir; rakip aynısını ters yönde dizer. Uluslararası oyunda herkes bir zar atar, büyük atan iki sayıyı da ilk hamlesinde oynar; eşitlikte yeniden atılır. Geleneksel Türk tavlasında büyük atan, ilk hamlesi için iki zarı yeniden atar.\nOynanış:\nSırası gelen iki zar atar. Her zar ayrı bir hamledir; iki sayı aynı pula ya da iki ayrı pula oynanabilir, ancak aynı pulda ara hane de açık olmalıdır. Pul; boş haneye, kendi pullarının olduğu haneye veya rakibin tek pulunun bulunduğu haneye konabilir. Rakibin iki ya da daha fazla pulu olan hane kapalıdır. Çift zar, gelen sayı dört kez oynanarak kullanılır. Oynanabilen zarlar oynanmak zorundadır: ikisi de oynanabiliyorsa ikisi de oynanır; yalnız biri oynanabiliyorsa o oynanır; ikisinden biri oynanabiliyor ama ikisi birlikte oynanamıyorsa büyük zar oynanır. Hiçbiri oynanamıyorsa sıra geçer. Rakibin tek pulunun üzerine gelen pul onu kırar; kırılan pul bara çıkar. Barda pulu olan oyuncu başka pul oynatmadan önce onu, zar sayısına karşılık gelen haneden rakibin evine sokmalıdır. Toplama, 15 pulun tamamı evdeyken başlar. Zar, aynı numaralı haneden bir pul toplar; o hane boşsa ev içinde kurala uygun hamle yapılır, daha yüksek hanede pul yoksa en yüksek dolu haneden pul toplanır. Toplarken pulu kırılan oyuncu, o pul evine dönmeden toplamaya devam edemez.\nPuanlama:\nKaybeden en az bir pul toplamışsa normal oyun 1 puandır. Hiç pul toplayamamışsa mars olur ve 2 puan yazılır. Hiç pul toplayamadığı gibi barda ya da kazananın evinde pulu kalmışsa katmerli mars olur ve 3 puan yazılır. Katlama küpü oyunun değerini gösterir ve başlangıçta 1\'dedir. Sırası gelen oyuncu zar atmadan önce katlama teklif edebilir. Rakip pas derse oyunu katlamadan önceki değerle kaybeder; kabul ederse oyun iki kat değerle sürer ve küp kabul edene geçer. Sonraki katlamayı yalnız küpü elinde tutan teklif edebilir; küp 2, 4, 8, 16, 32 ve 64 değerlerini alabilir. Kazanılan puan, oyun türünün değeriyle küp değerinin çarpımıdır. Geleneksel Türk tavlasında küp, katmerli mars ve Crawford yoktur; bir oyun en fazla 2 puan eder. Uygulamada yeni oyun varsayılanı gelenekseldir; küplü modern biçim kurulumda seçilir.\nOyun ve Maç Bitişi:\nBir oyuncu 15. pulunu topladığında ya da rakibi katlamaya pas dediğinde oyun biter ve kazanan puanını alır. Maç genellikle 3, 5, 7, 11 veya daha yüksek tek sayılı bir hedefe oynanır; hedefe ulaşan ya da hedefi aşan maçı kazanır, aşan puan sonraki maça taşınmaz. Crawford kuralında, bir oyuncu ilk kez hedefin bir puan gerisine ulaştığında sonraki tek oyun küpsüz oynanır; ardından küp geri döner. İki oyuncu da hedefin bir puan gerisindeyse küp etkisizdir, çünkü oyunu kazanan maçı da kazanır.';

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
  String get backupExport => 'Dışa Aktar';

  @override
  String get backupImport => 'İçe Aktar';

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
  String get backupTooLarge => 'Dosya çok büyük (en fazla 10 MB).';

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
  String get backupImportConfirm =>
      'Mevcut veriler silinip yedek yüklenecek. Emin misiniz?';

  @override
  String get settingsFeedback => 'Öneri ve Şikayetler';

  @override
  String get settingsPrivacy => 'Gizlilik Politikası';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String versionLabel(Object version) {
    return 'Sürüm $version';
  }

  @override
  String get privacyOpenFailed => 'Bağlantı açılamadı.';

  @override
  String get feedbackTitle => 'Öneri ve Şikayetler';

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
  String get feedbackMessageRequired => 'Mesaj yazın';

  @override
  String get feedbackSend => 'Gönder';

  @override
  String get feedbackSuccess => 'Teşekkürler!';

  @override
  String get feedbackSuccessDesc => 'Geri bildirimin gönderildi.';

  @override
  String get feedbackError =>
      'Mesaj gönderilemedi. Bağlantınızı kontrol edip tekrar deneyin.';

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
  String homeFooter(String arg1) {
    return 'Çetele · Skor Defteri v$arg1';
  }

  @override
  String playersRegistered(int arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 oyuncu kayıtlı',
      one: '$arg1 oyuncu kayıtlı',
    );
    return '$_temp0';
  }

  @override
  String get playersSearchHint => 'Oyuncu ara';

  @override
  String get shareColumnPlayer => 'OYUNCU';

  @override
  String get shareColumnScore => 'PUAN';

  @override
  String shareWinnerFormat(String arg1) {
    return 'Kazanan: $arg1';
  }

  @override
  String get shareFooter => 'Çetele · Skor Defteri';

  @override
  String get shareChooserTitle => 'Skoru paylaş';

  @override
  String get appName => 'Çetele - Tally Night';

  @override
  String get loadingContentDescription => 'Çetele yükleniyor';

  @override
  String get homeNewGame => 'Yeni Oyun';

  @override
  String get homeContinueGame => 'Devam Et';

  @override
  String homeOtherActiveGames(int arg1) {
    return 'Diğer devam eden oyunlar ($arg1)';
  }

  @override
  String get homeExpandOtherGames => 'Diğer oyunları göster';

  @override
  String get homeCollapseOtherGames => 'Diğer oyunları gizle';

  @override
  String get homePlayers => 'Oyuncular';

  @override
  String get homeHistory => 'Oyun Geçmişi';

  @override
  String get homeStatistics => 'İstatistikler';

  @override
  String get homeSettings => 'Ayarlar';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonCancel => 'Vazgeç';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonAdd => 'Ekle';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonEdit => 'Düzenle';

  @override
  String get commonOk => 'Tamam';

  @override
  String get playersTitle => 'Oyuncular';

  @override
  String get playersAdd => 'Oyuncu Ekle';

  @override
  String get playersEditTitle => 'Oyuncuyu Düzenle';

  @override
  String get playersEmptyTitle => 'Henüz oyuncu yok';

  @override
  String get playersEmptySub => 'İlk oyuncuyu ekleyerek başlayın.';

  @override
  String get playersNoResultTitle => 'Sonuç bulunamadı';

  @override
  String get playersNoResultSub => 'Aramanıza uygun oyuncu yok.';

  @override
  String get fieldFirstName => 'Ad';

  @override
  String get fieldLastName => 'Soyad (isteğe bağlı)';

  @override
  String get playerNameRequired => 'Ad zorunludur';

  @override
  String get playerDuplicate => 'Bu oyuncu zaten kayıtlı';

  @override
  String playerDeleteTitle(String arg1) {
    return '$arg1 kaldırılsın mı?';
  }

  @override
  String get playerDeleteConfirm =>
      'Oyuncu listeden kaldırılacak; geçmiş oyunları ve istatistikleri korunacak. Aynı isimle yeni oyuncu ekleyebilirsiniz.';

  @override
  String get playerRemoveAction => 'Kaldır';

  @override
  String get gamesTitle => 'Yeni Oyun';

  @override
  String get gamesSubtitle => 'Oynamak istediğiniz oyunu seçin';

  @override
  String get gamesComingSoon => 'Çok Yakında';

  @override
  String get gamesComingSoonMsg => 'Bu oyun çok yakında geliyor.';

  @override
  String get gameKut => 'Küt';

  @override
  String get gameKutSub => 'Seriler ve görevler ile puan takibi';

  @override
  String get gameKing => 'King';

  @override
  String get gameKingSub => 'Cezalar ve kozlar · 20 oyun';

  @override
  String get game101 => '101 Okey';

  @override
  String get game101Sub => 'Tekli ve eşli · cezalar ve biter';

  @override
  String get gameOkey => 'Klasik Okey';

  @override
  String get gameOkeySub => 'Sabit el veya puandan düşme';

  @override
  String get gameBatak => 'Batak';

  @override
  String get gameBatakSub => 'İhaleli, eşli ve koz maça';

  @override
  String get gamePisti => 'Pişti';

  @override
  String get gamePistiSub => 'Pişti ve kart puanlarıyla hedefe';

  @override
  String get gameTavla => 'Tavla';

  @override
  String get gameTavlaSub => 'Mars ve katlama küpü ile maç takibi';

  @override
  String get gameCustom => 'Özel Oyun';

  @override
  String get gameCustomSub => 'Kendi skor tablonu kur';

  @override
  String get historyTitle => 'Oyun Geçmişi';

  @override
  String get historyEmptyTitle => 'Henüz tamamlanmış oyun yok';

  @override
  String get historyEmptySub => 'Oynanan oyunlar burada listelenecek.';

  @override
  String get statisticsTitle => 'İstatistikler';

  @override
  String get statisticsEmptyTitle => 'Henüz istatistik yok';

  @override
  String get statisticsEmptySub =>
      'Oyunlar oynandıkça istatistikler burada oluşacak.';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSoundSub => 'Skor ve ceza sesleri';

  @override
  String get settingsVibrationSub => 'Dokunmatik geri bildirim';

  @override
  String get settingsKeepScreen => 'Ekranı Açık Tut';

  @override
  String get settingsKeepScreenSub => 'Oyun sırasında ekran kararmaz';

  @override
  String settingsVersion(String arg1) {
    return 'Sürüm $arg1';
  }

  @override
  String get homeContinueTitle => 'Devam Eden Oyun';

  @override
  String get homeContinueSub => 'Yarım kalan Küt oyununa devam et';

  @override
  String kutSeriesFormat(int arg1) {
    return 'Seri $arg1';
  }

  @override
  String get kutDetails => 'Detaylar';

  @override
  String get kutSelectPlayersTitle => 'Oyuncu Seç';

  @override
  String kutMinPlayers(int arg1) {
    return 'Oynamak için en az 2 oyuncu seçin ($arg1 seçildi)';
  }

  @override
  String get kutSetupTitle => 'Küt Kurulumu';

  @override
  String get kutSetupSeries => 'Oyun Serisi';

  @override
  String get kutSetupMode => 'Oyun Modu';

  @override
  String get kutModeSelectable => 'Seçmeli';

  @override
  String get kutModeSelectableSub => 'Her turda konuşmacı görevi seçer';

  @override
  String get kutModeSequential => 'Sıralı';

  @override
  String get kutModeSequentialSub => 'Görevler serinin sırasıyla oynanır';

  @override
  String kutSeriesDetailsTitle(String arg1, String arg2) {
    return 'Seri Detayı — $arg1 ($arg2)';
  }

  @override
  String get kutSeriesDetailsNote =>
      'Toplam oyun sayısına Elden Oyun Bitişi dahildir. Elden Oyun Bitişi her zaman son oyundur.';

  @override
  String get kutSeatOrderTitle => 'Masa Sırası';

  @override
  String get kutSeatOrderSub =>
      'Oyuncuları yukarı/aşağı oklarla sıralayın veya rastgele dağıtın.';

  @override
  String get kutFirstSpeakerTitle => 'İlk Konuşmacı';

  @override
  String get kutFirstSpeakerSub => 'Oyuna başlayacak oyuncuyu seçin.';

  @override
  String get kutReadyTitle => 'Oyun Hazır';

  @override
  String get kutReadySeries => 'Seri';

  @override
  String get kutReadyMode => 'Mod';

  @override
  String kutReadyPlayers(int arg1) {
    return 'Oyuncular ($arg1)';
  }

  @override
  String get kutReadyFirstSpeaker => 'İlk konuşmacı';

  @override
  String get kutOn => 'Açık';

  @override
  String get kutOff => 'Kapalı';

  @override
  String get kutMoveUp => 'Yukarı taşı';

  @override
  String get kutMoveDown => 'Aşağı taşı';

  @override
  String get kutStartGame => 'Oyunu Başlat';

  @override
  String get kutContinue => 'Devam Et';

  @override
  String kutRoundFormat(int arg1, int arg2) {
    return 'Oyun $arg1 / $arg2';
  }

  @override
  String get kutTaskTitle => 'Görev';

  @override
  String get kutTaskNotSelected => 'Görev seçilmedi';

  @override
  String get kutTaskSelectFirst => 'Önce oynanacak görevi seçin.';

  @override
  String get kutSpeaker => 'Konuşmacı';

  @override
  String get kutLeader => 'Lider';

  @override
  String get kutSelectTask => 'Görev Seç';

  @override
  String get kutEnterScores => 'Skor Gir';

  @override
  String get kutAddPenalty => 'Ceza Ekle';

  @override
  String get kutAddPenaltyTo => 'Ceza kime?';

  @override
  String get kutPenaltyIsler => 'İşler Atma';

  @override
  String kutPenaltyPointsFormat(int arg1) {
    return '$arg1 puan';
  }

  @override
  String kutPenaltyChipFormat(int arg1) {
    return 'Ceza: $arg1';
  }

  @override
  String get kutTaskSelectionTitle => 'Görev Seçimi';

  @override
  String kutTaskSelectionSub(String arg1) {
    return '$arg1 görev seçecek';
  }

  @override
  String get kutSpecialGames => 'Özel Oyunlar';

  @override
  String get kutLockedFinal => 'Her zaman son oyundur';

  @override
  String get kutScoreEntryTitle => 'Puan Girişi';

  @override
  String get kutScoreEntrySub =>
      'Bitiren oyuncuya 0 yazın. Kalan kart puanlarını herkes kendi sayar, toplamı girin.';

  @override
  String get kutFinishedQuick => 'Bitti';

  @override
  String get kutScoreEntryError => 'Tüm oyuncular için geçerli puan girin.';

  @override
  String get kutResultTitle => 'Tur Sonucu';

  @override
  String get kutTotalPoints => 'Toplam';

  @override
  String get kutFinishGame => 'Oyunu Bitir';

  @override
  String get kutWinnerTitle => 'Kazanan';

  @override
  String get kutTieTitle => 'Beraberlik';

  @override
  String get kutFinalRanking => 'Final Sıralaması';

  @override
  String get kutHome => 'Ana Sayfa';

  @override
  String get kutRematch => 'Aynı Kadro ile Yeni Oyun';

  @override
  String get kutExitGame => 'Çıkış';

  @override
  String get kutTaskOneTripleSet => '1 Üçlü Küt';

  @override
  String get kutTaskOneTripleRun => '1 Üçlü Seri';

  @override
  String get kutTaskOneTripleSetOneTripleRun => '1 Üçlü Küt + 1 Üçlü Seri';

  @override
  String get kutTaskTwoTripleSets => '2 Üçlü Küt';

  @override
  String get kutTaskTwoTripleRuns => '2 Üçlü Seri';

  @override
  String get kutTaskTwoTripleSetsOneTripleRun => '2 Üçlü Küt + 1 Üçlü Seri';

  @override
  String get kutTaskTwoTripleRunsOneTripleSet => '2 Üçlü Seri + 1 Üçlü Küt';

  @override
  String get kutTaskTwoTripleRunsTwoTripleSets => '2 Üçlü Seri + 2 Üçlü Küt';

  @override
  String get kutTaskThreeTripleSets => '3 Üçlü Küt';

  @override
  String get kutTaskThreeTripleRuns => '3 Üçlü Seri';

  @override
  String get kutTaskThreeTripleSetsOneTripleRun => '3 Üçlü Küt + 1 Üçlü Seri';

  @override
  String get kutTaskThreeTripleRunsOneTripleSet => '3 Üçlü Seri + 1 Üçlü Küt';

  @override
  String get kutTaskFourTripleSets => '4 Üçlü Küt';

  @override
  String get kutTaskFourTripleRuns => '4 Üçlü Seri';

  @override
  String get kutTaskOneFourSet => '1 Dörtlü Küt';

  @override
  String get kutTaskOneFourRun => '1 Dörtlü Seri';

  @override
  String get kutTaskOneFourSetOneFourRun => '1 Dörtlü Küt + 1 Dörtlü Seri';

  @override
  String get kutTaskOneFourSetOneTripleRun => '1 Dörtlü Küt + 1 Üçlü Seri';

  @override
  String get kutTaskOneFourRunOneTripleSet => '1 Dörtlü Seri + 1 Üçlü Küt';

  @override
  String get kutTaskTwoFourSets => '2 Dörtlü Küt';

  @override
  String get kutTaskTwoFourRuns => '2 Dörtlü Seri';

  @override
  String get kutTaskTwoFourSetsOneFourRun => '2 Dörtlü Küt + 1 Dörtlü Seri';

  @override
  String get kutTaskTwoFourRunsOneFourSet => '2 Dörtlü Seri + 1 Dörtlü Küt';

  @override
  String get kutTaskThreeFourSets => '3 Dörtlü Küt';

  @override
  String get kutTaskThreeFourRuns => '3 Dörtlü Seri';

  @override
  String get kutTaskOneFiveRun => '1 Beşli Seri';

  @override
  String get kutTaskTwoFiveRuns => '2 Beşli Seri';

  @override
  String get kutTaskOneSixRun => '1 Altılı Seri';

  @override
  String get kutTaskTwoSixRuns => '2 Altılı Seri';

  @override
  String get kutTaskOneSevenRun => '1 Yedili Seri';

  @override
  String get kutTaskOneEightRun => '1 Sekizli Seri';

  @override
  String get kutTaskOneFiveRunOneFourSet => '1 Beşli Seri + 1 Dörtlü Küt';

  @override
  String get kutTaskOneSixRunOneFourSet => '1 Altılı Seri + 1 Dörtlü Küt';

  @override
  String get kutTaskOneSevenRunOneTripleSet => '1 Yedili Seri + 1 Üçlü Küt';

  @override
  String get kutTaskOneEightRunOneTripleSet => '1 Sekizli Seri + 1 Üçlü Küt';

  @override
  String get kutTaskThreePairs => '3 Çift';

  @override
  String get kutTaskFourPairs => '4 Çift';

  @override
  String get kutTaskFivePairs => '5 Çift';

  @override
  String get kutTaskSixPairs => '6 Çift';

  @override
  String get kutTaskSevenPairs => '7 Çift';

  @override
  String get kutTaskThreePairsOneTripleSet => '3 Çift + 1 Üçlü Küt';

  @override
  String get kutTaskThreePairsOneTripleRun => '3 Çift + 1 Üçlü Seri';

  @override
  String get kutTaskThreePairsOneFourSet => '3 Çift + 1 Dörtlü Küt';

  @override
  String get kutTaskThreePairsOneFourRun => '3 Çift + 1 Dörtlü Seri';

  @override
  String get kutTaskThreePairsOneFiveRun => '3 Çift + 1 Beşli Seri';

  @override
  String get kutTaskFourPairsOneTripleSet => '4 Çift + 1 Üçlü Küt';

  @override
  String get kutTaskFourPairsOneTripleRun => '4 Çift + 1 Üçlü Seri';

  @override
  String get kutTaskFourPairsOneFourSet => '4 Çift + 1 Dörtlü Küt';

  @override
  String get kutTaskFourPairsOneFourRun => '4 Çift + 1 Dörtlü Seri';

  @override
  String get kutTaskArabitis => 'Arabitiş';

  @override
  String get kutTaskFinalRound => 'Elden Oyun Bitişi';

  @override
  String get kutCustomSeriesTitle => 'Özel Serilerim';

  @override
  String get kutCustomEmpty =>
      'Henüz özel seri yok. Kendi görev setini oluşturup kaydedebilirsin.';

  @override
  String get kutCustomCreateButton => 'Yeni Özel Seri';

  @override
  String get kutCustomCreateTitle => 'Özel Seri Oluştur';

  @override
  String get kutCustomNameHint => 'Set adı';

  @override
  String get kutCustomNameRequired => 'Set adı zorunludur';

  @override
  String get kutCustomTasksHint =>
      'Görevlere dokunarak sırayla ekle. Eklenen görevi listeden çıkarabilirsin.';

  @override
  String get kutCustomSelectedTasks => 'Seçilen Görevler';

  @override
  String get kutCustomNoTasks => 'Henüz görev eklenmedi';

  @override
  String kutCustomSelectedCount(int arg1) {
    return '$arg1 görev seçildi';
  }

  @override
  String get kutCustomSaved => 'Özel seri kaydedildi';

  @override
  String kutCustomDeleteTitle(String arg1) {
    return '$arg1 silinsin mi?';
  }

  @override
  String get kutCustomDeleteConfirm => 'Bu özel seri kalıcı olarak silinecek.';

  @override
  String get kutCustomBadge => 'Özel';

  @override
  String genericHandFormat(int arg1) {
    return 'El $arg1';
  }

  @override
  String genericHandOfFormat(int arg1, int arg2) {
    return 'El $arg1 / $arg2';
  }

  @override
  String get genericNextHand => 'Sonraki El';

  @override
  String get genericTeamA => 'Takım 1';

  @override
  String get genericTeamB => 'Takım 2';

  @override
  String get genericModeSingle => 'Tekli';

  @override
  String get genericModeTeams => 'Eşli';

  @override
  String get genericEndTitle => 'Bitiş Şekli';

  @override
  String get genericEndTarget => 'Hedef Puan';

  @override
  String get genericEndHands => 'Sabit El Sayısı';

  @override
  String genericPlayersNeeded(int arg1, int arg2, int arg3) {
    return 'En az $arg1, en fazla $arg2 oyuncu seçin ($arg3 seçildi)';
  }

  @override
  String genericExactPlayersNeeded(int arg1, int arg2) {
    return 'Tam $arg1 oyuncu seçin ($arg2 seçildi)';
  }

  @override
  String genericPlayersNeededOptions(String arg1, int arg2) {
    return '$arg1 oyuncu seçin ($arg2 seçildi)';
  }

  @override
  String get kingThresholdTitle => 'King yaptı eşiği (el)';

  @override
  String get kingSectionEl => 'El Almaz';

  @override
  String get kingSectionKupa => 'Kupa Almaz';

  @override
  String get kingSectionErkek => 'Erkek Almaz';

  @override
  String get kingSectionKiz => 'Kız Almaz';

  @override
  String get kingSectionRifki => 'Rıfkı';

  @override
  String get kingSectionSoniki => 'Son İki';

  @override
  String get kingSectionKoz => 'Koz';

  @override
  String kingTakerFormat(String arg1) {
    return 'Konuşan: $arg1';
  }

  @override
  String kingCountsExpected(int arg1, int arg2) {
    return 'Toplam $arg1 olmalı (girilen: $arg2)';
  }

  @override
  String get kingRifkiSelect => 'Rıfkı\'yı alan oyuncu';

  @override
  String get kingSoniki12 => '12. eli alan';

  @override
  String get kingSoniki13 => '13. eli alan';

  @override
  String kingUnitPointsFormat(int arg1) {
    return 'Birim: $arg1 puan';
  }

  @override
  String kingRightsFormat(String arg1, int arg2) {
    return '$arg1 — kalan koz hakkı: $arg2/2';
  }

  @override
  String get kingMadeBanner => 'King yaptı! Oyun sona erdi.';

  @override
  String get kingSumZeroOk => 'Toplam puanlar dengede (0)';

  @override
  String get kingSumZeroWarn => 'Toplam puanlar dengede değil';

  @override
  String get okey101HandsTitle => 'Oynanacak El Sayısı';

  @override
  String get okey101LossLast1 => 'En yüksek puanlı son 1 kişi kaybeder';

  @override
  String get okey101LossLast2 => 'En yüksek puanlı son 2 kişi kaybeder';

  @override
  String get okey101QuickFinished => 'Biter (−101)';

  @override
  String get okey101QuickCannotOpen => 'Açamadı (202)';

  @override
  String get okey101QuickCannotDouble => 'Çift Açamadı (202)';

  @override
  String get okey101FinishTypeTitle => 'Bitiş Şekli';

  @override
  String get okey101FinishNormal => 'Normal bitiş';

  @override
  String get okey101FinishOkey => 'Okeyle bitiş';

  @override
  String get okey101FinishPairs => 'Çiftle bitiş';

  @override
  String get okey101FinishPairsOkey => 'Çift + okeyle bitiş';

  @override
  String get okey101FinishElden => 'Elden (kafa) bitiş';

  @override
  String get okey101FinishEldenOkey => 'Elden + okeyle bitiş';

  @override
  String get okey101StatusOpen => 'Açtı';

  @override
  String get okey101StatusPairs => 'Çift açtı';

  @override
  String get okey101StatusNotopen => 'Açamadı';

  @override
  String get okey101RemainingLabel =>
      'Kalan taş toplamı (elde okey kaldıysa sayısı dahil)';

  @override
  String get okey101JokerLeft => 'Elde kalan okey sayısı';

  @override
  String get okey101NoFinisher => 'Bitiren yok (taşlar bitti)';

  @override
  String get okeyClassicFinishPairs => 'Çifte bitiş';

  @override
  String get okeyClassicFinishPairsOkey => 'Çift + okey bitişi';

  @override
  String get okeyEndFixed => 'Sabit El';

  @override
  String get okeyEndRace => 'Puandan Düşme';

  @override
  String get okeyFixedHandsTitle => 'El Sayısı';

  @override
  String get okeyStartPointsTitle => 'Başlangıç Puanı';

  @override
  String get okeyDropProfileTitle => 'El Düşme Sistemi';

  @override
  String get okeyDrop12 => '1 / 2';

  @override
  String get okeyDrop24 => '2 / 4';

  @override
  String get okeyIndicatorTitle => 'Gösterge (gösteren 0, diğerleri −1)';

  @override
  String get okeyIndicatorSelect => 'Gösterge kimde?';

  @override
  String get okeyFinisherTitle => 'Oyunu bitiren';

  @override
  String get okeyNoFinisher => 'Bitiren yok';

  @override
  String get okeyFinishNormal => 'Normal bitiş';

  @override
  String get okeyFinishOkey => 'Okeyle bitiş';

  @override
  String okeyRemainingPoints(int arg1) {
    return 'Kalan: $arg1';
  }

  @override
  String get batakModeAuction => 'İhaleli (Tekli)';

  @override
  String get batakModeTeams => 'Eşli';

  @override
  String get batakModeKozMaca => 'Koz Maça';

  @override
  String get batakModeGommeli => 'Gömmeli (3 kişi)';

  @override
  String get batakProfileTitle => 'İhale Puanlama';

  @override
  String get batakProfileEl => 'Aldığı el kadar';

  @override
  String get batakProfileX10 => '10 katı';

  @override
  String get batakZeroPenaltyTitle => 'Yandan Batma (0 el cezası)';

  @override
  String get batakBidderTitle => 'İhaleyi alan (Kozcu)';

  @override
  String get batakBidTitle => 'İhale değeri';

  @override
  String get batakTrumpTitle => 'Koz';

  @override
  String get batakHandsTitle => 'Alınan eller';

  @override
  String get batakMade => 'İhale tuttu';

  @override
  String get batakFailed => 'İhale battı';

  @override
  String get batakPreviewTitle => 'El puanı önizleme';

  @override
  String get pistiTargetTitle => 'Hedef';

  @override
  String get pistiSingleHand => 'Tek El';

  @override
  String get pistiVale => 'Vale piştisi';

  @override
  String get pistiAces => 'As sayısı';

  @override
  String get pistiJacks => 'Vale sayısı';

  @override
  String get pistiSinek2 => 'Sinek 2 bende';

  @override
  String get pistiKaro10 => 'Karo 10 bende';

  @override
  String get pistiMostCards => 'En çok kart bende';

  @override
  String pistiSideScoreFormat(int arg1) {
    return 'El puanı: $arg1';
  }

  @override
  String get tavlaWinnerTitle => 'Kazanan';

  @override
  String get tavlaTypeNormal => 'Normal oyun';

  @override
  String get tavlaTypeMars => 'Mars';

  @override
  String get tavlaTypeKatmerli => 'Katmerli mars';

  @override
  String get tavlaCubeTitle => 'Katlama küpü';

  @override
  String get tavlaCubeOn => 'Küp açık';

  @override
  String get tavlaKatmerliTitle => 'Katmerli mars';

  @override
  String get tavlaPresetTitle => 'Oyun biçimi';

  @override
  String get tavlaPresetTraditional => 'Geleneksel';

  @override
  String get tavlaPresetModern => 'Modern';

  @override
  String get tavlaPresetCustom => 'Özel';

  @override
  String get tavlaPresetHint =>
      'Geleneksel: küp, katmerli mars ve Crawford yok (oyun 1, mars 2). Modern: üçü de açık. Aşağıdaki seçeneklerle ev kuralı karışımı yapabilirsiniz.';

  @override
  String get tavlaTypeDrop => 'Pas (katlamaya pas)';

  @override
  String get tavlaDropHint =>
      'Pas veren, katlamadan önceki küp değeriyle normal oyun kaybeder. Kazanan olarak katlayanı seçin.';

  @override
  String get tavlaDropCubeTitle => 'Katlamadan önceki küp değeri';

  @override
  String get tavlaDeadCubeNote =>
      'Ölü küp eli: iki taraf da maç puanında, katlama küpü kullanılamaz.';

  @override
  String get pistiPointsTitle => 'Pişti puanı';

  @override
  String get pistiValePointsTitle => 'Vale piştisi puanı';

  @override
  String get pistiAcePointsTitle => 'As puanı';

  @override
  String get pistiJackPointsTitle => 'Vale puanı';

  @override
  String get pistiSinek2PointsTitle => 'Sinek 2 puanı';

  @override
  String get pistiKaro10PointsTitle => 'Karo 10 puanı';

  @override
  String get pistiMostCardsPointsTitle => 'En çok kart puanı';

  @override
  String get tavlaNormalPointsTitle => 'Normal oyun puanı';

  @override
  String get tavlaMarsPointsTitle => 'Mars puanı';

  @override
  String get tavlaKatmerliPointsTitle => 'Katmerli mars puanı';

  @override
  String get tavlaKatmerliOn => 'Katmerli mars açık';

  @override
  String tavlaPointsFormat(int arg1) {
    return '+$arg1 puan';
  }

  @override
  String get customGamesTitle => 'Özel Oyunlarım';

  @override
  String get customGameCreateTitle => 'Özel Oyun Oluştur';

  @override
  String get customGameNameHint => 'Oyun adı';

  @override
  String get customGameNameRequired => 'Oyun adı zorunludur';

  @override
  String get customGameEmpty =>
      'Henüz özel oyunun yok. Kendi skor tablonu kurup kaydedebilirsin.';

  @override
  String get customGameCreateButton => 'Yeni Özel Oyun';

  @override
  String get customGameMinPlayers => 'En az oyuncu';

  @override
  String get customGameMaxPlayers => 'En fazla oyuncu';

  @override
  String get customGameWinnerHigh => 'Kazanan: En yüksek puan';

  @override
  String get customGameWinnerLow => 'Kazanan: En düşük puan';

  @override
  String get customGameStartPoints => 'Başlangıç puanı';

  @override
  String get customGameQuickTitle => 'Hızlı puan tuşları';

  @override
  String get customGamePenaltiesTitle => 'El içi ceza tuşları';

  @override
  String get customGameQuickHint => 'Etiket ve değer';

  @override
  String get customGameDeleteConfirm => 'Bu özel oyun kalıcı olarak silinecek.';

  @override
  String customGamePlayersRangeFormat(int arg1, int arg2) {
    return '$arg1–$arg2 oyuncu';
  }

  @override
  String get customGameBadge => 'Özel Oyun';

  @override
  String get historyFilterAll => 'Tümü';

  @override
  String get historyNoRounds => 'Tur kaydı yok';

  @override
  String get statsPlayersTitle => 'Oyuncu İstatistikleri';

  @override
  String statsPlayedFormat(int arg1) {
    return 'Oynanan: $arg1';
  }

  @override
  String statsWinsFormat(int arg1) {
    return 'Galibiyet: $arg1';
  }

  @override
  String statsAvgFormat(String arg1) {
    return 'Ort. puan: $arg1';
  }

  @override
  String statsMinmaxFormat(int arg1, int arg2) {
    return 'En iyi: $arg1 · En kötü: $arg2';
  }

  @override
  String get statsEmptySub =>
      'Oyunlar bitirildikçe istatistikler burada görünecek.';

  @override
  String get genericSetupTitle => 'Kurulum';

  @override
  String get genericStartGame => 'Oyunu Başlat';

  @override
  String get genericSaveHand => 'Eli Kaydet';

  @override
  String get genericFinishNow => 'Oyunu Bitir';

  @override
  String get genericTotalsTitle => 'Toplam Puanlar';

  @override
  String get genericModeTitle => 'Mod';

  @override
  String get genericNone => 'Yok';

  @override
  String get genericRematch => 'Rövanş';

  @override
  String get genericHomeButton => 'Ana Sayfa';

  @override
  String get genericGameNotFound => 'Devam eden oyun bulunamadı.';

  @override
  String get genericLoadError => 'Oyun yüklenemedi. Yeniden deneyin.';

  @override
  String get genericRetry => 'Yeniden Dene';

  @override
  String get genericResumeTitle => 'Devam Eden Oyun';

  @override
  String get genericPenaltyTitle => 'El İçi Cezalar';

  @override
  String get genericSelectWinnerTitle => 'Kazananı Seç';

  @override
  String get genericHandSaved => 'El kaydedildi';

  @override
  String get customGameQuickValueHint => 'Değer (+50 / -10)';

  @override
  String get customGameEndNone => 'Serbest (bitiş yok)';

  @override
  String get customGameAddRow => 'Satır Ekle';

  @override
  String historyWinnersFormat(String arg1) {
    return 'Kazanan: $arg1';
  }

  @override
  String get settingsFeedbackSub => 'Görüş ve önerilerinizi bize iletin';

  @override
  String get settingsPrivacySub => 'Verilerinizin nasıl işlendiğini okuyun';

  @override
  String get feedbackSubtitle => 'Mesajınızı yazın ve gönder\'e dokunun.';

  @override
  String get feedbackNameHint => 'Adınız (isteğe bağlı)';

  @override
  String get feedbackMessageHint => 'Mesajınız';

  @override
  String get feedbackNoMailApp => 'Cihazda e-posta uygulaması bulunamadı';

  @override
  String get homeActiveGames => 'Devam Eden Oyunlar';

  @override
  String get activeDeleteTitle => 'Oyun silinsin mi?';

  @override
  String get activeDeleteConfirm => 'Bu yarım oyun kalıcı olarak silinecek.';

  @override
  String get feedbackSending => 'Gönderiliyor…';

  @override
  String get feedbackSentTitle => 'Mesajınız alındı';

  @override
  String get feedbackSentSub => 'Geri bildiriminiz için teşekkürler.';

  @override
  String get feedbackSendViaEmail => 'E-posta ile gönder';

  @override
  String get feedbackRetry => 'Tekrar dene';

  @override
  String get feedbackPrivacyNote =>
      'Gizlilik: Gönder\'e dokunduğunuzda adınız (yazdıysanız), mesajınız ve cihaz bilgisi (uygulama sürümü, platform sürümü, cihaz modeli, dil) bize iletilir. Oyun verileriniz cihazınızda kalır, gönderilmez.';

  @override
  String get commonUndo => 'Geri Al';

  @override
  String get genericUndoSavedHand => 'Son Eli Geri Al';

  @override
  String get undoConfirmMessage => 'Son kaydedilen el silinecek. Emin misiniz?';

  @override
  String genericLeaderGapFormat(String arg1, String arg2) {
    return 'Lider: $arg1 · Fark: $arg2';
  }

  @override
  String genericDealerFormat(String arg1) {
    return 'Dağıtan: $arg1';
  }

  @override
  String get shareScoreTitle => 'Skoru Paylaş';

  @override
  String get kingModeTitle => 'King Modu';

  @override
  String get kingModeFixed => 'Sabit Sıra';

  @override
  String get kingModeChoice => 'Seçimli';

  @override
  String get kingMadeRuleTitle => 'King Yaptı Kuralı';

  @override
  String get kingOut => 'Çıktı';

  @override
  String get kingIn => 'Batan';

  @override
  String get kingChooseSection => 'Bölüm Seç';

  @override
  String kingSelectorFormat(String arg1) {
    return 'Seçen: $arg1';
  }

  @override
  String get kingTrumpTitle => 'Koz Rengi';

  @override
  String get kingFirstFourTitle => 'İlk 4 el yalnızca ceza';

  @override
  String get kingBatanTitle => 'Batan sınırı';

  @override
  String get kingBatanMinus10 => '−10 ve altı';

  @override
  String get kingBatanBelowZero => '0\'ın altı';

  @override
  String get kingBetween => 'Arada kaldı';

  @override
  String kingSectionPlayedFormat(String arg1, int arg2) {
    return '$arg1 ($arg2/2)';
  }

  @override
  String get kingCountsMismatchTitle => 'Toplam uyuşmuyor';

  @override
  String get kingSaveAnyway => 'Yine de kaydet';

  @override
  String kingSumOkFormat(int arg1) {
    return 'Toplam puanlar beklenenle uyumlu ($arg1)';
  }

  @override
  String kingSumWarnFormat(int arg1, int arg2) {
    return 'Toplam puanlar beklenenle uyuşmuyor (beklenen: $arg1, toplam: $arg2)';
  }

  @override
  String get kingElPointsTitle => 'El Almaz (el başına)';

  @override
  String get kingKupaPointsTitle => 'Kupa Almaz (kupa başına)';

  @override
  String get kingErkekPointsTitle => 'Erkek Almaz (kart başına)';

  @override
  String get kingKizPointsTitle => 'Kız Almaz (kız başına)';

  @override
  String get kingRifkiPointsTitle => 'Rıfkı (alan oyuncu)';

  @override
  String get kingSonikiPointsTitle => 'Son İki (el başına)';

  @override
  String get kingKozPointsTitle => 'Koz (el başına)';

  @override
  String batakZeroFixed(int arg1) {
    return 'Sabit (−$arg1)';
  }

  @override
  String get batakZeroBid => 'İhale Kadar';

  @override
  String get batakKozSozTitle => 'Koz Maça Sözü';

  @override
  String get batakKozSozOn => 'Sözlü';

  @override
  String get batakKozSozOff => 'Sözsüz (El×10)';

  @override
  String get batakContractTitle => 'Sözün';

  @override
  String get batakOverPenaltyTitle => '3+ Fazla Cezası';

  @override
  String get batakThreePlayerHint => '3 kişiyle gömmeli oynanır (16 el).';

  @override
  String get batakOthersPerTrickTitle => 'Diğerleri (el başına puan)';

  @override
  String get batakZeroFixedPointsTitle => 'Yandan batma (sabit ceza)';

  @override
  String get okey101PartnerZero => 'Eş (0 puan)';

  @override
  String get okey101StatusPairsNotopen => 'Çift Açamadım';

  @override
  String get okey101KafaTitle => 'Kafa Yumuşatması';

  @override
  String get okey101PenaltyPointsTitle => 'El İçi Ceza Puanı';

  @override
  String get okeyDropCustom => 'Özel';

  @override
  String get okeyDropBaseTitle => 'Özel Düşme (taban)';

  @override
  String get pointsSettingsTitle => 'Puan ayarları';

  @override
  String get okey101FinisherPointsTitle => 'Bitiren puanı';

  @override
  String get okey101NotopenPointsTitle => 'Açamama puanı';

  @override
  String get okey101JokerPointsTitle => 'Elde okey cezası (okey başına)';

  @override
  String get okey101PairsNotopenRuleTitle => 'Çift açamadım';

  @override
  String get okey101PairsNotopenFlat => 'Düz 202 (çarpansız)';

  @override
  String get okey101PairsNotopenMultiplied => '404 × çarpan';

  @override
  String get okey101EldenPartnerTitle => 'Elden bitişte eş';

  @override
  String get okey101EldenPartnerPenalty => 'Ceza yazar';

  @override
  String get okey101EldenPartnerZero => '0 yazar';

  @override
  String get okey101DeckOutTitle => 'Deste biterse açamayan';

  @override
  String get okey101DeckOutFull => '202 yazar';

  @override
  String get okey101DeckOutHalf => '101 yazar';

  @override
  String get okey101DeckOutCancel => 'El iptal';

  @override
  String get okeyDropPointsTitle => 'Normal bitiş düşmesi';

  @override
  String get okeyIndicatorPointsTitle => 'Gösterge cezası';

  @override
  String get tavlaTypeTitle => 'Oyun Türü';

  @override
  String get tavlaCrawfordTitle => 'Crawford';

  @override
  String get tavlaCrawfordNote => 'Crawford eli: katlama küpü kullanılamaz.';

  @override
  String get pistiCardsTaken => 'Alınan Kart';

  @override
  String pistiMostCardsResult(String arg1) {
    return 'En çok kart: $arg1';
  }

  @override
  String get pistiYes => 'Evet';

  @override
  String get pistiNo => 'Hayır';

  @override
  String get pistiWarningTitle => 'Doğrulama';

  @override
  String pistiWarnCards(int arg1) {
    return 'Kart toplamı $arg1 (52 olmalı); iki tarafın kart sayısını da girin.';
  }

  @override
  String get pistiWarnAceJack => 'As toplamı 4’ü veya vale toplamı 4’ü aşıyor.';

  @override
  String get pistiWarnDuplicate =>
      'Sinek 2 ve karo 10 tam bir tarafta olmalı; en çok kart iki tarafta işaretlenemez.';

  @override
  String pistiWarnTotal(int arg1, int arg2) {
    return 'Piştiler hariç puan toplamı $arg1 olmalı (hesaplanan: $arg2).';
  }

  @override
  String get pistiWarnValeJacks =>
      'Vale piştisi yapan taraf, pişti başına 2 valeyi toplamış olmalı.';

  @override
  String get pistiWarnCountRange =>
      'Sayılar fiziksel sınırın dışında (pişti toplamı en çok 26, vale piştisi en çok 2; kart sayısı işaretlenen kartlardan az olamaz).';

  @override
  String get kutIslerPenaltyTitle => 'İşler Atma Cezası';

  @override
  String get kutCustomPoints => 'Özel puan';

  @override
  String get kutSpeakerBonusTitle => 'Konuşan Bonusu';

  @override
  String get kutSpeakerBonusSub =>
      'Varsayılan kapalı. Açıkken konuşan eli bitirirse eksi, hiç açamazsa artı yazar; açıp bitiremezse bonus yok.';

  @override
  String kutSpeakerBonusEntryTitle(String arg1, int arg2) {
    return 'Konuşan bonusu — $arg1 (bonus $arg2)';
  }

  @override
  String kutSpeakerOutcomeFinished(int arg1) {
    return 'Bitirdi (−$arg1)';
  }

  @override
  String get kutSpeakerOutcomeOpened => 'Açtı, bitiremedi';

  @override
  String kutSpeakerOutcomeNotOpened(int arg1) {
    return 'Hiç açamadı (+$arg1)';
  }

  @override
  String kutPlayerCountWarning(int arg1) {
    return 'Küt genellikle 3-5 kişiyle oynanır; $arg1 kişiyle de devam edebilirsiniz.';
  }

  @override
  String get kutTaskOneFiveRunOneTripleSet => '1 Beşli Seri + 1 Üçlü Küt';

  @override
  String get kutTaskOneSixRunOneTripleSet => '1 Altılı Seri + 1 Üçlü Küt';

  @override
  String get toolsTitle => 'Araçlar';

  @override
  String get toolsDiceTitle => 'Zar';

  @override
  String toolsDiceValueFormat(int arg1) {
    return 'Zar: $arg1';
  }

  @override
  String get toolsCoinTitle => 'Yazı Tura';

  @override
  String get toolsCoinFlip => 'Parayı At';

  @override
  String get toolsCoinHeads => 'Yazı';

  @override
  String get toolsCoinTails => 'Tura';

  @override
  String get toolsTimerTitle => 'Sayaç';

  @override
  String toolsTimerMinutesFormat(int arg1) {
    return '$arg1 dk';
  }

  @override
  String get toolsTimerStart => 'Başlat';

  @override
  String get toolsTimerPause => 'Duraklat';

  @override
  String get toolsTimerReset => 'Sıfırla';

  @override
  String get toolsNameTitle => 'İsim Kurası';

  @override
  String get toolsNameHint => 'İsimler (her satıra bir isim)';

  @override
  String get toolsNamePick => 'Çek';

  @override
  String get toolsNameEmpty => 'Önce en az bir isim girin.';

  @override
  String get backupTitle => 'Yedek';

  @override
  String get backupSub =>
      'Tüm verilerinizi JSON dosyası olarak kaydedin veya geri yükleyin';

  @override
  String get backupExportDone => 'Yedek kaydedildi.';

  @override
  String get backupImportDone => 'Yedek geri yüklendi.';

  @override
  String backupImportSummary(int arg1, int arg2, int arg3, int arg4) {
    return 'Yedekte $arg1 oyuncu, $arg2 oyun ($arg3 devam ediyor) ve $arg4 el/tur kaydı var.';
  }

  @override
  String get backupError => 'İşlem başarısız oldu.';

  @override
  String get historyEditTitle => 'Eli Düzenle';

  @override
  String get historyAuditTitle => 'Değişiklik Geçmişi';

  @override
  String historyAuditFormat(
      String arg1, int arg2, String arg3, int arg4, int arg5) {
    return '$arg1 · El $arg2 · $arg3: $arg4 → $arg5';
  }

  @override
  String get playerProfileTitle => 'Oyuncu Profili';

  @override
  String profileGamesFormat(int arg1) {
    return 'Oyun: $arg1';
  }

  @override
  String profileWinsFormat(int arg1) {
    return 'Galibiyet: $arg1';
  }

  @override
  String get profileNoGames => 'Bu oyuncunun bitmiş oyunu yok.';

  @override
  String get profileHeadToHead => 'Kafa Kafaya';

  @override
  String profileH2hFormat(String arg1, int arg2, String arg3, int arg4) {
    return '$arg1: $arg2 — $arg3: $arg4';
  }

  @override
  String get guideKutBody =>
      'Amaç:\nKüt, diğer adıyla Amerikano, her elinde farklı bir açılış şartı olan bir el açma oyunudur. Amaç, o elin şartını tamamlayıp elindeki kartları herkesten önce bitirmek ve bütün eller sonunda en düşük toplam puanda kalmaktır. Elde kalan her kart ceza puanıdır; erken açmak ve eldeki pahalı kartları azaltmak bitirmek kadar önemlidir.\nKurulum ve Dağıtım:\nOyun genellikle 3-5 kişiyle, iki iskambil destesi ve jokerlerle oynanır; masaya göre 2 veya 4 joker kullanılır. Her oyuncuya 13 kart dağıtılır, bir kart açık konularak çöp başlatılır, kalan kartlar kapalı deste olur. Oynanacak görevlerin listesi baştan bellidir: örneğin bir 3\'lü küt, iki 3\'lü seri, bir 4\'lü küt ve bir 4\'lü seri, 5-7 çift gibi şartlar giderek zorlaşır. Her el, sırası gelen konuşan oyuncu kalan görevlerden birini seçer; konuşma sırası her el bir sonraki oyuncuya geçer. Bazı masalarda konuşan için bonus uygulanır: eli bitirirse bonus kadar eksi, hiç açamazsa bonus kadar artı yazar. Bonusun olup olmadığı ve miktarı başlamadan anlaşılmalıdır; uygulamada konuşan bonusu varsayılan olarak kapalıdır, kurulumda isteğe bağlı açılabilir.\nOynanış:\nKüt, aynı sayıdan farklı renklerde en az üç karttır (örneğin üç 7). Seri, aynı renkten sıralı en az üç karttır (örneğin kupa 4-5-6); As hem A-2-3 hem Q-K-A serisinde kullanılabilir ama K-A-2 olmaz. Çift, iki desteden gelen birebir aynı iki karttır ve yalnızca çift görevlerinde geçerlidir. Joker, eksik kartın yerine geçer. Sırası gelen oyuncu desteden bir kart çeker ya da çöpün üstündeki açık kartı alır, oynayabiliyorsa oynar ve bir kart atarak turunu bitirir. Dağıtım sonrası ilk turda kimse açamaz. Açmak, elin şartındaki grupları tam istenen büyüklükte, tek seferde yere koymaktır; ilk açılış gruplarında joker kullanılmaz ve açılan turda başka kart işlenemez. Açtıktan sonraki turlarda oyuncu masadaki her gruba kart işleyebilir, yeni küt/seri açabilir ve yerdeki jokerin yerine gerçek kartını koyarak jokeri alabilir. Hiç açmamış oyuncu masaya kart işleyemez. Sırası gelmeyen oyuncu, atılan kartı desteden bir ceza kartı çekerek alabilir; bu hak bir elde genellikle en fazla dört kez kullanılır. Masadaki bir gruba işlenebilecek kartı atmak işler atmadır ve 25 ceza puanı yazar. Joker, son kart değilse atılamaz.\nPuanlama:\nBir oyuncu son kartını atıp elini bitirince el sona erer ve bitiren 0 yazar. Diğerleri ellerinde kalan kartların puanını yazar: 2-9 arası kartlar üzerindeki sayı kadar, 10, Vale, Kız ve Papaz 10\'ar, As 11, Joker 25 puandır. Hiç açamayan oyuncu elindeki bütün kartların puanını yazar. Bitiren son kart olarak joker atarsa diğer oyuncuların kart puanları iki katı yazılır. İşler atma cezaları ve varsa konuşan bonusu bu toplama ayrıca eklenir.\nOyun ve Maç Bitişi:\nListedeki bütün görevler birer kez oynanır. Son el her zaman Elden Bitiş\'tir: oyuncu, daha önce hiç açmadan, elindeki kartların birini atıp kalanını geçerli küt ve seriler hâlinde tek seferde yere koyarak bitirir. Son elden sonra puanlar toplanır; en düşük toplamı olan oyuncu oyunu kazanır. Eşitlikte birincilik paylaşılır ya da masa bir el daha oynar.';

  @override
  String get guideKingBody =>
      'Amaç:\nKing, dört kişinin herkes kendi adına oynadığı, 20 el süren bir iskambil oyunudur. Bazı ellerde amaç istenmeyen kartları veya elleri almamak (ceza oyunları), bazı ellerde olabildiğince çok el toplamaktır (koz oyunları). Yirmi el sonunda en yüksek toplam puana ulaşan oyuncu kazanır.\nKurulum ve Dağıtım:\n52 kartlık tek deste kullanılır, joker yoktur. Kartların büyüklük sırası As, Papaz, Kız, Vale, 10, 9, …, 2\'dir. Her oyuncuya 13 kart dağıtılır; dağıtım, seçim ve oyun saat yönünün tersine döner. En yaygın oynanış dejeneredir: her elde sırası gelen oyuncu eline bakarak o elin ne oynanacağını seçer ve ilk kartı atar. Her oyuncu oyun boyunca toplam 3 ceza ve 2 koz seçer; böylece 12 ceza ve 8 koz, toplam 20 el oynanır. Altı ceza oyununun her biri bütün oyunda en çok iki kez oynanabilir. Birçok masada ilk dört el yalnızca ceza seçilir; bu kural kurulumda kapatılabilir. İlk eli, karo 2\'si elinde olan oyuncu seçer.\nOynanış:\nBir el, her oyuncunun sırayla birer kart attığı dört kartlık oynayıştır; bir oyunda 13 el oynanır. Açılan renge uymak zorunludur. Eli, açılan renkteki en büyük kart alır; koz oyununda en büyük koz eli alır. Eli alan oyuncu sonraki eli açar. Koz oyununda seçen oyuncu koz rengini söyler; rengi olmayan oyuncu elinde koz varsa koz atmak zorundadır. Ceza oyunlarında koz yoktur; rengi olmayan oyuncu elinde ceza kartı varsa onu atmak zorundadır. Kupa almaz ve Rıfkı\'da, daha önce kupa atılmadıysa kupayla el açılamaz; elinde yalnızca kupa kalan oyuncu kupayla açabilir. Ceza kartlarının tamamı ortaya çıkınca el erken biter, kalan kartlar oynanmaz. Koz oyununda bir oyuncu 10 veya daha fazla el alırsa King yapmış olur ve parti o anda biter; o elin puanları sayılmaz, önceki toplamlar geçerli olur ve King yapan tek başına çıkmış sayılır.\nPuanlama:\nCeza oyunları eksi, koz oyunları artı puan getirir. El almazda alınan her el −50, Kupa almazda alınan her kupa −30, Erkek almazda alınan her Papaz ve Vale −60, Kız almazda alınan her Kız −100, Rıfkı\'da kupa Papazını almak −320, Son iki\'de son iki elin her biri −180 puandır. Koz oyununda alınan her el +50 puandır. Bu değerlerle altı cezanın ikişer kez oynanması toplam −5200, sekiz koz eli toplam +5200 eder; dört oyuncunun puanları toplandığında sıfır çıkar. Puan değerleri kurulumdaki Puan ayarlarından değiştirilebilir; toplam dengesi ayarlanan değerlere göre denetlenir.\nOyun ve Maç Bitişi:\nYirmi el oynanınca parti biter ve toplamlar karşılaştırılır. En yüksek toplamı olan oyuncu kazanır; eşitlikte birincilik paylaşılır. Toplamı 0 veya üzerinde olan oyuncular çıkmış, −10 ve altında kalanlar batmış sayılır; arası ne çıkmış ne batmıştır (kurulumda batan sınırı 0\'ın altı olarak da seçilebilir). Bir koz elinde King yapılması partiyi 20 el dolmadan da bitirebilir.';

  @override
  String get guideOkey101Body =>
      'Amaç:\n101 Okey, dört kişiyle tekli ya da karşılıklı oturanların eş olduğu eşli biçimde oynanır. Puanlar ceza puanıdır: el sonunda herkes puan yazar, maç sonunda toplamı en düşük olan oyuncu ya da takım kazanır. Amaç, taşlarını masaya açıp elini ilk bitiren olmaktır.\nKurulum ve Dağıtım:\n106 taşla oynanır: kırmızı, sarı, mavi ve siyah renklerde 1\'den 13\'e kadar ikişer taş ve iki sahte okey. Başlayan oyuncu 22, diğerleri 21 taş alır. Ortaya bir taş açık konur; bu göstergedir. Göstergenin aynı renkte bir fazlası okeydir (gösterge 13 ise okey aynı rengin 1\'idir) ve her taşın yerine geçer. Sahte okey joker değildir; okey olan taşın kendisi gibi sayılır. Kalan taşlar ortada kapalı deste olarak durur.\nOynanış:\nSırası gelen oyuncu ortadan taş çeker ya da solundaki oyuncunun attığı taşı alır, sonra bir taş atar. Elini henüz açmamış oyuncu yandan taşı ancak aynı turda elini açacaksa alabilir. Açmak için tek turda, toplamı en az 101 olan seri ve gruplar (aynı renkte ardışık en az üç taş ya da aynı sayının farklı renklerinden en az üç taş) ya da en az 5 çift açılır; ikisi karıştırılmaz. Açan oyuncu sonraki turlarda masadaki perlere taş işleyebilir. Çift açan oyuncu seri açamaz; çiftlere ve perlere sınırlı sayıda taş işleyebilir. Yerdeki okey, yerine geçtiği taş konularak alınabilir. Bütün taşlarını açıp işleyen oyuncu son taşını atarak eli bitirir. Hiç kimse açmamışken tek turda açıp bitirmeye elden bitiş denir.\nPuanlama:\nNormal bitişte bitiren −101 yazar. Son taşı okey atarak, çift açmış olarak ya da elden bitirmek puanı ikiye katlar: bitiren −202 yazar. Çift açıp okey atarak ya da elden okey atarak bitiren −404 yazar. Açmış oyuncu elinde kalan taşların sayı toplamını, çift açmış oyuncu bu toplamın iki katını yazar; bu tutarlar bitiş çarpanıyla (×2 ya da ×4) çarpılır. Hiç açamayan oyuncu normal bitişte 202, çarpanlı bitişlerde 404 ya da 808 yazar. Çift gidip açamayan oyuncu düz 202 yazar (bazı masalarda 404 ve çarpan uygulanır). Elden bitişte bitiren dışındaki herkes 404, okeyli elden bitişte 808 yazar. Açmış oyuncunun elinde kalan her okey ayrıca +101 cezadır. Cezalı masada işlek taş atmak, okey atmak, açtığını geri toplamak ve işlediğin okeyin alınması +101 cezadır. Eşli oyunda bitirenin eşi 0 yazar; elden bitişte eşin de ceza yazması masaya göre değişir.\nOyun ve Maç Bitişi:\nEl, bir oyuncu bitirince ya da ortadaki deste tükenince biter. Deste biterse bitiren olmaz; açanlar kalan taşlarını, açamayanlar 202 yazar. Maç, önceden anlaşılan el sayısı (genellikle 5, 7 veya 11 el) sonunda biter; en düşük toplamlı oyuncu ya da takım kazanır.';

  @override
  String get guideOkeyClassicBody =>
      'Amaç:\nKlasik okey (düz okey), dört kişiyle tekli ya da eşli oynanır. Amaç, elindeki taşların tamamını seri ve gruplara ya da yedi çifte dizip eli ilk bitirmektir. Masaya el açılmaz ve taş işlenmez; herkes taşlarını kendi ıstakasında dizer.\nKurulum ve Dağıtım:\n106 taşla oynanır: kırmızı, sarı, mavi ve siyah renklerde 1\'den 13\'e kadar ikişer taş ve iki sahte okey. Başlayan oyuncu 15, diğerleri 14 taş alır ve başlayan oyuncu taş çekmeden bir taş atarak oyunu açar. Ortaya bir taş açık konur; bu göstergedir. Göstergenin aynı renkte bir fazlası okeydir (gösterge 13 ise okey aynı rengin 1\'idir) ve her taşın yerine geçer. Sahte okey joker değildir; okey olan taşın kendisi gibi sayılır. Kalan taşlar ortada kapalı deste olarak durur.\nOynanış:\nSırası gelen oyuncu ortadan taş çeker ya da solundaki oyuncunun attığı taşı alır, sonra bir taş atar. Geçerli dizilimler şunlardır: aynı renkte ardışık en az üç taş (seri; 12-13-1 geçerlidir, 13-1-2 geçerli değildir) ve aynı sayının farklı renklerinden üç ya da dört taş (grup). Elindeki 14 taşın tamamı bu dizilimlere ayrılıyorsa 15. taşı atarak eli bitirirsin. 14 taş yedi çift (aynı renk ve sayıdan ikişer taş) olarak da dizilebilir; çiftle ve perlerle dizilim karıştırılmaz. Elinde göstergenin aynısı olan oyuncu, ilk turunda bunu gösterirse gösterge yapmış olur.\nPuanlama:\nHerkes genellikle 20 puanla başlar ve puanlar yalnızca düşer; eli bitiren puan kaybetmez. Normal bitişte diğer oyuncular 2 puan kaybeder. Son taş olarak okey atarak bitirmek ya da yedi çiftle bitirmek 4 puan, ikisini birden yapmak 8 puan kaybettirir. Gösterge yapan oyuncu puan kaybetmez, diğer herkes 1 puan kaybeder. Eşli oyunda bitirenin ya da gösterge yapanın eşi puan kaybetmez; kayıp rakip takıma bir kez yazılır (gösterge cezası da takım başına 1 puandır). Renkli okey masasında gösterge kırmızı ya da siyah gelirse o elin bütün düşümleri iki katına çıkar.\nOyun ve Maç Bitişi:\nOrtadaki deste biter ve kimse eli bitiremezse el berabere biter; bitiş puanı yazılmaz, gösterge puanı geçerliliğini korur. Bir oyuncunun puanı sıfıra ya da altına düştüğünde maç biter ve puanı en yüksek olan oyuncu ya da takım kazanır. Sabit el sayısıyla oynanırsa maç o el sayısının sonunda biter ve yine en yüksek puanlı kazanır.';

  @override
  String get guideBatakBody =>
      'Amaç:\nBatak, 52 kartlık desteyle oynanan, el alma ve söz tutma oyunudur. Kartlar büyükten küçüğe as, papaz, kız, vale, 10, 9, 8, 7, 6, 5, 4, 3, 2 diye sıralanır. İhaleli, eşli ve koz maça dört kişiyle, gömmeli üç kişiyle oynanır. Amaç, söylediğiniz kadar el almak ve maç sonunda en yüksek toplama ulaşmaktır.\nKurulum ve Dağıtım:\nDört kişilik oyunda herkese 13 kart dağıtılır. İhaleli ve eşli batakta oyuncular sırayla, önceki tekliften yüksek bir sayı söyler ya da pas der; pas diyen o dağıtımda bir daha ihaleye giremez. Tekli ihale en az 5, eşli ihale takım adına en az 8, en çok 13 olur; herkes pas derse ilk konuşan tekli oyunda 4, eşli oyunda takımı adına 7 el almak zorundadır. İhaleyi alan kozu seçer ve ilk eli açar. Eşli batakta karşılıklı oturanlar eştir ve eşlerin elleri toplanır. Koz maçada ihale yoktur, koz her zaman maçadır ve herkes 1 ile 13 arasında kaç el alacağını söyler. Gömmelide herkese 16 kart dağıtılır, 4 kart kapalı gömü olarak ortada kalır; ihale 5 ile 16 arasında yapılır, ihaleyi alan gömüyü eline alıp 4 kart gömer, sonra kozu seçer.\nOynanış:\nAçılan rengin kartı elinizde varsa o renkten atmak zorundasınız; yerdeki en büyük kartı geçebiliyorsanız daha büyük kart atmalısınız. Açılan renk elinizde yoksa koz atmak zorundasınız; yerde koz varsa ve daha büyük kozunuz varsa üstüne çıkmalısınız. Ne açılan renk ne koz varsa istediğiniz kartı atabilirsiniz. Koz kırılmadan, yani masaya ilk koz düşmeden kozla el açılamaz; elinizde yalnızca koz kaldıysa açabilirsiniz. Eli, varsa en büyük kozu, yoksa açılan rengin en büyük kartını atan alır ve sonraki eli o açar. Dağıtım 13, gömmelide 16 el sürer.\nPuanlama:\nPuanlama profili oyuna başlamadan seçilir. El kadar profilinde ihaleyi tutan aldığı el kadar, tutamayan ihalesi kadar eksi, diğerleri aldıkları el kadar yazar. On katı profilinde tutan 10 × ihale artı fazla aldığı her el için 1, tutamayan −10 × ihale yazar; diğerleri aldıkları her el için masaya göre 1 ya da 10 puan alır. Birçok masada yandan batma da vardır: ihaleyi almayan ve hiç el alamayan oyuncu, gömmelide 2 elden az alan oyuncu, eşlide toplam hiç el alamayan takım ihale kadar batar. Eşlide takımın puanı iki eşe de yazılır. Koz maçada sözünü tutan 10 × söz artı fazla el başına 1, sözünden az alan −10 × söz yazar; birçok masada sözünden 3 veya daha fazla el almak da batırır.\nOyun ve Maç Bitişi:\nMaç genellikle 11 dağıtım sürer; kısa maçta 7 dağıtım oynanır ya da önceden bir hedef puan belirlenir. Sonunda en yüksek toplama sahip oyuncu, eşlide en yüksek puanlı takım kazanır. Birincilikte eşitlik olursa bir dağıtım daha oynanır.';

  @override
  String get guidePistiBody =>
      'Amaç:\nPişti, 52 kartlık desteyle iki kişi ya da karşılıklı eşlerle dört kişi oynanan bir kart toplama oyunudur. Amaç, yerdeki yığını toplayarak değerli kartları ve piştileri kazanmak, maç sonunda en yüksek toplama ulaşmaktır. Kartın rengi değil, değeri önemlidir.\nKurulum ve Dağıtım:\nDağıtan, ortasına üçü kapalı, en üstteki açık dört kart koyar. Açılan kart vale çıkarsa desteye geri konur ve yerine yeni kart açılır. Sonra her oyuncuya dörder kart dağıtılır. Herkesin elindeki kartlar bitince desteden yeniden dörder kart dağıtılır; yere yeni kart konmaz. Tekli oyunda bir el altı, eşli oyunda üç dağıtımla tamamlanır. Dağıtıcı her elde değişir.\nOynanış:\nSırası gelen oyuncu elinden bir kartı yığının üstüne atar. Attığı kart, yığının en üstündeki kartla aynı değerdeyse bütün yığını alır. Vale, üstteki kart ne olursa olsun yığını alır; boş masaya atılan vale bir şey almaz ve yeni yığını başlatır. Yığını alamayan kart üstte kalır ve sıra sonraki oyuncuya geçer. Ortadaki üç kapalı kart, yığını ilk alan tarafa gider. Elin sonunda yerde kalan kartları, yığını en son alan taraf alır. Eşli oyunda eşlerin topladığı kartlar ve piştiler birlikte sayılır.\nPuanlama:\nYerde tek kart varken onu aynı değerde bir kartla almak piştidir ve 10 puan değerindedir. Yerdeki tek vale, valeyle alınırsa vale piştisi olur ve 20 puan verir. Tek kartı valeyle almak pişti sayılmaz; yalnızca kartlar toplanır. El bitince her as 1, her vale 1, sinek ikilisi 2, karo onlusu 3 puan eder. En çok kartı toplayan taraf 3 puan alır; kartlar eşitse, tekli oyunda 26-26 ise, bu puanı kimse almaz. Böylece piştiler dışında her elde toplam 16 puan paylaşılır; piştiler bu toplama ayrıca eklenir.\nOyun ve Maç Bitişi:\nMaç genellikle 101 puana oynanır; 51 ya da 151 puan da seçilebilir. Bir elin sonunda hedefe ulaşan ve en yüksek toplama sahip olan taraf maçı kazanır. İki taraf da aynı elde hedefi geçerse toplamı yüksek olan kazanır; toplamlar eşitse bir el daha oynanır.';

  @override
  String get guideTavlaBody =>
      'Amaç:\nTavla iki kişiyle oynanır. Her oyuncu, 15 pulunu tahtada kendi evine doğru ilerletip evine getirmeye ve ardından pullarını tahtadan toplamaya çalışır. Pullarının tamamını ilk toplayan oyunu kazanır; maçta önceden belirlenen puan hedefine ilk ulaşan maçı kazanır.\nKurulum ve Dağıtım:\nTahtada altışar haneli dört bölümden oluşan 24 hane vardır; ortadaki çıkıntı bardır. Her oyuncu haneleri kendi tarafından sayar: 1-6 arası evidir. Pullar kendi tarafından 24. haneye 2, 13. haneye 5, 8. haneye 3 ve 6. haneye 5 pul olarak dizilir; rakip aynısını ters yönde dizer. Uluslararası oyunda herkes bir zar atar, büyük atan iki sayıyı da ilk hamlesinde oynar; eşitlikte yeniden atılır. Geleneksel Türk tavlasında büyük atan, ilk hamlesi için iki zarı yeniden atar.\nOynanış:\nSırası gelen iki zar atar. Her zar ayrı bir hamledir; iki sayı aynı pula ya da iki ayrı pula oynanabilir, ancak aynı pulda ara hane de açık olmalıdır. Pul; boş haneye, kendi pullarının olduğu haneye veya rakibin tek pulunun bulunduğu haneye konabilir. Rakibin iki ya da daha fazla pulu olan hane kapalıdır. Çift zar, gelen sayı dört kez oynanarak kullanılır. Oynanabilen zarlar oynanmak zorundadır: ikisi de oynanabiliyorsa ikisi de oynanır; yalnız biri oynanabiliyorsa o oynanır; ikisinden biri oynanabiliyor ama ikisi birlikte oynanamıyorsa büyük zar oynanır. Hiçbiri oynanamıyorsa sıra geçer. Rakibin tek pulunun üzerine gelen pul onu kırar; kırılan pul bara çıkar. Barda pulu olan oyuncu başka pul oynatmadan önce onu, zar sayısına karşılık gelen haneden rakibin evine sokmalıdır. Toplama, 15 pulun tamamı evdeyken başlar. Zar, aynı numaralı haneden bir pul toplar; o hane boşsa ev içinde kurala uygun hamle yapılır, daha yüksek hanede pul yoksa en yüksek dolu haneden pul toplanır. Toplarken pulu kırılan oyuncu, o pul evine dönmeden toplamaya devam edemez.\nPuanlama:\nKaybeden en az bir pul toplamışsa normal oyun 1 puandır. Hiç pul toplayamamışsa mars olur ve 2 puan yazılır. Hiç pul toplayamadığı gibi barda ya da kazananın evinde pulu kalmışsa katmerli mars olur ve 3 puan yazılır. Katlama küpü oyunun değerini gösterir ve başlangıçta 1\'dedir. Sırası gelen oyuncu zar atmadan önce katlama teklif edebilir. Rakip pas derse oyunu katlamadan önceki değerle kaybeder; kabul ederse oyun iki kat değerle sürer ve küp kabul edene geçer. Sonraki katlamayı yalnız küpü elinde tutan teklif edebilir; küp 2, 4, 8, 16, 32 ve 64 değerlerini alabilir. Kazanılan puan, oyun türünün değeriyle küp değerinin çarpımıdır. Geleneksel Türk tavlasında küp, katmerli mars ve Crawford yoktur; bir oyun en fazla 2 puan eder. Uygulamada yeni oyun varsayılanı gelenekseldir; küplü modern biçim kurulumda seçilir.\nOyun ve Maç Bitişi:\nBir oyuncu 15. pulunu topladığında ya da rakibi katlamaya pas dediğinde oyun biter ve kazanan puanını alır. Maç genellikle 3, 5, 7, 11 veya daha yüksek tek sayılı bir hedefe oynanır; hedefe ulaşan ya da hedefi aşan maçı kazanır, aşan puan sonraki maça taşınmaz. Crawford kuralında, bir oyuncu ilk kez hedefin bir puan gerisine ulaştığında sonraki tek oyun küpsüz oynanır; ardından küp geri döner. İki oyuncu da hedefin bir puan gerisindeyse küp etkisizdir, çünkü oyunu kazanan maçı da kazanır.';

  @override
  String get widgetDescription => 'Son biten oyunun özeti';

  @override
  String get widgetNoGame => 'Henüz bitmiş oyun yok';

  @override
  String widgetWinnerFormat(String arg1) {
    return 'Kazanan: $arg1';
  }

  @override
  String get widgetPreviewWinner => 'Kazanan: Ayşe';

  @override
  String get widgetPreviewTotals => 'Ayşe: 120\nMehmet: 85\nFatma: 60\nAli: 40';

  @override
  String kingRightsChoiceFormat(String arg1, int arg2, int arg3) {
    return '$arg1 — Ceza hakkı: $arg2, Koz hakkı: $arg3';
  }

  @override
  String get genericScoreChartTitle => 'Skor Grafiği';

  @override
  String batakTeamsPartnerHint(String arg1) {
    return 'Takım partnerin: $arg1 (elim toplamı takıma göre hesaplanır)';
  }

  @override
  String get batakKozSozNote =>
      'Her oyuncu kendi sözünü söyler; tutarsa 10×söz + fazla el, tutmazsa −10×söz yazar.';

  @override
  String penaltyDeleteConfirmFormat(String arg1, int arg2) {
    return '$arg1 cezası ($arg2 puan) silinecek.';
  }

  @override
  String stepperIncreaseFormat(String arg1) {
    return '$arg1 artır';
  }

  @override
  String stepperDecreaseFormat(String arg1) {
    return '$arg1 azalt';
  }

  @override
  String get stepperValueLabel => 'Değer';

  @override
  String get kingEarlyFinishNote =>
      'Oyun King Tek Başına ile erken bitti; toplamlar ara toplamdır, dengede olması beklenmez.';

  @override
  String get genericFinishConfirmMessage =>
      'Oyun şimdi bitirilecek; yalnızca kaydedilmiş skorlar sonuçlara dahil edilecek. Kaydedilmemiş girişler silinecek.';

  @override
  String get genericResultStartOffsetNote =>
      'Toplamlar başlangıç puanı dahildir.';

  @override
  String batakZeroBidFormat(int arg1) {
    return 'İhale Kadar (örn. −$arg1)';
  }

  @override
  String statsByGameFormat(
      String arg1, String arg2, int arg3, int arg4, int arg5) {
    return '$arg1: ort. $arg2 · en iyi $arg3 · en kötü $arg4 ($arg5 oyun)';
  }

  @override
  String playersCount(int arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 Oyuncu',
      one: '$arg1 Oyuncu',
    );
    return '$_temp0';
  }

  @override
  String kutGamesCount(int arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 oyun',
      one: '$arg1 oyun',
    );
    return '$_temp0';
  }

  @override
  String get panelRemainingTiles => 'Kalan taş';

  @override
  String get panelJokersLeft => 'Okey';

  @override
  String get panelNoIndicator => 'Gösteren yok';

  @override
  String get panelDeadCube => 'Ölü küp';

  @override
  String get panelCrawfordGame => 'Crawford eli';

  @override
  String kutTaskCount(int count) {
    return '$count görev';
  }

  @override
  String get pistiErrorCountOutOfRange => 'Sayılar geçerli aralığın dışında.';

  @override
  String get pistiErrorCardsTotal => 'Alınan kartların toplamı 52 olmalı.';

  @override
  String get pistiErrorAceJackTotal =>
      'As toplamı veya vale toplamı 4’ü aşıyor.';

  @override
  String get pistiErrorSpecialCard => 'Sinek 2 ve karo 10 birer kez bulunmalı.';

  @override
  String get pistiErrorMostCardsDuplicate =>
      'En çok kart iki tarafa birden verilemez.';

  @override
  String get pistiErrorValePistiJacks =>
      'Vale piştisi için en az iki katı vale gerekir.';

  @override
  String get pistiErrorCardsTooFew =>
      'Alınan kart, belirtilen puanlar için çok az.';

  @override
  String get pistiErrorPointsTotal =>
      'Kart puanları belirtilen birleşimle uyuşmuyor.';

  @override
  String get kutSpeakerStar => '★';

  @override
  String get accountTitle => 'Hesap';

  @override
  String get accountGuestTitle => 'Hesapsız kullanıyorsun';

  @override
  String get accountGuestBody =>
      'Çetele hesapsız ve çevrimdışı tam çalışır. Google hesabınla giriş yaparsan kayıtların ileride bulutta da saklanır; uygulama silinse bile girişle geri çekebilirsin.';

  @override
  String get accountSignInGoogle => 'Google ile giriş yap';

  @override
  String get accountContinueGuest => 'Hesapsız devam et';

  @override
  String get accountSignedInAs => 'Giriş yapıldı';

  @override
  String get accountSignOut => 'Çıkış yap';

  @override
  String get accountSignOutTitle => 'Çıkış yapılsın mı?';

  @override
  String get accountSignOutBody =>
      'Bu cihazdaki oyun kayıtların silinmez, hesapsız kullanmaya devam edebilirsin.';

  @override
  String get accountDelete => 'Hesabı sil';

  @override
  String get accountDeleteTitle => 'Hesabın silinsin mi?';

  @override
  String get accountDeleteBody =>
      'Önce Google ile yeniden doğrulama istenecek. Bulut verilerin ve hesabın kalıcı olarak silinir; bu cihazdaki yerel kayıtların silinmez.';

  @override
  String get accountDeleteConfirm => 'Hesabı kalıcı olarak sil';

  @override
  String get accountDeleted => 'Hesabın silindi.';

  @override
  String get accountSignedOut => 'Çıkış yapıldı.';

  @override
  String accountWelcome(String name) {
    return 'Hoş geldin, $name';
  }

  @override
  String get accountErrorOffline =>
      'Çevrimdışısın; giriş için internet gerekli.';

  @override
  String get accountErrorCancelled => 'Giriş iptal edildi.';

  @override
  String get accountErrorPopup =>
      'Giriş penceresi açılamadı; tarayıcı engelini kaldırıp tekrar dene.';

  @override
  String get accountErrorNotConfigured =>
      'Google girişi bu sürümde henüz yapılandırılmadı.';

  @override
  String get accountErrorRecentLogin =>
      'Güvenlik için tekrar giriş yapman gerekiyor.';

  @override
  String get accountErrorUnknown => 'Bir şeyler ters gitti; tekrar dene.';

  @override
  String get accountInstallTitle => 'Ana ekrana / masaüstüne kur';

  @override
  String get accountInstallBody =>
      'Çetele\'yi uygulama gibi açmak için cihazına kurabilirsin; hesap gerekmez.';

  @override
  String get accountInstallButton => 'Şimdi kur';

  @override
  String get accountInstallIosSteps =>
      '1. Safari\'de Paylaş düğmesine dokun.\n2. Aşağı kaydırıp \"Ana Ekrana Ekle\"yi seç.\n3. \"Ekle\"ye dokun; Çetele uygulama gibi açılır.';

  @override
  String get accountInstallManualSteps =>
      '1. Chrome adres çubuğundaki kurulum simgesine ya da ⋮ menüsüne dokun.\n2. \"Çetele\'yi yükle\" / \"Uygulamayı yükle\"yi seç.\n3. Çetele kendi penceresinde, simgesiyle açılır.';

  @override
  String get accountHomeCardTitle => 'Kayıtların bulutta da olsun mu?';

  @override
  String get accountHomeCardBody =>
      'İsteğe bağlı Google girişi; hesapsız kullanım aynen sürer.';

  @override
  String get accountHomeCardAction => 'Hesabı aç';

  @override
  String get settingsAccount => 'Hesap';

  @override
  String get settingsAccountGuest => 'Hesapsız (çevrimdışı)';

  @override
  String get genericSaveFailed => 'El kaydedilemedi. Tekrar deneyin.';

  @override
  String get kingComplete20 => '20 el tamamlandı.';

  @override
  String accountErrorCode(Object arg1) {
    return 'Hata kodu: $arg1';
  }

  @override
  String get syncTitle => 'Senkron';

  @override
  String get syncStatusSynced => 'Senkronlandı';

  @override
  String get syncStatusSyncing => 'Senkronlanıyor…';

  @override
  String get syncStatusIdle => 'Henüz senkronlanmadı';

  @override
  String get syncStatusError => 'Senkron hatası';

  @override
  String syncPending(String count) {
    return 'Bekleyen $count değişiklik';
  }

  @override
  String syncLastAt(String time) {
    return 'Son senkron: $time';
  }

  @override
  String get syncNowButton => 'Şimdi senkronla';

  @override
  String get syncChoiceTitle => 'Kayıtların nasıl birleşsin?';

  @override
  String syncChoiceBody(String localPlayers, String localSessions,
      String cloudPlayers, String cloudSessions) {
    return 'Bu cihazda $localPlayers oyuncu ve $localSessions oyun, hesabında $cloudPlayers oyuncu ve $cloudSessions oyun var. Hiçbir seçim sessiz veri kaybı yapmaz.';
  }

  @override
  String get syncChoiceMerge => 'Birleştir (önerilen)';

  @override
  String get syncChoiceMergeBody =>
      'İki tarafın kayıtları birleşir, çakışmada son yazan kazanır.';

  @override
  String get syncChoiceDownload => 'Bulutu indir';

  @override
  String get syncChoiceDownloadBody =>
      'Cihazdaki kayıtlar önce otomatik yedeklenir, sonra hesabındaki kayıtlarla değiştirilir.';

  @override
  String get syncChoiceUpload => 'Yereli yükle';

  @override
  String get syncChoiceUploadBody =>
      'Hesabındaki kayıtlar bu cihazınkilerle değiştirilir. Onay ister.';

  @override
  String get syncUploadConfirmTitle => 'Bulut değiştirilsin mi?';

  @override
  String get syncUploadConfirmBody =>
      'Hesabındaki kayıtlar bu cihazınkilerle değiştirilecek. Bu işlem geri alınamaz.';

  @override
  String get syncWelcomeDownloaded =>
      'Hesabındaki kayıtlar bu cihaza indirildi.';

  @override
  String get profileTitle => 'Profilin';

  @override
  String get profileSetupTitle => 'Kullanıcı adını belirle';

  @override
  String get profileSetupBody =>
      'Arkadaşların oyuncu eklerken seni bu adla bulur. Kodun aynı isimdeki kişileri ayırt etmek için yedek olarak kalır.';

  @override
  String get profileUsernameLabel => 'Kullanıcı adı';

  @override
  String get profileUsernameHint => 'ornek: ercanilman';

  @override
  String get profileUsernameInvalid =>
      '3–20 karakter; küçük harf, rakam ve alt çizgi kullan.';

  @override
  String get profileUsernameTaken => 'Bu kullanıcı adı alınmış.';

  @override
  String get profileUsernameAvailable => 'Bu kullanıcı adı uygun.';

  @override
  String get profileChecking => 'Kontrol ediliyor…';

  @override
  String get profileClaimButton => 'Kullanıcı adını kaydet';

  @override
  String get profileCodeLabel => 'Kodun';

  @override
  String get profileCopyCode => 'Kodu kopyala';

  @override
  String get profileCodeCopied => 'Kod kopyalandı.';

  @override
  String get profileSearchableTitle => 'Aramada görün';

  @override
  String get profileSearchableBody =>
      'Kapatırsan kullanıcı adı aramasında çıkmazsın; kodla eklenebilirsin.';

  @override
  String get profileLoadError => 'Profil yüklenemedi; tekrar dene.';

  @override
  String get playerSearchTitle => 'Kayıtlı kullanıcı ara';

  @override
  String get playerSearchHint => 'Kullanıcı adı yaz (en az 3 harf)';

  @override
  String get playerSearchError =>
      'Arama şu an yapılamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get playerSearchEmpty => 'Benzer kullanıcı bulunamadı.';

  @override
  String get playerSearchGuest =>
      'Kayıtlı kullanıcı eklemek için Google ile giriş yap.';

  @override
  String get playerCodeLabel => 'veya kod ile ekle';

  @override
  String get playerCodeHint => 'CT-XXXXXX';

  @override
  String get playerCodeAdd => 'Kodla bul';

  @override
  String get playerCodeNotFound => 'Kod bulunamadı.';

  @override
  String get playerLinkConfirmTitle => 'Bu kişiyi oyuncu olarak ekle?';

  @override
  String get playerLinkedBadge => 'Bağlı hesap';

  @override
  String get playerUnlinkAction => 'Hesap bağlantısını kaldır';

  @override
  String get playerAlreadyLinked => 'Bu hesap zaten oyuncu listende.';

  @override
  String get sharingSetupTitle => 'Skorları bağlı oyuncularla paylaş';

  @override
  String get sharingSetupBody =>
      'Bağlı oyuncular etiketlenir; kabul edenler skorları kendi cihazından canlı ve salt okunur görür. Skoru yalnız sen girersin.';

  @override
  String get sharingSetupGuest =>
      'Paylaşım için Google ile giriş gerekli; hesapsız oyunda skorlar yalnız bu cihazda kalır.';

  @override
  String get sharingOn => 'Paylaşım açık';

  @override
  String get sharingOff => 'Paylaşım kapalı';

  @override
  String get sharingPausedGuest =>
      'Paylaşım duraklatıldı: giriş yapınca kaldığı yerden sürer. Skorlar şimdilik yalnız bu cihazda.';

  @override
  String get sharingOwnerNote =>
      'Etiketlenenler kabul edince skorları canlı görür; skoru yalnız sen girersin.';

  @override
  String get sharingWithdrawn =>
      'Paylaşım geri alındı; izleyiciler artık skorları göremez.';

  @override
  String get tagStatusPending => 'Etiket bekliyor';

  @override
  String get tagStatusAccepted => 'Kabul etti · canlı izliyor';

  @override
  String get tagStatusRejected => 'Etiketi reddetti';

  @override
  String get tagStatusRemoved => 'Etiketi kaldırdı';

  @override
  String get tagStatusNone => 'Etiket gönderilemedi';

  @override
  String get tagsTitle => 'Etiketler';

  @override
  String get tagsEmpty =>
      'Henüz etiket yok. Bir oyunda etiketlenirsen burada görünür.';

  @override
  String get tagsPendingSection => 'Bekleyen etiketler';

  @override
  String get tagsAcceptedSection => 'Kabul ettiklerin';

  @override
  String get tagsFinishedSection => 'Biten oyunlar';

  @override
  String get tagsPastSection => 'Geçmiş';

  @override
  String tagInvitedYou(String name) {
    return '$name seni bir oyuna etiketledi';
  }

  @override
  String get tagAccept => 'Kabul et';

  @override
  String get tagReject => 'Reddet';

  @override
  String get tagRemove => 'Etiketi kaldır';

  @override
  String get tagRemoveConfirm =>
      'Bu oyunu artık göremezsin. Aynı oyunda tekrar etiketlenemezsin.';

  @override
  String get tagHiddenNote =>
      'Kabul edene kadar skorlar ve katılımcılar gizli.';

  @override
  String get joinedGamesTitle => 'Katıldığım oyunlar';

  @override
  String get joinedGamesEmpty =>
      'Kabul ettiğin etiketler burada canlı skorlarıyla görünür.';

  @override
  String get sharedLive => 'Canlı';

  @override
  String get sharedFinished => 'Bitti';

  @override
  String get sharedEnded => 'Paylaşım sona erdi';

  @override
  String get sharedEndedBody =>
      'Oyun sahibi paylaşımı geri aldı; skorlar artık görünmüyor.';

  @override
  String get sharedReadOnly => 'Salt okunur · skoru oyun sahibi girer';

  @override
  String sharedLastUpdate(String date) {
    return 'Son güncelleme: $date';
  }

  @override
  String get sharedTotals => 'Toplamlar';

  @override
  String get sharedRounds => 'Eller';

  @override
  String get sharedFinalTable => 'Final skor tablosu';

  @override
  String sharedRoundLabel(int n) {
    return '$n. el';
  }

  @override
  String sharedOwnerLabel(String name) {
    return 'Oyun sahibi: $name';
  }

  @override
  String get sharedLeave => 'Oyundan ayrıl';

  @override
  String get profileTaggableTitle => 'Etiketlenmeye izin ver';

  @override
  String get profileTaggableBody =>
      'Kapatırsan kimse seni yeni bir oyuna etiketleyemez; mevcut etiketlerin etkilenmez.';

  @override
  String get blockAction => 'Engelle';

  @override
  String get unblockAction => 'Engeli kaldır';

  @override
  String get blockedTitle => 'Engellenenler';

  @override
  String get blockedEmpty => 'Engellediğin kimse yok.';

  @override
  String blockConfirmBody(String name) {
    return '$name seni etiketleyemez, sen de onu etiketleyemezsin.';
  }

  @override
  String get blockDone => 'Engellendi.';

  @override
  String get unblockDone => 'Engel kaldırıldı.';

  @override
  String get profileChangeUsername => 'Kullanıcı adını değiştir';

  @override
  String get profileChangeUsernameBody =>
      'Yeni adın etiketlendiğin ve sahip olduğun oyunlarda da güncellenir. Eski adın başkası tarafından alınabilir.';

  @override
  String get profileChangeUsernameDone => 'Kullanıcı adın güncellendi.';

  @override
  String get profileUsernameSame => 'Bu zaten mevcut kullanıcı adın.';

  @override
  String get stepperDecrease => 'Azalt';

  @override
  String get stepperIncrease => 'Artır';

  @override
  String get chartSummary => 'Puan grafiği';
}
