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
}
