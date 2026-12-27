// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get homeTitle => 'Tally Night';

  @override
  String get newGame => 'New game';

  @override
  String get loadingMessage => 'Brewing tea…';

  @override
  String get continueGame => 'Continue';

  @override
  String otherActiveGames(Object count) {
    return 'Other active games ($count)';
  }

  @override
  String gameRoundCount(Object count) {
    return '$count rounds';
  }

  @override
  String get players => 'Players';

  @override
  String get history => 'History';

  @override
  String get statistics => 'Statistics';

  @override
  String get tools => 'Tools';

  @override
  String get settings => 'Settings';

  @override
  String get playerListTitle => 'Players';

  @override
  String get addPlayer => 'Add player';

  @override
  String get editPlayer => 'Edit player';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get archivePlayer => 'Remove player';

  @override
  String get archivePlayerConfirm => 'Do you want to archive this player?';

  @override
  String get duplicatePlayer => 'A player with this name already exists.';

  @override
  String get requiredName => 'First name is required.';

  @override
  String get noPlayers => 'There are no players yet.';

  @override
  String get profile => 'Player profile';

  @override
  String get completedGames => 'Completed games';

  @override
  String get wins => 'Wins';

  @override
  String get headToHead => 'Head to head';

  @override
  String get noHeadToHead => 'No completed games together yet.';

  @override
  String activeGameDate(Object count, Object date) {
    return '$date · $count rounds';
  }

  @override
  String get deleteGame => 'Delete game';

  @override
  String get deleteGameConfirm => 'Do you want to delete this active game?';

  @override
  String get loadingError => 'Could not load content.';

  @override
  String get retry => 'Retry';

  @override
  String get gameNameKut => 'Americano';

  @override
  String get gameNameKing => 'King';

  @override
  String get gameNameOkey101 => '101 Okey';

  @override
  String get gameNameClassicOkey => 'Classic Okey';

  @override
  String get gameNameBatak => 'Batak';

  @override
  String get gameNamePisti => 'Pişti';

  @override
  String get gameNameTavla => 'Backgammon';

  @override
  String get gameNameCustom => 'Custom game';

  @override
  String get setupTitle => 'Game setup';

  @override
  String get setupPlayers => 'Choose players';

  @override
  String get setupOptions => 'Game options';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get gameMode => 'Mode';

  @override
  String get startGame => 'Start game';

  @override
  String get invalidPlayerCount =>
      'Choose a valid number of players for this game.';

  @override
  String roundLabel(Object count) {
    return 'Round $count';
  }

  @override
  String get saveRound => 'Save round';

  @override
  String get undo => 'Undo';

  @override
  String get finishGame => 'Finish game';

  @override
  String get resultTitle => 'Game result';

  @override
  String get tieResult => 'Tie game';

  @override
  String get winnerResult => 'Winner';

  @override
  String get totals => 'Totals';

  @override
  String get shareResult => 'Share result';

  @override
  String get copyResultText => 'Copy result text';

  @override
  String get copied => 'Copied';

  @override
  String get manualScore => 'Enter score';

  @override
  String get kingMadeResult => 'King made';

  @override
  String get earlyFinishNote => 'This game ended early.';

  @override
  String scoreValue(Object name) {
    return 'Score for $name';
  }

  @override
  String get modeChoice => 'Choice';

  @override
  String get modeFixed => 'Fixed';

  @override
  String get modeSingle => 'Single';

  @override
  String get modeTeams => 'Teams';

  @override
  String get modeAuction => 'Auction';

  @override
  String get modeKozMaca => 'Koz match';

  @override
  String get modeGommeli => 'Trump';

  @override
  String get modeSelectable => 'Selectable';

  @override
  String get modeSequential => 'Sequential';

  @override
  String get roundSaved => 'Round saved';

  @override
  String get confirmFinish => 'Finish this game?';

  @override
  String get confirmUndo => 'Undo the last round?';

  @override
  String get confirmDeletePenalty => 'Delete this penalty?';

  @override
  String get rematch => 'Rematch';

  @override
  String get homeButton => 'Home screen';

  @override
  String get returnToGame => 'Return to game';

  @override
  String get penalty => 'Penalty';

  @override
  String get penalties => 'Penalties';

  @override
  String get leader => 'Leader';

  @override
  String leadsBy(Object name, Object points) {
    return '$name leads by $points';
  }

  @override
  String get noLeader => 'No leader';

  @override
  String get gameNotFound => 'Game not found.';

  @override
  String get goHome => 'Go to home screen';

  @override
  String get shareFailed => 'Could not share result.';

  @override
  String get copiedClipboard => 'Copied to clipboard';

  @override
  String get sectionEl => 'El';

  @override
  String get sectionKupa => 'Cups';

  @override
  String get sectionErkek => 'Men';

  @override
  String get sectionKiz => 'Women';

  @override
  String get sectionKoz => 'Trump';

  @override
  String get sectionRifki => 'Rifki';

  @override
  String get sectionSonIki => 'Last two';

  @override
  String currentSection(Object name) {
    return 'Section: $name';
  }

  @override
  String remainingPoints(Object points) {
    return 'Remaining points: $points';
  }

  @override
  String teamLabel(Object number) {
    return 'Team $number';
  }

  @override
  String get saveInvalid => 'Enter a valid score.';

  @override
  String get confirmFinishDesc =>
      'The winner is decided from the current totals.';

  @override
  String get finish => 'Finish';

  @override
  String get addPenalty => 'Add penalty';

  @override
  String get bidder => 'Bidder';

  @override
  String get bid => 'Bid';

  @override
  String get trumpSuit => 'Trump suit';

  @override
  String get handCount => 'Tricks';

  @override
  String get preview => 'Preview';

  @override
  String rawHands(Object count) {
    return 'Tricks taken: $count';
  }

  @override
  String get bidMade => 'made the bid';

  @override
  String get bidFailed => 'failed the bid';

  @override
  String handsMustTotal(Object total) {
    return 'Tricks must total $total.';
  }

  @override
  String sideLabel(Object number) {
    return 'Side $number';
  }

  @override
  String get pistiCount => 'Pişti';

  @override
  String get valePisti => 'Vale pişti';

  @override
  String get aceCount => 'Aces';

  @override
  String get valeCount => 'Jacks';

  @override
  String get sinek2 => '2 of clubs';

  @override
  String get karo10 => '10 of diamonds';

  @override
  String get mostCards => 'Most cards';

  @override
  String get cardsTaken => 'Cards taken';

  @override
  String get fixErrors => 'Fix the errors before saving.';

  @override
  String get soz => 'Contract';

  @override
  String get validationErrors => 'Errors';

  @override
  String pointsPreview(Object points) {
    return 'Points: $points';
  }

  @override
  String get selectorLabel => 'Selector';

  @override
  String remainingRights(Object penalties, Object trumps) {
    return 'Rights left: $penalties penalties, $trumps trumps';
  }

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String countsMismatch(Object total) {
    return 'Totals do not match (expected $total). Save anyway?';
  }

  @override
  String get rifkiRequired => 'Choose the Rifki taker.';

  @override
  String get sonIkiRequired => 'Choose both last-two takers.';

  @override
  String get kingMadeRule => 'King made rule';

  @override
  String get kingMadeIgnored => 'Ignore';

  @override
  String get kingMadeCounted => 'Count';

  @override
  String get kingMadeCelebrate => 'Celebrate';

  @override
  String get suitSpades => 'Spades';

  @override
  String get suitHearts => 'Hearts';

  @override
  String get suitDiamonds => 'Diamonds';

  @override
  String get suitClubs => 'Clubs';

  @override
  String get kutSeatOrder => 'Seat order';

  @override
  String get kutFirstSpeaker => 'First speaker';

  @override
  String get kutReady => 'Ready';

  @override
  String get kutShuffle => 'Shuffle';

  @override
  String get kutSummary => 'Summary';

  @override
  String get kutSeries => 'Series';

  @override
  String get kutCustomSeries => 'Custom series';

  @override
  String get kutCustomSeriesCreate => 'Create custom series';

  @override
  String get kutCustomSeriesName => 'Series name';

  @override
  String get kutCustomSeriesNameRequired => 'Series name is required.';

  @override
  String get kutCustomSeriesAtLeastOneTask => 'Select at least one task.';

  @override
  String get kutIslerPenalty => 'İş penalty';

  @override
  String get kutSpeakerBonus => 'Speaker bonus';

  @override
  String get kutSpeakerBonusPoints => 'Bonus points';

  @override
  String get kutWarningOutOfRange => '3–5 players suggested.';

  @override
  String get kutTask => 'Task';

  @override
  String get kutTaskHint => 'No task selected';

  @override
  String get kutFinal => 'Finish by hand';

  @override
  String get kutFinalLocked => 'Final is locked until all tasks are done.';

  @override
  String get kutSpeakerLabel => 'Speaker';

  @override
  String get kutScoreEntry => 'Enter score';

  @override
  String get kutFinishChip => 'Finish';

  @override
  String get kutRoundPenalty => 'Round penalty';

  @override
  String get kutTotalLabel => 'Total';

  @override
  String get kutOutcomeFinished => 'Finished';

  @override
  String get kutOutcomeOpened => 'Opened';

  @override
  String get kutOutcomeNotOpened => 'Not opened';

  @override
  String get kutOutcomeSelect => 'Speaker outcome';

  @override
  String get kutFinishNow => 'Finish now';

  @override
  String get kutNextRound => 'Next round';

  @override
  String get kutEditScores => 'Edit scores';

  @override
  String get kutInvalidScores => 'Some fields are invalid.';

  @override
  String get kutNoTasks => 'No available tasks.';

  @override
  String get kutSeriesName1 => 'Table Standard';

  @override
  String get kutSeriesName2 => 'Quick 5';

  @override
  String get kutSeriesName3 => 'Coffee house';

  @override
  String get kutSeriesName4 => 'Triples';

  @override
  String get kutSeriesName5 => 'Advanced';

  @override
  String get kutSeriesName6 => 'Marathon';

  @override
  String kutSeriesDetail(Object name) {
    return 'Series: $name';
  }

  @override
  String get kutModeLabel => 'Mode';

  @override
  String get kutIslerPenaltyPoints => 'İş penalty points';

  @override
  String get kutBonusEnabled => 'On';

  @override
  String get kutBonusDisabled => 'Off';

  @override
  String kutCurrentSpeaker(Object name) {
    return 'Speaker: $name';
  }

  @override
  String kutTaskLabel(Object name) {
    return 'Task: $name';
  }

  @override
  String get kutAvailableTasks => 'Available tasks';

  @override
  String get kutFinalRound => 'Final round';

  @override
  String get kutLeaderStar => 'Leader';

  @override
  String kutCurrentRound(Object count) {
    return 'Round $count';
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
    return 'Score for $name';
  }

  @override
  String get kutSaveRoundTask => 'Save round';

  @override
  String get historyAll => 'All';

  @override
  String get historyEmpty => 'No finished games yet.';

  @override
  String get historyDetailTitle => 'Game history';

  @override
  String historyOffset(Object points) {
    return 'Starting offset: $points';
  }

  @override
  String get historyCumulative => 'Cumulative';

  @override
  String get historyRounds => 'Rounds';

  @override
  String get historyEditRound => 'Edit round';

  @override
  String get historyEditHistory => 'Edit history';

  @override
  String get historyNoEdits => 'No edits yet.';

  @override
  String historyAuditEntry(
      Object name, Object newValue, Object oldValue, Object round) {
    return 'Round $round · $name: $oldValue → $newValue';
  }

  @override
  String historyKingBalance(Object total) {
    return 'King zero balance: $total';
  }

  @override
  String historyRoundLine(Object penalty, Object score, Object total) {
    return '$score ($penalty) = $total';
  }

  @override
  String get statsTotalGames => 'Total games';

  @override
  String get statsTotalRounds => 'Total rounds';

  @override
  String get statsUniquePlayers => 'Unique players';

  @override
  String get statsMostPlayed => 'Most played';

  @override
  String get statsPlayed => 'Played';

  @override
  String get statsBest => 'Best';

  @override
  String get statsWorst => 'Worst';

  @override
  String get statsAverage => 'Average';

  @override
  String get statsGames => 'Games';

  @override
  String get toolsDice => 'Dice';

  @override
  String toolsDiceCount(Object count) {
    return '$count dice';
  }

  @override
  String get toolsRoll => 'Roll';

  @override
  String toolsDiceResult(Object values) {
    return 'Dice result: $values';
  }

  @override
  String get toolsCoin => 'Coin flip';

  @override
  String get toolsHeads => 'Heads';

  @override
  String get toolsTails => 'Tails';

  @override
  String get toolsFlip => 'Flip';

  @override
  String get toolsTimer => 'Timer';

  @override
  String toolsMinutes(Object count) {
    return '$count min';
  }

  @override
  String get toolsStart => 'Start';

  @override
  String get toolsPause => 'Pause';

  @override
  String get toolsReset => 'Reset';

  @override
  String get toolsTimerDone => 'Time\'s up!';

  @override
  String get toolsNamePicker => 'Name picker';

  @override
  String get toolsPick => 'Pick';

  @override
  String get toolsNamePickerEmpty => 'Add a player first.';

  @override
  String toolsPickedName(Object name) {
    return 'Picked: $name';
  }

  @override
  String get guideTitle => 'Guide';

  @override
  String get guideKut =>
      'Goal:\nLowest total score wins.\nPlayers:\nAt least 2 players; 3–5 recommended. Seat order can be rearranged and the first speaker is chosen.\nSeries:\nUse one of 6 preset series or a custom series. Tasks are followed by the final round.\nTasks:\nIn selectable mode tasks are chosen during play; the final round is locked until all tasks are done. In sequential mode the order is fixed.\nScoring:\nEach player enters their round score; digits only, empty is invalid. A player who finishes enters 0.\nWork penalty:\nA player who misses a task gets the configured penalty added per round.\nSpeaker bonus:\nWhen on, the speaker gets the bonus deducted if they finish, added if they fail.\nEnding:\nThe game never ends automatically; finish after the last round or early with \'Finish now\'.';

  @override
  String get guideKing =>
      'Goal:\nHighest score after 20 rounds wins.\nSections:\nEl, Kupa, Erkek, Kız, Koz, Rıfkı and Son İki are played in order.\nPoints:\nEl, Kupa, Erkek, Kız, Rıfkı and Son İki are minus (penalty) points; Koz is plus points.\nChoice mode:\nThe selector picks the section; penalty and trump rights are limited. No trump in the first 4 rounds.\nKing Alone:\nTaking enough tricks in the trump round makes a King; according to the rule the round is ignored, counted or celebrated.\nEnding:\n20 rounds are played in the fixed order, or the game can be finished early.';

  @override
  String get guideOkey101 =>
      'Goal:\nThe player who finishes gets the least penalty; the others are penalised by remaining tiles.\nPlayers:\n2–4 players in single mode; exactly 4 in teams mode. Teams are formed by seat order.\nFinishing:\nThe finisher gets no penalty; the others are scored by status (opened, not opened, double opened...).\nMultipliers:\nNormal ×1; joker, pairs or hand finish ×2; joker pairs or hand finish ×4.\nDeck runs out:\nDepending on the rule half penalty applies, or everybody scores 0.\nWinner:\nIn single mode the highest penalties lose; in teams mode the lower team total wins.\nPenalty items:\nIdle tile, joker discard, take back and joker taken can be added as separate penalties.';

  @override
  String get guideClassicOkey =>
      'Goal:\nIn race mode the first to drop from the starting score to zero loses; in fixed mode the highest total wins.\nPlayers:\n2–4 players in single mode; exactly 4 in teams mode.\nScoring:\nThe finisher scores 0; the others get the drop points for the hand type.\nDrop base:\nThe profile (1/2, 2/4 or custom) is multiplied by the hand multiplier.\nIndicator:\nWhen on, everyone except the indicator player gets indicator points.\nEnding:\nThe game ends when the fixed hand count is reached or a player reaches zero in race mode.';

  @override
  String get guideBatak =>
      'Goal:\nThe highest score wins.\nModes:\nAuction (4), teams (4), trump match (4) and buried (3).\nAuction:\nThe bidder scores by tricks taken; failing the bid gives a penalty.\nTricks:\nTricks taken in a round must total 13 (16 in buried mode).\nSide bust:\nPlayers other than the bidder who take no tricks get a penalty by rule.\nTrump match:\nTaking fewer tricks than the contract or exceeding it gives a penalty; without a contract each trick is ×10 points.\nEnding:\nThe game ends after the set number of rounds or when the target is reached.';

  @override
  String get guidePisti =>
      'Goal:\nThe highest score wins (default target 101).\nPlayers:\nExactly 2 in single mode; exactly 4 in teams mode.\nPişti:\nMatching the top card makes a pişti; a jack pişti is worth more.\nPoints:\nPişti 10, jack pişti 20; ace, jack, clubs 2, diamonds 10 and most cards points are added.\nCard count:\nThe side with most cards scores; a tie gives nobody points.\nEnding:\nReaching the target wins; a tie at the target plays one more hand.';

  @override
  String get guideTavla =>
      'Goal:\nThe highest score wins (default target 5).\nPlayers:\nExactly 2 players.\nHand types:\nNormal 1, mars 2, katmerli 3 points (adjustable).\nCube:\nWhen the cube is on it can be offered; accepted doubles the stake by the cube value, a pass counts as normal.\nCrawford:\nWhen a player is one point from the target the cube is locked for one round; dead cube is included.\nEnding:\nReaching the target or the round limit wins.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguageTr => 'Türkçe';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get settingsKeepScreenOn => 'Keep screen on';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupImport => 'Import backup';

  @override
  String get backupExported => 'Backup saved.';

  @override
  String get backupExportFailed => 'Could not save the backup.';

  @override
  String get backupImportFailed => 'Could not import the backup.';

  @override
  String get backupImported => 'Backup restored.';

  @override
  String get backupInvalid => 'The backup file is invalid.';

  @override
  String get backupTooLarge => 'The file exceeds the 10 MB limit.';

  @override
  String get backupPreviewTitle => 'Import backup';

  @override
  String backupPreviewPlayers(Object count) {
    return 'Players: $count';
  }

  @override
  String backupPreviewGames(Object count) {
    return 'Games: $count';
  }

  @override
  String backupPreviewActive(Object count) {
    return 'Active games: $count';
  }

  @override
  String backupPreviewRounds(Object count) {
    return 'Rounds: $count';
  }

  @override
  String get backupOverwriteWarning =>
      'All existing data will be replaced by this backup.';

  @override
  String get backupImportConfirm => 'Import';

  @override
  String get settingsFeedback => 'Feedback';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsAbout => 'About';

  @override
  String versionLabel(Object version) {
    return 'Version $version';
  }

  @override
  String get privacyOpenFailed => 'Could not open the link.';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackCategory => 'Category';

  @override
  String get feedbackCategorySuggestion => 'Suggestion';

  @override
  String get feedbackCategoryComplaint => 'Complaint';

  @override
  String get feedbackCategoryOther => 'Other';

  @override
  String get feedbackName => 'Name (optional)';

  @override
  String get feedbackMessage => 'Message';

  @override
  String get feedbackMessageRequired => 'Message is required.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSuccess => 'Thank you!';

  @override
  String get feedbackSuccessDesc => 'Your feedback has been sent.';

  @override
  String get feedbackError => 'Could not send the feedback.';

  @override
  String get feedbackSendEmail => 'Send by email';

  @override
  String get feedbackEmailFailed => 'Could not open the email app.';

  @override
  String feedbackSubject(Object category) {
    return 'Çetele feedback: $category';
  }
}
