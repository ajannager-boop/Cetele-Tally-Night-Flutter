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
  String get newGame => 'New Game';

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
    return '$date · Hand $count';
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
  String get genericScoreHint => 'Points';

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
  String get sectionEl => 'Tricks';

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
    return 'Remaining: $points';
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
  String get pistiCount => 'Pişti Count';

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
  String get kingMadeIgnored => 'Trump Points Ignored + Game Ends (King Alone)';

  @override
  String get kingMadeCounted => 'Trump Points Count + Game Ends';

  @override
  String get kingMadeCelebrate => 'Celebrate Only (Game Continues to 20)';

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
  String get kutNextRound => 'Next Game';

  @override
  String get kutEditScores => 'Edit Scores';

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
  String get kutAvailableTasks => 'Available Tasks';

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
  String get kutRoundResultTitle => 'Round result';

  @override
  String kutRoundOfTotal(int round, int total) {
    return 'Round $round / $total';
  }

  @override
  String get kutRoundPoints => 'Round Points';

  @override
  String kutBreakdownFormat(int arg1, int arg2) {
    return 'Remaining $arg1 + Penalty $arg2';
  }

  @override
  String kutBreakdownBonusFormat(String arg1) {
    return 'Speaker bonus: $arg1';
  }

  @override
  String get kutExitTitle => 'Leave the game?';

  @override
  String get kutExitConfirm =>
      'The game is saved; you can continue from the home screen.';

  @override
  String get kutExit => 'Leave';

  @override
  String get historyAll => 'All';

  @override
  String get historyEmpty => 'No finished games yet.';

  @override
  String get historyDetailTitle => 'Game Details';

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
  String get statsTotalGames => 'Total Games';

  @override
  String get statsTotalRounds => 'Total Hands/Rounds';

  @override
  String get statsUniquePlayers => 'Players';

  @override
  String get statsMostPlayed => 'Most Played';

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
  String get toolsDiceCount => 'Number of dice';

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
  String get guideTitle => 'How to Play';

  @override
  String get guideKut =>
      'Goal:\nKüt, also known as Amerikano, is a rummy-style game in which every hand has a different opening contract. The aim is to complete that hand\'s contract, empty your hand before anyone else, and finish with the lowest total score after all hands. Every card left in your hand is a penalty point, so opening early and shedding expensive cards matters almost as much as going out.\nSetup and Deal:\nThe game is usually played by 3-5 players with two decks of cards plus jokers; tables use either 2 or 4 jokers. Each player is dealt 13 cards, one card is turned face up to start the discard pile, and the rest form the draw pile. The list of contracts is fixed in advance: for example one set of three, two runs of three, a set of four plus a run of four, or five to seven pairs, growing harder as the game goes on. In each hand the player whose turn it is to speak chooses one of the remaining contracts, and the speaking turn passes to the next player every hand. Some tables play with a bonus for the speaker: minus the bonus if they go out, plus the bonus if they never open. Whether a bonus applies, and how much it is, should be agreed before starting; in the app the speaker bonus is off by default and can be enabled in setup.\nGameplay:\nA küt is at least three cards of the same rank in different suits, such as three 7s. A seri is a run of at least three consecutive cards in the same suit, such as the 4-5-6 of hearts; an ace works in A-2-3 and Q-K-A but not in K-A-2. A çift is two identical cards from the two decks and only counts in pair contracts. A joker stands for any missing card. On your turn you draw one card from the deck or take the top card of the discard pile, play if you can, and end your turn by discarding one card. Nobody may open in the first round after the deal. Opening means laying down the contract\'s groups at exactly the required size, all at once; jokers may not be used in the opening groups, and no further cards may be added on the turn you open. From the next turn on, you may add cards to any group on the table, lay down new sets or runs, and take a joker from the table by replacing it with the real card it stands for. A player who has not opened may not add cards to the table. A player whose turn it is not may take a discarded card by also drawing a penalty card from the deck; this is usually allowed at most four times per hand. Discarding a card that could be added to a group on the table is a playable discard and costs 25 penalty points. A joker may not be discarded unless it is your last card.\nScoring:\nWhen a player discards their last card and goes out, the hand ends and that player scores 0. Everyone else scores the cards left in their hand: cards from 2 to 9 at face value, 10, Jack, Queen and King 10 each, Ace 11, and Joker 25. A player who never opened scores their whole hand. If the player who goes out discards a joker as their last card, everyone else\'s card points are doubled. Playable-discard penalties and any speaker bonus are added on top.\nEnd of the Game:\nEvery contract on the list is played once. The last hand is always Elden Bitiş, going out from the hand: without having opened before, a player discards one card and lays down all the rest at once as valid sets and runs. After the last hand the scores are totalled and the player with the lowest total wins. In case of a tie, first place is shared or the table plays one more hand.';

  @override
  String get guideKing =>
      'Goal:\nKing is a card game for four players, each playing for themselves, over 20 deals. In some deals the aim is to avoid taking unwanted cards or tricks (the penalty games); in others it is to take as many tricks as possible (the trump games). The player with the highest total after twenty deals wins.\nSetup and Deal:\nA single 52-card deck is used, with no jokers. Cards rank Ace, King, Queen, Jack, 10, 9, …, 2. Each player is dealt 13 cards; dealing, choosing and play all move counter-clockwise. The most common form is dejenere: in each deal the player whose turn it is looks at their hand, chooses what will be played, and leads the first card. Over the game each player chooses 3 penalty games and 2 trump games, making 12 penalty and 8 trump deals, 20 in total. Each of the six penalty games may be played at most twice in the whole game. At many tables only penalty games may be chosen in the first four deals; this rule can be turned off in setup. The player holding the 2 of diamonds chooses the first deal.\nGameplay:\nA trick is one round of four cards, one from each player; a deal consists of 13 tricks. You must follow suit if you can. The highest card of the suit led wins the trick; in a trump game the highest trump wins it. The winner of a trick leads the next one. In a trump game the chooser names the trump suit; a player who cannot follow suit must play a trump if they hold one. Penalty games have no trump; a player who cannot follow suit must discard a penalty card if they hold one. In Kupa almaz (no hearts) and Rıfkı (no king of hearts), hearts may not be led until a heart has been played, unless a player holds only hearts. Once every penalty card has appeared, the deal ends early and the remaining cards are not played. If a player takes 10 or more tricks in a trump game, they have made King and the match ends at once; that deal\'s points do not count, the previous totals stand, and the King maker alone is counted as out.\nScoring:\nPenalty games score negative points and trump games positive points. In El almaz (no tricks) each trick taken is −50; in Kupa almaz each heart taken is −30; in Erkek almaz each King and Jack taken is −60; in Kız almaz each Queen taken is −100; in Rıfkı taking the King of hearts is −320; in Son iki each of the last two tricks is −180. In a trump game every trick taken is +50. With these values the six penalties played twice total −5200 and the eight trump deals total +5200, so the four players\' scores always add up to zero. Point values can be changed in the setup Points settings; the balance check follows the configured values.\nEnd of the Match:\nAfter twenty deals the match ends and the totals are compared. The player with the highest total wins; a tie shares first place. Players finishing on 0 or more are counted as out, and those on −10 or below as down; in between is neither (the threshold can also be set to below 0 in setup). Making King in a trump deal can end the match before the twenty deals are complete.';

  @override
  String get guideOkey101 =>
      'Objective:\n101 Okey is played by four players, either individually or in partnerships with players sitting opposite each other. Scores are penalty points: everyone scores at the end of each hand, and the player or team with the lowest total at the end of the match wins. The aim is to open your tiles onto the table and be the first to finish your hand.\nSetup and Deal:\nThe game uses 106 tiles: two each of the numbers 1 to 13 in red, yellow, blue and black, plus two false jokers. The starting player receives 22 tiles and the others 21 each. One tile is turned face up in the middle; this is the indicator. The tile one number higher than the indicator in the same colour is the okey (if the indicator is a 13, the okey is the 1 of that colour), and it can stand for any tile. The false jokers are not wild; each counts as the okey tile itself. The remaining tiles form the face-down stock in the middle.\nGameplay:\nOn your turn you draw a tile from the stock or take the tile discarded by the player on your left, then discard one tile. A player who has not opened yet may take the discard only if they open their hand in that same turn. To open, you lay down in a single turn either runs and sets totalling at least 101 points (at least three consecutive tiles of one colour, or at least three tiles of the same number in different colours) or at least 5 pairs; the two cannot be mixed. After opening, you may add tiles to the melds on the table. A player who opened with pairs cannot open runs, and may add only a limited number of tiles to pairs and melds. An okey lying in a meld can be taken by replacing it with the tile it stands for. A player who has opened and laid off all their tiles finishes the hand by discarding their last tile. Opening and finishing in a single turn before anyone else has opened is called finishing straight out (elden).\nScoring:\nFor a normal finish, the finisher scores −101. Finishing by discarding the okey, finishing as a pairs opener, or finishing straight out doubles the score: the finisher scores −202. Finishing with pairs and the okey, or straight out with the okey, scores −404. An opened player writes the sum of the numbers left in hand, a pairs opener writes twice that sum, and these amounts are multiplied by the finish multiplier (×2 or ×4). A player who never opened writes 202 for a normal finish, and 404 or 808 for multiplied finishes. A player who went for pairs but never opened writes a flat 202 (some tables apply 404 times the multiplier). In a straight-out finish everyone except the finisher writes 404, or 808 if the okey was discarded. Each okey left in an opened player\'s hand is an extra +101 penalty. At a penalty table, discarding a playable tile, discarding the okey, taking back your melds, and having an okey you laid off taken by another player each cost +101. In partnership play the finisher\'s partner scores 0; whether the partner also pays in a straight-out finish depends on the table.\nEnd of Hand and Match:\nA hand ends when a player finishes or the stock runs out. If the stock runs out there is no finisher; opened players write their remaining tiles and players who never opened write 202. The match ends after the agreed number of hands (usually 5, 7 or 11); the player or team with the lowest total wins.';

  @override
  String get guideClassicOkey =>
      'Objective:\nClassic Okey (plain Okey) is played by four players, either individually or in partnerships. The aim is to arrange all the tiles in your hand into runs and sets, or into seven pairs, and to finish the hand first. Tiles are not opened onto the table and nothing is laid off; everyone arranges their tiles on their own rack.\nSetup and Deal:\nThe game uses 106 tiles: two each of the numbers 1 to 13 in red, yellow, blue and black, plus two false jokers. The starting player receives 15 tiles and the others 14 each, and the starting player opens the game by discarding one tile without drawing. One tile is turned face up in the middle; this is the indicator. The tile one number higher than the indicator in the same colour is the okey (if the indicator is a 13, the okey is the 1 of that colour), and it can stand for any tile. The false jokers are not wild; each counts as the okey tile itself. The remaining tiles form the face-down stock in the middle.\nGameplay:\nOn your turn you draw a tile from the stock or take the tile discarded by the player on your left, then discard one tile. The valid arrangements are: at least three consecutive tiles of the same colour (a run; 12-13-1 is valid, 13-1-2 is not) and three or four tiles of the same number in different colours (a set). If all 14 tiles in your hand fit into these arrangements, you finish the hand by discarding your 15th tile. The 14 tiles may also be arranged as seven pairs (two tiles of the same colour and number); pairs and melds cannot be mixed. A player holding the twin of the indicator may show it on their first turn.\nScoring:\nEveryone usually starts with 20 points and scores only go down; the player who finishes the hand loses nothing. In a normal finish the other players lose 2 points. Finishing by discarding the okey, or finishing with seven pairs, makes them lose 4 points, and doing both makes them lose 8. A player who shows the indicator loses nothing, while everyone else loses 1 point. In partnership play, the partner of the finisher or of the player who showed the indicator loses nothing; the loss is charged once to the opposing team (the indicator penalty is likewise 1 point per team). At a coloured-Okey table, if the indicator is red or black, all losses in that hand are doubled.\nEnd of Hand and Match:\nIf the stock runs out and nobody finishes the hand, the hand is drawn; no finishing points are scored, but the indicator point still counts. The match ends when a player\'s score falls to zero or below, and the player or team with the highest score wins. If a fixed number of hands is played, the match ends after that many hands and the highest score again wins.';

  @override
  String get guideBatak =>
      'Objective:\nBatak is a trick-taking game about keeping your contract, played with a 52-card deck. Cards rank from high to low: ace, king, queen, jack, 10, 9, 8, 7, 6, 5, 4, 3, 2. Auction, Teams and Trump Spades are played by four players, Gömmeli by three. The aim is to take at least as many tricks as you bid and to finish the match with the highest total.\nSetup and Deal:\nIn the four-player game everyone is dealt 13 cards. In Auction and Teams Batak, players in turn bid a number higher than the previous bid or pass; a player who passes cannot bid again in that deal. A single bid is at least 5, a Teams bid at least 8 on behalf of the team, and at most 13; if everyone passes, the first speaker must take 4 tricks in the single game, or 7 on behalf of the team in Teams. The winning bidder chooses the trump suit and leads the first trick. In Teams Batak, players sitting opposite each other are partners and the partners\' tricks are added together. In Trump Spades there is no auction, trump is always spades, and everyone states how many tricks, between 1 and 13, they will take. In Gömmeli everyone is dealt 16 cards and 4 cards stay face down in the middle as the buried pile; bids run from 5 to 16, the winning bidder takes the buried cards into their hand, buries 4 cards, and then chooses trump.\nGameplay:\nIf you hold a card of the suit led, you must play that suit; if you can beat the highest card on the table, you must play a higher card. If you have none of the suit led, you must play a trump; if a trump is already on the table and you hold a higher trump, you must overtrump. If you have neither the suit led nor a trump, you may play any card. Trump may not be led until it is broken, that is, until the first trump has been played to a trick; if you hold only trumps, you may lead trump. The trick is won by the highest trump played, or if there is none, by the highest card of the suit led, and the winner leads the next trick. A deal lasts 13 tricks, or 16 in Gömmeli.\nScoring:\nThe scoring profile is chosen before the game starts. In the tricks-as-is profile, a bidder who makes the contract scores the tricks taken, a bidder who fails scores minus the bid, and the others score the tricks they took. In the ten-times profile, a bidder who makes the contract scores 10 × bid plus 1 for each overtrick, a bidder who fails scores −10 × bid, and the others score 1 or 10 points per trick taken, depending on the table. Many tables also play the side bust: a non-bidder who takes no tricks, a player who takes fewer than 2 tricks in Gömmeli, or a team that takes no tricks in total in Teams, goes bust by the bid. In Teams, the team\'s score is written for both partners. In Trump Spades, a player who makes their contract scores 10 × contract plus 1 per overtrick, and a player who takes fewer scores −10 × contract; at many tables, taking 3 or more tricks over the contract also busts.\nEnd of Game and Match:\nA match usually lasts 11 deals; a short match is 7 deals, or a target score is agreed in advance. At the end, the player with the highest total wins, or in Teams the team with the highest score. If first place is tied, one more deal is played.';

  @override
  String get guidePisti =>
      'Objective:\nPişti is a card-collecting game played with a 52-card deck by two players, or by four players in partnerships sitting opposite each other. The aim is to collect the pile on the table to win the valuable cards and piştis, and to finish the match with the highest total. Only the rank of a card matters, not its suit.\nSetup and Deal:\nThe dealer places four cards in the middle, three face down and the top one face up. If the face-up card is a jack, it is put back into the deck and a new card is turned up instead. Then four cards are dealt to each player. When everyone\'s hand is empty, four more cards are dealt from the deck; no new card is placed on the table. A hand is completed in six deals in the single game and three deals in the partnership game. The dealer changes every hand.\nGameplay:\nThe player whose turn it is plays one card from their hand onto the pile. If the card played is the same rank as the top card of the pile, that player takes the whole pile. A jack takes the pile whatever the top card is; a jack played onto an empty table takes nothing and starts a new pile. A card that does not take the pile stays on top and the turn passes to the next player. The three face-down cards in the middle go to the side that first takes the pile. At the end of the hand, the cards left on the table go to the side that last took the pile. In the partnership game, the cards and piştis collected by the partners are counted together.\nScoring:\nTaking a single card on the table with a card of the same rank is a pişti and is worth 10 points. If the single card is a jack and it is taken with a jack, that is a jack pişti and gives 20 points. Taking a single card with a jack does not count as a pişti; only the cards are collected. At the end of the hand, each ace is worth 1, each jack 1, the two of clubs 2, and the ten of diamonds 3 points. The side that collected the most cards scores 3 points; if the cards are equal, 26-26 in the single game, nobody scores these points. So, apart from piştis, a total of 16 points is shared in every hand; piştis are added on top of this total.\nEnd of Game and Match:\nA match is usually played to 101 points; 51 or 151 points can also be chosen. At the end of a hand, the side that has reached the target and has the highest total wins the match. If both sides pass the target in the same hand, the higher total wins; if the totals are equal, one more hand is played.';

  @override
  String get guideTavla =>
      'Objective:\nBackgammon is played by two players. Each player moves their 15 checkers around the board toward their home board, then bears them off the board. The first player to bear off all their checkers wins the game; in a match, the first player to reach the agreed point target wins the match.\nSetup:\nThe board has 24 points in four quarters of six; the raised strip in the middle is the bar. Each player numbers the points from their own side: points 1-6 form their home board. Place 2 checkers on your 24-point, 5 on your 13-point, 3 on your 8-point and 5 on your 6-point; your opponent sets up the mirror image, moving in the opposite direction. In international play each player rolls one die and the higher roller plays both numbers as the opening move; ties are re-rolled. In traditional Turkish tavla, the higher roller rolls both dice again for the first move.\nGameplay:\nOn your turn, roll two dice. Each die is a separate move; the numbers may be played with the same checker or two different checkers, but with one checker the intermediate point must also be open. A checker may land on an empty point, on your own checkers, or on a single opposing checker. A point with two or more opposing checkers is blocked. Doubles are played four times. Dice must be used if legally possible: play both if you can; if only one can be played, play it; if either can be played but not both, play the higher number. If neither can be played, your turn ends. Landing on a single opposing checker hits it and sends it to the bar. A player with a checker on the bar must re-enter it into the opponent\'s home board, on the point matching a die, before moving any other checker. Bearing off begins once all 15 checkers are in your home board. A die bears off a checker from the matching point; if that point is empty, make a legal move inside the home board, and if no checker sits on a higher point, bear off from your highest occupied point. If a checker is hit while bearing off, it must return home before you can bear off again.\nScoring:\nIf the loser has borne off at least one checker, a normal win scores 1 point. If the loser has borne off none, it is a gammon worth 2 points. If the loser has borne off none and still has a checker on the bar or in the winner\'s home board, it is a backgammon (katmerli mars) worth 3 points. The doubling cube shows the value of the game and starts at 1. Before rolling, the player to move may offer to double. If the opponent passes, they lose the game at the value before the double; if they take, play continues for twice the value and the cube passes to them. Only the cube owner may offer the next double; the cube can reach 2, 4, 8, 16, 32 and 64. Points scored equal the win type multiplied by the cube value. Traditional Turkish tavla has no cube, no backgammon and no Crawford rule; a game is worth at most 2 points. In the app, new games default to traditional; the modern format with the cube can be selected in setup.\nEnd of Game and Match:\nThe game ends when a player bears off their fifteenth checker or the opponent passes a double, and the winner scores the points. A match is usually played to an odd target such as 3, 5, 7 or 11 points; reaching or passing the target wins the match, and excess points do not carry over. Under the Crawford rule, when a player first reaches one point short of the target, the next single game is played without the cube; the cube then returns. If both players are one point short, the cube is dead, because the winner of the game also wins the match.';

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
  String get backupExport => 'Export';

  @override
  String get backupImport => 'Import';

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
  String get backupTooLarge => 'File is too large (max 10 MB).';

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
  String get backupImportConfirm =>
      'Current data will be deleted and the backup loaded. Are you sure?';

  @override
  String get settingsFeedback => 'Suggestions & Feedback';

  @override
  String get settingsPrivacy => 'Privacy Policy';

  @override
  String get settingsAbout => 'About';

  @override
  String versionLabel(Object version) {
    return 'Version $version';
  }

  @override
  String get privacyOpenFailed => 'Could not open the link.';

  @override
  String get feedbackTitle => 'Suggestions & Feedback';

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
  String get feedbackMessageRequired => 'Please write a message';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSuccess => 'Thank you!';

  @override
  String get feedbackSuccessDesc => 'Your feedback has been sent.';

  @override
  String get feedbackError =>
      'Could not send the message. Check your connection and try again.';

  @override
  String get feedbackSendEmail => 'Send by email';

  @override
  String get feedbackEmailFailed => 'Could not open the email app.';

  @override
  String feedbackSubject(Object category) {
    return 'Çetele feedback: $category';
  }

  @override
  String get scoreSettings => 'Score settings';

  @override
  String get setupIncompatibleMode =>
      'The selected mode is incompatible with the player count. Change the mode or return to player selection.';

  @override
  String get handsCount => 'Number of hands';

  @override
  String get lossRule => 'Loser rule';

  @override
  String get lossLast1 => 'Last 1';

  @override
  String get lossLast2 => 'Last 2';

  @override
  String get penaltyPoints => 'Penalty points';

  @override
  String get pairsNotOpenRule => 'Pairs not opened rule';

  @override
  String get ruleFlat => 'Flat';

  @override
  String get ruleMultiplied => 'Multiplied';

  @override
  String get deckOutRule => 'Deck runs out';

  @override
  String get deckFull => 'Full penalty';

  @override
  String get deckHalf => 'Half penalty';

  @override
  String get deckCancel => 'Cancel hand';

  @override
  String get kafaRule => 'Kafa';

  @override
  String get optionOn => 'On';

  @override
  String get optionOff => 'Off';

  @override
  String get eldenPartner => 'Partner on hand finish';

  @override
  String get partnerPenalty => 'Gets penalty';

  @override
  String get partnerZero => 'Scores 0';

  @override
  String get finisherPoints => 'Finisher points';

  @override
  String get notOpenPoints => 'Not opened points';

  @override
  String get jokerLeftPoints => 'Joker left points';

  @override
  String get endMode => 'Ending';

  @override
  String get endRace => 'Race';

  @override
  String get endFixedHands => 'Fixed hands';

  @override
  String get endTarget => 'Target score';

  @override
  String get endFree => 'Free';

  @override
  String get endValue => 'End value';

  @override
  String get startPoints => 'Starting points';

  @override
  String get dropProfile => 'Drop profile';

  @override
  String get optionCustom => 'Custom';

  @override
  String get dropBase => 'Drop base';

  @override
  String get indicator => 'Indicator';

  @override
  String get teamScoring => 'Team scoring';

  @override
  String get teamTotalScoring => 'Team total';

  @override
  String get individualScoring => 'Individual';

  @override
  String get indicatorPoints => 'Indicator points';

  @override
  String get scoringProfile => 'Scoring profile';

  @override
  String get profileElKadar => 'Per trick';

  @override
  String get profileX10 => 'x10';

  @override
  String get zeroPenalty => 'Side bust';

  @override
  String get zeroMode => 'Side bust scoring';

  @override
  String get zeroBid => 'Bid amount';

  @override
  String get zeroFixed => 'Fixed points';

  @override
  String get zeroOff => 'None';

  @override
  String get kozSoz => 'Contract koz match';

  @override
  String get kozOver => 'Over-contract penalty';

  @override
  String get teamDefenderScoring => 'Defending team scoring';

  @override
  String get othersPerTrick => 'Others per trick';

  @override
  String get zeroFixedPoints => 'Fixed side bust points';

  @override
  String get kingFirstFourPenalty => 'No trump in first 4 hands';

  @override
  String get kingBatanRule => 'Bust threshold';

  @override
  String get batanMinus10 => '-10 and below';

  @override
  String get batanBelowZero => 'Below 0';

  @override
  String get kingThreshold => 'King making trick threshold';

  @override
  String get pointsSuffix => 'points';

  @override
  String get pistiPoints => 'Pişti points';

  @override
  String get pistiValePoints => 'Jack pişti points';

  @override
  String get pistiAcePoints => 'Ace points';

  @override
  String get pistiJackPoints => 'Jack points';

  @override
  String get pistiSinek2Points => '2 of clubs points';

  @override
  String get pistiKaro10Points => '10 of diamonds points';

  @override
  String get pistiMostCardsPoints => 'Most cards points';

  @override
  String get tavlaPreset => 'Backgammon rules';

  @override
  String get presetTraditional => 'Traditional';

  @override
  String get presetModern => 'Modern';

  @override
  String get cube => 'Doubling cube';

  @override
  String get katmerli => 'Katmerli';

  @override
  String get crawford => 'Crawford';

  @override
  String get tavlaNormalPoints => 'Normal points';

  @override
  String get tavlaMarsPoints => 'Mars points';

  @override
  String get tavlaKatmerliPoints => 'Katmerli points';

  @override
  String get customGames => 'Custom games';

  @override
  String get createCustomGame => 'Create custom game';

  @override
  String get customGameName => 'Game name';

  @override
  String get customNameRequired => 'Game name is required.';

  @override
  String get noCustomGames => 'No custom games yet.';

  @override
  String get minPlayers => 'Minimum players';

  @override
  String get maxPlayers => 'Maximum players';

  @override
  String get winnerDirection => 'Winner';

  @override
  String get winnerHigh => 'Highest score';

  @override
  String get winnerLow => 'Lowest score';

  @override
  String get startingScore => 'Starting score';

  @override
  String get quickButtons => 'Quick buttons';

  @override
  String get penaltyPresets => 'Penalty presets';

  @override
  String get presetLabel => 'Label';

  @override
  String get presetPoints => 'Points';

  @override
  String get addPreset => 'Add row';

  @override
  String get deleteCustomGame => 'Delete custom game';

  @override
  String get deleteCustomGameConfirm =>
      'Delete this custom game definition? Started games are not affected.';

  @override
  String playerRange(int min, int max) {
    return '$min–$max players';
  }

  @override
  String get customSetupSummary =>
      'Definition options cannot be changed during setup.';

  @override
  String selectionOrder(int order) {
    return 'Selection order $order';
  }

  @override
  String get totalsTitle => 'Totals';

  @override
  String get inHandPenalties => 'In-Hand Penalties';

  @override
  String get delete => 'Delete';

  @override
  String get penaltyDeleteTitle => 'Delete penalty?';

  @override
  String penaltyDeleteConfirm(String label, int points) {
    return 'The $label penalty ($points points) will be deleted.';
  }

  @override
  String get penaltyIslekTas => 'Working Tile Discard';

  @override
  String get penaltyOkeyAtma => 'Joker Discard';

  @override
  String get penaltyGeriToplama => 'Taking Back Opened Tiles';

  @override
  String get penaltyOkeyAlinmasi => 'Your Joker Taken';

  @override
  String get penaltyElGosterme => 'Showing Hand';

  @override
  String get penaltyIslerAtma => 'Tile Discard';

  @override
  String get speakerBonusTitle => 'Speaker Bonus';

  @override
  String kingSelector(String name) {
    return 'Selector: $name';
  }

  @override
  String kingTaker(String name) {
    return 'Caller: $name';
  }

  @override
  String kingUnitPoints(int points) {
    return 'Unit: $points points';
  }

  @override
  String get kingCountsHint => 'Enter how many tricks/cards each player took';

  @override
  String kingRightsChoice(String name, int penalties, int trumps) {
    return '$name — Penalty games left: $penalties, Trump games left: $trumps';
  }

  @override
  String kingRightsFixed(String name, int count) {
    return '$name — trump rounds left: $count/2';
  }

  @override
  String leaderGap(String name, int gap) {
    return 'Leader: $name · Gap: $gap';
  }

  @override
  String get homeTagline => 'Scorebook · Tally Night';

  @override
  String get homeNewGameSub => 'Choose a game and start';

  @override
  String get homeHistorySub => 'Completed games';

  @override
  String get homeStatisticsSub => 'Player and game statistics';

  @override
  String get homeSettingsSub => 'Language, theme and app settings';

  @override
  String get toolsSubtitle => 'Dice, coin flip, timer and name picker';

  @override
  String homeFooter(String arg1) {
    return 'Tally Night · Scorebook v$arg1';
  }

  @override
  String playersRegistered(int arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 players registered',
      one: '$arg1 player registered',
    );
    return '$_temp0';
  }

  @override
  String get playersSearchHint => 'Search players';

  @override
  String get shareColumnPlayer => 'PLAYER';

  @override
  String get shareColumnScore => 'SCORE';

  @override
  String shareWinnerFormat(String arg1) {
    return 'Winner: $arg1';
  }

  @override
  String get shareFooter => 'Çetele · Tally Night';

  @override
  String get shareChooserTitle => 'Share score';

  @override
  String get appName => 'Çetele - Tally Night';

  @override
  String get loadingContentDescription => 'Loading Çetele';

  @override
  String get homeNewGame => 'New Game';

  @override
  String get homeContinueGame => 'Continue Game';

  @override
  String homeOtherActiveGames(int arg1) {
    return 'Other games in progress ($arg1)';
  }

  @override
  String get homeExpandOtherGames => 'Show other games';

  @override
  String get homeCollapseOtherGames => 'Hide other games';

  @override
  String get homePlayers => 'Players';

  @override
  String get homeHistory => 'Game History';

  @override
  String get homeStatistics => 'Statistics';

  @override
  String get homeSettings => 'Settings';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonOk => 'OK';

  @override
  String get playersTitle => 'Players';

  @override
  String get playersAdd => 'Add Player';

  @override
  String get playersEditTitle => 'Edit Player';

  @override
  String get playersEmptyTitle => 'No players yet';

  @override
  String get playersEmptySub => 'Start by adding your first player.';

  @override
  String get playersNoResultTitle => 'No results found';

  @override
  String get playersNoResultSub => 'No players match your search.';

  @override
  String get fieldFirstName => 'First name';

  @override
  String get fieldLastName => 'Last name (optional)';

  @override
  String get playerNameRequired => 'First name is required';

  @override
  String get playerDuplicate => 'This player is already registered';

  @override
  String playerDeleteTitle(String arg1) {
    return 'Remove $arg1?';
  }

  @override
  String get playerDeleteConfirm =>
      'The player will be removed from the list; their past games and statistics will be kept. You can add a new player with the same name.';

  @override
  String get playerRemoveAction => 'Remove';

  @override
  String get gamesTitle => 'New Game';

  @override
  String get gamesSubtitle => 'Choose the game you want to play';

  @override
  String get gamesComingSoon => 'Coming Soon';

  @override
  String get gamesComingSoonMsg => 'This game is coming very soon.';

  @override
  String get gameKut => 'Amerikano (Küt)';

  @override
  String get gameKutSub => 'Score tracking with series and tasks';

  @override
  String get gameKing => 'King';

  @override
  String get gameKingSub => 'Penalties and trumps · 20 hands';

  @override
  String get game101 => '101 Okey';

  @override
  String get game101Sub => 'Single and teams · penalties and finishes';

  @override
  String get gameOkey => 'Classic Okey';

  @override
  String get gameOkeySub => 'Fixed hands or race to zero';

  @override
  String get gameBatak => 'Batak';

  @override
  String get gameBatakSub => 'Contract, teams and Trump Spades';

  @override
  String get gamePisti => 'Pişti';

  @override
  String get gamePistiSub => 'Race to target with pisti and card points';

  @override
  String get gameTavla => 'Backgammon';

  @override
  String get gameTavlaSub => 'Match tracking with gammon and cube';

  @override
  String get gameCustom => 'Custom Game';

  @override
  String get gameCustomSub => 'Build your own scoreboard';

  @override
  String get historyTitle => 'Game History';

  @override
  String get historyEmptyTitle => 'No completed games yet';

  @override
  String get historyEmptySub => 'Played games will be listed here.';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get statisticsEmptyTitle => 'No statistics yet';

  @override
  String get statisticsEmptySub => 'Statistics will appear here as you play.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSoundSub => 'Score and penalty sounds';

  @override
  String get settingsVibrationSub => 'Haptic feedback';

  @override
  String get settingsKeepScreen => 'Keep Screen On';

  @override
  String get settingsKeepScreenSub => 'Screen will not dim during games';

  @override
  String settingsVersion(String arg1) {
    return 'Version $arg1';
  }

  @override
  String get homeContinueTitle => 'Game in Progress';

  @override
  String get homeContinueSub => 'Continue your unfinished Küt game';

  @override
  String kutSeriesFormat(int arg1) {
    return 'Series $arg1';
  }

  @override
  String get kutDetails => 'Details';

  @override
  String get kutSelectPlayersTitle => 'Select Players';

  @override
  String kutMinPlayers(int arg1) {
    return 'Select at least 2 players to play ($arg1 selected)';
  }

  @override
  String get kutSetupTitle => 'Amerikano Setup';

  @override
  String get kutSetupSeries => 'Game Series';

  @override
  String get kutSetupMode => 'Game Mode';

  @override
  String get kutModeSelectable => 'Selectable';

  @override
  String get kutModeSelectableSub => 'The speaker picks a task each round';

  @override
  String get kutModeSequential => 'Sequential';

  @override
  String get kutModeSequentialSub => 'Tasks follow the series order';

  @override
  String kutSeriesDetailsTitle(String arg1, String arg2) {
    return 'Series Details — $arg1 ($arg2)';
  }

  @override
  String get kutSeriesDetailsNote =>
      'Total game count includes Finish From Hand, which is always the final game.';

  @override
  String get kutSeatOrderTitle => 'Seat Order';

  @override
  String get kutSeatOrderSub =>
      'Reorder players with the arrow buttons or shuffle randomly.';

  @override
  String get kutFirstSpeakerTitle => 'First Speaker';

  @override
  String get kutFirstSpeakerSub => 'Choose who starts the game.';

  @override
  String get kutReadyTitle => 'Game Ready';

  @override
  String get kutReadySeries => 'Series';

  @override
  String get kutReadyMode => 'Mode';

  @override
  String kutReadyPlayers(int arg1) {
    return 'Players ($arg1)';
  }

  @override
  String get kutReadyFirstSpeaker => 'First speaker';

  @override
  String get kutOn => 'On';

  @override
  String get kutOff => 'Off';

  @override
  String get kutMoveUp => 'Move up';

  @override
  String get kutMoveDown => 'Move down';

  @override
  String get kutStartGame => 'Start Game';

  @override
  String get kutContinue => 'Continue';

  @override
  String kutRoundFormat(int arg1, int arg2) {
    return 'Game $arg1 / $arg2';
  }

  @override
  String get kutTaskTitle => 'Task';

  @override
  String get kutTaskNotSelected => 'No task selected';

  @override
  String get kutTaskSelectFirst => 'Pick the task to play first.';

  @override
  String get kutSpeaker => 'Speaker';

  @override
  String get kutLeader => 'Leader';

  @override
  String get kutSelectTask => 'Pick Task';

  @override
  String get kutEnterScores => 'Enter Scores';

  @override
  String get kutAddPenalty => 'Add Penalty';

  @override
  String get kutAddPenaltyTo => 'Penalty for whom?';

  @override
  String get kutPenaltyIsler => 'Tile Discard';

  @override
  String kutPenaltyPointsFormat(int arg1) {
    return '$arg1 points';
  }

  @override
  String kutPenaltyChipFormat(int arg1) {
    return 'Penalty: $arg1';
  }

  @override
  String get kutTaskSelectionTitle => 'Task Selection';

  @override
  String kutTaskSelectionSub(String arg1) {
    return '$arg1 will pick a task';
  }

  @override
  String get kutSpecialGames => 'Special Games';

  @override
  String get kutLockedFinal => 'Always the final game';

  @override
  String get kutScoreEntryTitle => 'Score Entry';

  @override
  String get kutScoreEntrySub =>
      'Enter 0 for the player who finished. Everyone counts their own remaining cards and announces the total.';

  @override
  String get kutFinishedQuick => 'Finished';

  @override
  String get kutScoreEntryError => 'Enter a valid score for every player.';

  @override
  String get kutResultTitle => 'Round Result';

  @override
  String get kutTotalPoints => 'Total';

  @override
  String get kutFinishGame => 'Finish Game';

  @override
  String get kutWinnerTitle => 'Winner';

  @override
  String get kutTieTitle => 'Tie';

  @override
  String get kutFinalRanking => 'Final Ranking';

  @override
  String get kutHome => 'Home';

  @override
  String get kutRematch => 'New Game with Same Players';

  @override
  String get kutExitGame => 'Exit';

  @override
  String get kutTaskOneTripleSet => '1 Triple Set';

  @override
  String get kutTaskOneTripleRun => '1 Triple Run';

  @override
  String get kutTaskOneTripleSetOneTripleRun => '1 Triple Set + 1 Triple Run';

  @override
  String get kutTaskTwoTripleSets => '2 Triple Sets';

  @override
  String get kutTaskTwoTripleRuns => '2 Triple Runs';

  @override
  String get kutTaskTwoTripleSetsOneTripleRun => '2 Triple Sets + 1 Triple Run';

  @override
  String get kutTaskTwoTripleRunsOneTripleSet => '2 Triple Runs + 1 Triple Set';

  @override
  String get kutTaskTwoTripleRunsTwoTripleSets =>
      '2 Triple Runs + 2 Triple Sets';

  @override
  String get kutTaskThreeTripleSets => '3 Triple Sets';

  @override
  String get kutTaskThreeTripleRuns => '3 Triple Runs';

  @override
  String get kutTaskThreeTripleSetsOneTripleRun =>
      '3 Triple Sets + 1 Triple Run';

  @override
  String get kutTaskThreeTripleRunsOneTripleSet =>
      '3 Triple Runs + 1 Triple Set';

  @override
  String get kutTaskFourTripleSets => '4 Triple Sets';

  @override
  String get kutTaskFourTripleRuns => '4 Triple Runs';

  @override
  String get kutTaskOneFourSet => '1 Four Set';

  @override
  String get kutTaskOneFourRun => '1 Four Run';

  @override
  String get kutTaskOneFourSetOneFourRun => '1 Four Set + 1 Four Run';

  @override
  String get kutTaskOneFourSetOneTripleRun => '1 Four Set + 1 Triple Run';

  @override
  String get kutTaskOneFourRunOneTripleSet => '1 Four Run + 1 Triple Set';

  @override
  String get kutTaskTwoFourSets => '2 Four Sets';

  @override
  String get kutTaskTwoFourRuns => '2 Four Runs';

  @override
  String get kutTaskTwoFourSetsOneFourRun => '2 Four Sets + 1 Four Run';

  @override
  String get kutTaskTwoFourRunsOneFourSet => '2 Four Runs + 1 Four Set';

  @override
  String get kutTaskThreeFourSets => '3 Four Sets';

  @override
  String get kutTaskThreeFourRuns => '3 Four Runs';

  @override
  String get kutTaskOneFiveRun => '1 Five Run';

  @override
  String get kutTaskTwoFiveRuns => '2 Five Runs';

  @override
  String get kutTaskOneSixRun => '1 Six Run';

  @override
  String get kutTaskTwoSixRuns => '2 Six Runs';

  @override
  String get kutTaskOneSevenRun => '1 Seven Run';

  @override
  String get kutTaskOneEightRun => '1 Eight Run';

  @override
  String get kutTaskOneFiveRunOneFourSet => '1 Five Run + 1 Four Set';

  @override
  String get kutTaskOneSixRunOneFourSet => '1 Six Run + 1 Four Set';

  @override
  String get kutTaskOneSevenRunOneTripleSet => '1 Seven Run + 1 Triple Set';

  @override
  String get kutTaskOneEightRunOneTripleSet => '1 Eight Run + 1 Triple Set';

  @override
  String get kutTaskThreePairs => '3 Pairs';

  @override
  String get kutTaskFourPairs => '4 Pairs';

  @override
  String get kutTaskFivePairs => '5 Pairs';

  @override
  String get kutTaskSixPairs => '6 Pairs';

  @override
  String get kutTaskSevenPairs => '7 Pairs';

  @override
  String get kutTaskThreePairsOneTripleSet => '3 Pairs + 1 Triple Set';

  @override
  String get kutTaskThreePairsOneTripleRun => '3 Pairs + 1 Triple Run';

  @override
  String get kutTaskThreePairsOneFourSet => '3 Pairs + 1 Four Set';

  @override
  String get kutTaskThreePairsOneFourRun => '3 Pairs + 1 Four Run';

  @override
  String get kutTaskThreePairsOneFiveRun => '3 Pairs + 1 Five Run';

  @override
  String get kutTaskFourPairsOneTripleSet => '4 Pairs + 1 Triple Set';

  @override
  String get kutTaskFourPairsOneTripleRun => '4 Pairs + 1 Triple Run';

  @override
  String get kutTaskFourPairsOneFourSet => '4 Pairs + 1 Four Set';

  @override
  String get kutTaskFourPairsOneFourRun => '4 Pairs + 1 Four Run';

  @override
  String get kutTaskArabitis => 'Arabitiş';

  @override
  String get kutTaskFinalRound => 'Finish From Hand';

  @override
  String get kutCustomSeriesTitle => 'My Custom Series';

  @override
  String get kutCustomEmpty =>
      'No custom series yet. Create and save your own task set.';

  @override
  String get kutCustomCreateButton => 'New Custom Series';

  @override
  String get kutCustomCreateTitle => 'Create Custom Series';

  @override
  String get kutCustomNameHint => 'Set name';

  @override
  String get kutCustomNameRequired => 'Set name is required';

  @override
  String get kutCustomTasksHint =>
      'Tap tasks to add them in order. You can remove a task from the selected list.';

  @override
  String get kutCustomSelectedTasks => 'Selected Tasks';

  @override
  String get kutCustomNoTasks => 'No tasks added yet';

  @override
  String kutCustomSelectedCount(int arg1) {
    return '$arg1 tasks selected';
  }

  @override
  String get kutCustomSaved => 'Custom series saved';

  @override
  String kutCustomDeleteTitle(String arg1) {
    return 'Delete $arg1?';
  }

  @override
  String get kutCustomDeleteConfirm =>
      'This custom series will be permanently deleted.';

  @override
  String get kutCustomBadge => 'Custom';

  @override
  String genericHandFormat(int arg1) {
    return 'Hand $arg1';
  }

  @override
  String genericHandOfFormat(int arg1, int arg2) {
    return 'Hand $arg1 / $arg2';
  }

  @override
  String get genericNextHand => 'Next Hand';

  @override
  String get genericTeamA => 'Team 1';

  @override
  String get genericTeamB => 'Team 2';

  @override
  String get genericModeSingle => 'Single';

  @override
  String get genericModeTeams => 'Teams';

  @override
  String get genericEndTitle => 'Ending';

  @override
  String get genericEndTarget => 'Target Points';

  @override
  String get genericEndHands => 'Fixed Number of Hands';

  @override
  String genericPlayersNeeded(int arg1, int arg2, int arg3) {
    return 'Select between $arg1 and $arg2 players ($arg3 selected)';
  }

  @override
  String genericExactPlayersNeeded(int arg1, int arg2) {
    return 'Select exactly $arg1 players ($arg2 selected)';
  }

  @override
  String genericPlayersNeededOptions(String arg1, int arg2) {
    return 'Select $arg1 players ($arg2 selected)';
  }

  @override
  String get kingThresholdTitle => 'King-made threshold (tricks)';

  @override
  String get kingSectionEl => 'No Tricks';

  @override
  String get kingSectionKupa => 'No Hearts';

  @override
  String get kingSectionErkek => 'No Kings';

  @override
  String get kingSectionKiz => 'No Queens';

  @override
  String get kingSectionRifki => 'Rıfkı';

  @override
  String get kingSectionSoniki => 'Last Two';

  @override
  String get kingSectionKoz => 'Trump';

  @override
  String kingTakerFormat(String arg1) {
    return 'Caller: $arg1';
  }

  @override
  String kingCountsExpected(int arg1, int arg2) {
    return 'Total should be $arg1 (entered: $arg2)';
  }

  @override
  String get kingRifkiSelect => 'Player who took Rıfkı';

  @override
  String get kingSoniki12 => 'Took the 12th trick';

  @override
  String get kingSoniki13 => 'Took the 13th trick';

  @override
  String kingUnitPointsFormat(int arg1) {
    return 'Unit: $arg1 points';
  }

  @override
  String kingRightsFormat(String arg1, int arg2) {
    return '$arg1 — trump rounds left: $arg2/2';
  }

  @override
  String get kingMadeBanner => 'King made! Game over.';

  @override
  String get kingSumZeroOk => 'Totals balance out (0)';

  @override
  String get kingSumZeroWarn => 'Totals do not balance out';

  @override
  String get okey101HandsTitle => 'Number of Hands';

  @override
  String get okey101LossLast1 => 'Only the highest scorer loses';

  @override
  String get okey101LossLast2 => 'The two highest scorers lose';

  @override
  String get okey101QuickFinished => 'Finished (−101)';

  @override
  String get okey101QuickCannotOpen => 'Did Not Open (202)';

  @override
  String get okey101QuickCannotDouble => 'Did Not Open Pairs (202)';

  @override
  String get okey101FinishTypeTitle => 'Finish Type';

  @override
  String get okey101FinishNormal => 'Normal finish';

  @override
  String get okey101FinishOkey => 'Finish with joker';

  @override
  String get okey101FinishPairs => 'Pairs finish';

  @override
  String get okey101FinishPairsOkey => 'Pairs + joker finish';

  @override
  String get okey101FinishElden => 'From-hand (head) finish';

  @override
  String get okey101FinishEldenOkey => 'From-hand + joker finish';

  @override
  String get okey101StatusOpen => 'Opened';

  @override
  String get okey101StatusPairs => 'Opened pairs';

  @override
  String get okey101StatusNotopen => 'Did not open';

  @override
  String get okey101RemainingLabel =>
      'Remaining tile total (include the joker\'s number if left)';

  @override
  String get okey101JokerLeft => 'Jokers left in hand';

  @override
  String get okey101NoFinisher => 'No finisher (tiles ran out)';

  @override
  String get okeyClassicFinishPairs => 'Pairs finish';

  @override
  String get okeyClassicFinishPairsOkey => 'Pairs + joker finish';

  @override
  String get okeyEndFixed => 'Fixed Hands';

  @override
  String get okeyEndRace => 'Race to Zero';

  @override
  String get okeyFixedHandsTitle => 'Number of Hands';

  @override
  String get okeyStartPointsTitle => 'Starting Points';

  @override
  String get okeyDropProfileTitle => 'Drop Profile';

  @override
  String get okeyDrop12 => '1 / 2';

  @override
  String get okeyDrop24 => '2 / 4';

  @override
  String get okeyIndicatorTitle => 'Indicator (holder 0, others −1)';

  @override
  String get okeyIndicatorSelect => 'Who holds the indicator?';

  @override
  String get okeyFinisherTitle => 'Finisher';

  @override
  String get okeyNoFinisher => 'No finisher';

  @override
  String get okeyFinishNormal => 'Normal finish';

  @override
  String get okeyFinishOkey => 'Finish with joker';

  @override
  String okeyRemainingPoints(int arg1) {
    return 'Remaining: $arg1';
  }

  @override
  String get batakModeAuction => 'Auction (Single)';

  @override
  String get batakModeTeams => 'Teams';

  @override
  String get batakModeKozMaca => 'Trump Spades';

  @override
  String get batakModeGommeli => 'Gömmeli (3 players)';

  @override
  String get batakProfileTitle => 'Auction Scoring';

  @override
  String get batakProfileEl => 'Tricks taken as-is';

  @override
  String get batakProfileX10 => '10 times';

  @override
  String get batakZeroPenaltyTitle => 'Side Bust (zero tricks penalty)';

  @override
  String get batakBidderTitle => 'Auction Winner (Trump Bidder)';

  @override
  String get batakBidTitle => 'Bid Value';

  @override
  String get batakTrumpTitle => 'Trump';

  @override
  String get batakHandsTitle => 'Tricks Taken';

  @override
  String get batakMade => 'Bid made';

  @override
  String get batakFailed => 'Bid failed';

  @override
  String get batakPreviewTitle => 'Hand Score Preview';

  @override
  String get pistiTargetTitle => 'Target';

  @override
  String get pistiSingleHand => 'Single Hand';

  @override
  String get pistiVale => 'Jack Pişti';

  @override
  String get pistiAces => 'Ace Count';

  @override
  String get pistiJacks => 'Jack Count';

  @override
  String get pistiSinek2 => 'I have the 2 of Clubs';

  @override
  String get pistiKaro10 => 'I have the 10 of Diamonds';

  @override
  String get pistiMostCards => 'Most cards';

  @override
  String pistiSideScoreFormat(int arg1) {
    return 'Hand points: $arg1';
  }

  @override
  String get tavlaWinnerTitle => 'Winner';

  @override
  String get tavlaTypeNormal => 'Normal Game';

  @override
  String get tavlaTypeMars => 'Gammon';

  @override
  String get tavlaTypeKatmerli => 'Backgammon';

  @override
  String get tavlaCubeTitle => 'Doubling Cube';

  @override
  String get tavlaCubeOn => 'Cube enabled';

  @override
  String get tavlaKatmerliTitle => 'Backgammon';

  @override
  String get tavlaPresetTitle => 'Game format';

  @override
  String get tavlaPresetTraditional => 'Traditional';

  @override
  String get tavlaPresetModern => 'Modern';

  @override
  String get tavlaPresetCustom => 'Custom';

  @override
  String get tavlaPresetHint =>
      'Traditional: no cube, backgammon or Crawford (game 1, gammon 2). Modern: all three on. Use the options below for house-rule mixes.';

  @override
  String get tavlaTypeDrop => 'Pass (drop)';

  @override
  String get tavlaDropHint =>
      'The player who passes loses a normal game at the cube value before the double. Select the doubler as winner.';

  @override
  String get tavlaDropCubeTitle => 'Cube value before the double';

  @override
  String get tavlaDeadCubeNote =>
      'Dead cube game: both players are at match point, the doubling cube cannot be used.';

  @override
  String get pistiPointsTitle => 'Pişti points';

  @override
  String get pistiValePointsTitle => 'Jack pişti points';

  @override
  String get pistiAcePointsTitle => 'Ace points';

  @override
  String get pistiJackPointsTitle => 'Jack points';

  @override
  String get pistiSinek2PointsTitle => '2 of clubs points';

  @override
  String get pistiKaro10PointsTitle => '10 of diamonds points';

  @override
  String get pistiMostCardsPointsTitle => 'Most cards points';

  @override
  String get tavlaNormalPointsTitle => 'Normal game points';

  @override
  String get tavlaMarsPointsTitle => 'Gammon points';

  @override
  String get tavlaKatmerliPointsTitle => 'Backgammon points';

  @override
  String get tavlaKatmerliOn => 'Backgammon enabled';

  @override
  String tavlaPointsFormat(int arg1) {
    return '+$arg1 points';
  }

  @override
  String get customGamesTitle => 'My Custom Games';

  @override
  String get customGameCreateTitle => 'Create Custom Game';

  @override
  String get customGameNameHint => 'Game name';

  @override
  String get customGameNameRequired => 'Game name is required';

  @override
  String get customGameEmpty =>
      'No custom games yet. Build your own scoreboard and save it.';

  @override
  String get customGameCreateButton => 'New Custom Game';

  @override
  String get customGameMinPlayers => 'Min players';

  @override
  String get customGameMaxPlayers => 'Max players';

  @override
  String get customGameWinnerHigh => 'Winner: highest points';

  @override
  String get customGameWinnerLow => 'Winner: lowest points';

  @override
  String get customGameStartPoints => 'Starting points';

  @override
  String get customGameQuickTitle => 'Quick Score Buttons';

  @override
  String get customGamePenaltiesTitle => 'In-Hand Penalty Buttons';

  @override
  String get customGameQuickHint => 'Label and value';

  @override
  String get customGameDeleteConfirm =>
      'This custom game will be permanently deleted.';

  @override
  String customGamePlayersRangeFormat(int arg1, int arg2) {
    return '$arg1–$arg2 players';
  }

  @override
  String get customGameBadge => 'Custom Game';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyNoRounds => 'No round records';

  @override
  String get statsPlayersTitle => 'Player Statistics';

  @override
  String statsPlayedFormat(int arg1) {
    return 'Played: $arg1';
  }

  @override
  String statsWinsFormat(int arg1) {
    return 'Wins: $arg1';
  }

  @override
  String statsAvgFormat(String arg1) {
    return 'Avg points: $arg1';
  }

  @override
  String statsMinmaxFormat(int arg1, int arg2) {
    return 'Best: $arg1 · Worst: $arg2';
  }

  @override
  String get statsEmptySub =>
      'Statistics will appear here as games are finished.';

  @override
  String get genericSetupTitle => 'Setup';

  @override
  String get genericStartGame => 'Start Game';

  @override
  String get genericSaveHand => 'Save Hand';

  @override
  String get genericFinishNow => 'Finish Game';

  @override
  String get genericTotalsTitle => 'Totals';

  @override
  String get genericModeTitle => 'Mode';

  @override
  String get genericNone => 'None';

  @override
  String get genericRematch => 'Rematch';

  @override
  String get genericHomeButton => 'Home';

  @override
  String get genericGameNotFound => 'No game in progress was found.';

  @override
  String get genericLoadError => 'The game could not be loaded. Try again.';

  @override
  String get genericRetry => 'Retry';

  @override
  String get genericResumeTitle => 'Game in Progress';

  @override
  String get genericPenaltyTitle => 'In-Hand Penalties';

  @override
  String get genericSelectWinnerTitle => 'Select Winner';

  @override
  String get genericHandSaved => 'Hand saved';

  @override
  String get customGameQuickValueHint => 'Value (+50 / -10)';

  @override
  String get customGameEndNone => 'Free (no ending)';

  @override
  String get customGameAddRow => 'Add Row';

  @override
  String historyWinnersFormat(String arg1) {
    return 'Winner: $arg1';
  }

  @override
  String get settingsFeedbackSub =>
      'Share your thoughts and suggestions with us';

  @override
  String get settingsPrivacySub => 'Read how your data is handled';

  @override
  String get feedbackSubtitle => 'Write your message and tap Send.';

  @override
  String get feedbackNameHint => 'Your name (optional)';

  @override
  String get feedbackMessageHint => 'Your message';

  @override
  String get feedbackNoMailApp => 'No email app found on this device';

  @override
  String get homeActiveGames => 'Games in Progress';

  @override
  String get activeDeleteTitle => 'Delete this game?';

  @override
  String get activeDeleteConfirm =>
      'This unfinished game will be permanently deleted.';

  @override
  String get feedbackSending => 'Sending…';

  @override
  String get feedbackSentTitle => 'Message received';

  @override
  String get feedbackSentSub => 'Thanks for your feedback.';

  @override
  String get feedbackSendViaEmail => 'Send via email';

  @override
  String get feedbackRetry => 'Try again';

  @override
  String get feedbackPrivacyNote =>
      'Privacy: When you tap Send, your name (if provided), your message and device info (app version, platform version, device model, language) are sent to us. Your game data stays on your device and is not sent.';

  @override
  String get commonUndo => 'Undo';

  @override
  String get genericUndoSavedHand => 'Undo Last Hand';

  @override
  String get undoConfirmMessage =>
      'The last saved hand will be deleted. Are you sure?';

  @override
  String genericLeaderGapFormat(String arg1, String arg2) {
    return 'Leader: $arg1 · Gap: $arg2';
  }

  @override
  String genericDealerFormat(String arg1) {
    return 'Dealer: $arg1';
  }

  @override
  String get shareScoreTitle => 'Share Score';

  @override
  String get kingModeTitle => 'King Mode';

  @override
  String get kingModeFixed => 'Fixed Sequence';

  @override
  String get kingModeChoice => 'Choice';

  @override
  String get kingMadeRuleTitle => 'King Made Rule';

  @override
  String get kingOut => 'Survived';

  @override
  String get kingIn => 'Bankrupt';

  @override
  String get kingChooseSection => 'Choose Section';

  @override
  String kingSelectorFormat(String arg1) {
    return 'Selector: $arg1';
  }

  @override
  String get kingTrumpTitle => 'Trump Suit';

  @override
  String get kingFirstFourTitle => 'First 4 deals penalty only';

  @override
  String get kingBatanTitle => 'Bankrupt threshold';

  @override
  String get kingBatanMinus10 => '−10 or below';

  @override
  String get kingBatanBelowZero => 'Below 0';

  @override
  String get kingBetween => 'In between';

  @override
  String kingSectionPlayedFormat(String arg1, int arg2) {
    return '$arg1 ($arg2/2)';
  }

  @override
  String get kingCountsMismatchTitle => 'Total does not match';

  @override
  String get kingSaveAnyway => 'Save anyway';

  @override
  String kingSumOkFormat(int arg1) {
    return 'Totals match the expected sum ($arg1)';
  }

  @override
  String kingSumWarnFormat(int arg1, int arg2) {
    return 'Totals do not match the expected sum (expected: $arg1, total: $arg2)';
  }

  @override
  String get kingElPointsTitle => 'No Tricks (per trick)';

  @override
  String get kingKupaPointsTitle => 'No Hearts (per heart)';

  @override
  String get kingErkekPointsTitle => 'No Kings (per card)';

  @override
  String get kingKizPointsTitle => 'No Queens (per queen)';

  @override
  String get kingRifkiPointsTitle => 'Rıfkı (player who takes it)';

  @override
  String get kingSonikiPointsTitle => 'Last Two (per trick)';

  @override
  String get kingKozPointsTitle => 'Trump (per trick)';

  @override
  String batakZeroFixed(int arg1) {
    return 'Fixed (−$arg1)';
  }

  @override
  String get batakZeroBid => 'Bid Amount';

  @override
  String get batakKozSozTitle => 'Trump Spades Contract';

  @override
  String get batakKozSozOn => 'Contract';

  @override
  String get batakKozSozOff => 'No Contract (Tricks×10)';

  @override
  String get batakContractTitle => 'Your contract';

  @override
  String get batakOverPenaltyTitle => '3+ Overtrick Penalty';

  @override
  String get batakThreePlayerHint =>
      'With 3 players, play Gömmeli (16 tricks).';

  @override
  String get batakOthersPerTrickTitle => 'Others (points per trick)';

  @override
  String get batakZeroFixedPointsTitle => 'Side bust (fixed penalty)';

  @override
  String get okey101PartnerZero => 'Partner (0 pts)';

  @override
  String get okey101StatusPairsNotopen => 'Did Not Open Pairs';

  @override
  String get okey101KafaTitle => 'Kafa Softening';

  @override
  String get okey101PenaltyPointsTitle => 'In-Hand Penalty Points';

  @override
  String get okeyDropCustom => 'Custom';

  @override
  String get okeyDropBaseTitle => 'Custom Drop (base)';

  @override
  String get pointsSettingsTitle => 'Point settings';

  @override
  String get okey101FinisherPointsTitle => 'Finisher points';

  @override
  String get okey101NotopenPointsTitle => 'Not-opened points';

  @override
  String get okey101JokerPointsTitle => 'Joker left penalty (per joker)';

  @override
  String get okey101PairsNotopenRuleTitle => 'Went for pairs, did not open';

  @override
  String get okey101PairsNotopenFlat => 'Flat 202 (no multiplier)';

  @override
  String get okey101PairsNotopenMultiplied => '404 × multiplier';

  @override
  String get okey101EldenPartnerTitle => 'Partner in straight-out finish';

  @override
  String get okey101EldenPartnerPenalty => 'Pays penalty';

  @override
  String get okey101EldenPartnerZero => 'Scores 0';

  @override
  String get okey101DeckOutTitle => 'If stock runs out, not-opened';

  @override
  String get okey101DeckOutFull => 'Writes 202';

  @override
  String get okey101DeckOutHalf => 'Writes 101';

  @override
  String get okey101DeckOutCancel => 'Hand cancelled';

  @override
  String get okeyDropPointsTitle => 'Normal finish drop';

  @override
  String get okeyIndicatorPointsTitle => 'Indicator penalty';

  @override
  String get tavlaTypeTitle => 'Game Type';

  @override
  String get tavlaCrawfordTitle => 'Crawford';

  @override
  String get tavlaCrawfordNote =>
      'Crawford game: the doubling cube cannot be used.';

  @override
  String get pistiCardsTaken => 'Cards Taken';

  @override
  String pistiMostCardsResult(String arg1) {
    return 'Most cards: $arg1';
  }

  @override
  String get pistiYes => 'Yes';

  @override
  String get pistiNo => 'No';

  @override
  String get pistiWarningTitle => 'Validation';

  @override
  String pistiWarnCards(int arg1) {
    return 'Card total is $arg1 (should be 52); enter both sides’ card counts.';
  }

  @override
  String get pistiWarnAceJack =>
      'Ace total exceeds 4, or jack total exceeds 4.';

  @override
  String get pistiWarnDuplicate =>
      'The 2 of clubs and 10 of diamonds must each belong to exactly one side; most cards cannot be marked for both.';

  @override
  String pistiWarnTotal(int arg1, int arg2) {
    return 'Points excluding pisti bonuses should total $arg1 (computed: $arg2).';
  }

  @override
  String get pistiWarnValeJacks =>
      'A side with a jack pişti must have collected 2 jacks per jack pişti.';

  @override
  String get pistiWarnCountRange =>
      'Counts are outside physical limits (at most 26 piştis and 2 jack piştis in total; cards taken cannot be fewer than the marked cards).';

  @override
  String get kutIslerPenaltyTitle => 'Tile Discard Penalty';

  @override
  String get kutCustomPoints => 'Custom points';

  @override
  String get kutSpeakerBonusTitle => 'Speaker Bonus';

  @override
  String get kutSpeakerBonusSub =>
      'Off by default. When on, the speaker scores minus the bonus for going out and plus the bonus for never opening; opening without going out means no bonus.';

  @override
  String kutSpeakerBonusEntryTitle(String arg1, int arg2) {
    return 'Speaker bonus — $arg1 (bonus $arg2)';
  }

  @override
  String kutSpeakerOutcomeFinished(int arg1) {
    return 'Went out (−$arg1)';
  }

  @override
  String get kutSpeakerOutcomeOpened => 'Opened, didn\'t go out';

  @override
  String kutSpeakerOutcomeNotOpened(int arg1) {
    return 'Never opened (+$arg1)';
  }

  @override
  String kutPlayerCountWarning(int arg1) {
    return 'Küt is usually played by 3-5 players; you can still continue with $arg1.';
  }

  @override
  String get kutTaskOneFiveRunOneTripleSet => '1 Five Run + 1 Triple Set';

  @override
  String get kutTaskOneSixRunOneTripleSet => '1 Six Run + 1 Triple Set';

  @override
  String get toolsTitle => 'Tools';

  @override
  String get toolsDiceTitle => 'Dice';

  @override
  String toolsDiceValueFormat(int arg1) {
    return 'Dice: $arg1';
  }

  @override
  String get toolsCoinTitle => 'Coin Flip';

  @override
  String get toolsCoinFlip => 'Flip';

  @override
  String get toolsCoinHeads => 'Heads';

  @override
  String get toolsCoinTails => 'Tails';

  @override
  String get toolsTimerTitle => 'Timer';

  @override
  String toolsTimerMinutesFormat(int arg1) {
    return '$arg1 min';
  }

  @override
  String get toolsTimerStart => 'Start';

  @override
  String get toolsTimerPause => 'Pause';

  @override
  String get toolsTimerReset => 'Reset';

  @override
  String get toolsNameTitle => 'Name Picker';

  @override
  String get toolsNameHint => 'Names (one per line)';

  @override
  String get toolsNamePick => 'Pick';

  @override
  String get toolsNameEmpty => 'Enter at least one name first.';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupSub => 'Save all your data as a JSON file or restore it';

  @override
  String get backupExportDone => 'Backup saved.';

  @override
  String get backupImportDone => 'Backup restored.';

  @override
  String backupImportSummary(int arg1, int arg2, int arg3, int arg4) {
    return 'Backup contains $arg1 players, $arg2 games ($arg3 in progress), and $arg4 round records.';
  }

  @override
  String get backupError => 'The operation failed.';

  @override
  String get historyEditTitle => 'Edit Hand';

  @override
  String get historyAuditTitle => 'Change History';

  @override
  String historyAuditFormat(
      String arg1, int arg2, String arg3, int arg4, int arg5) {
    return '$arg1 · Hand $arg2 · $arg3: $arg4 → $arg5';
  }

  @override
  String get playerProfileTitle => 'Player Profile';

  @override
  String profileGamesFormat(int arg1) {
    return 'Games: $arg1';
  }

  @override
  String profileWinsFormat(int arg1) {
    return 'Wins: $arg1';
  }

  @override
  String get profileNoGames => 'This player has no finished games.';

  @override
  String get profileHeadToHead => 'Head to Head';

  @override
  String profileH2hFormat(String arg1, int arg2, String arg3, int arg4) {
    return '$arg1: $arg2 — $arg3: $arg4';
  }

  @override
  String get guideKutBody =>
      'Goal:\nKüt, also known as Amerikano, is a rummy-style game in which every hand has a different opening contract. The aim is to complete that hand\'s contract, empty your hand before anyone else, and finish with the lowest total score after all hands. Every card left in your hand is a penalty point, so opening early and shedding expensive cards matters almost as much as going out.\nSetup and Deal:\nThe game is usually played by 3-5 players with two decks of cards plus jokers; tables use either 2 or 4 jokers. Each player is dealt 13 cards, one card is turned face up to start the discard pile, and the rest form the draw pile. The list of contracts is fixed in advance: for example one set of three, two runs of three, a set of four plus a run of four, or five to seven pairs, growing harder as the game goes on. In each hand the player whose turn it is to speak chooses one of the remaining contracts, and the speaking turn passes to the next player every hand. Some tables play with a bonus for the speaker: minus the bonus if they go out, plus the bonus if they never open. Whether a bonus applies, and how much it is, should be agreed before starting; in the app the speaker bonus is off by default and can be enabled in setup.\nGameplay:\nA küt is at least three cards of the same rank in different suits, such as three 7s. A seri is a run of at least three consecutive cards in the same suit, such as the 4-5-6 of hearts; an ace works in A-2-3 and Q-K-A but not in K-A-2. A çift is two identical cards from the two decks and only counts in pair contracts. A joker stands for any missing card. On your turn you draw one card from the deck or take the top card of the discard pile, play if you can, and end your turn by discarding one card. Nobody may open in the first round after the deal. Opening means laying down the contract\'s groups at exactly the required size, all at once; jokers may not be used in the opening groups, and no further cards may be added on the turn you open. From the next turn on, you may add cards to any group on the table, lay down new sets or runs, and take a joker from the table by replacing it with the real card it stands for. A player who has not opened may not add cards to the table. A player whose turn it is not may take a discarded card by also drawing a penalty card from the deck; this is usually allowed at most four times per hand. Discarding a card that could be added to a group on the table is a playable discard and costs 25 penalty points. A joker may not be discarded unless it is your last card.\nScoring:\nWhen a player discards their last card and goes out, the hand ends and that player scores 0. Everyone else scores the cards left in their hand: cards from 2 to 9 at face value, 10, Jack, Queen and King 10 each, Ace 11, and Joker 25. A player who never opened scores their whole hand. If the player who goes out discards a joker as their last card, everyone else\'s card points are doubled. Playable-discard penalties and any speaker bonus are added on top.\nEnd of the Game:\nEvery contract on the list is played once. The last hand is always Elden Bitiş, going out from the hand: without having opened before, a player discards one card and lays down all the rest at once as valid sets and runs. After the last hand the scores are totalled and the player with the lowest total wins. In case of a tie, first place is shared or the table plays one more hand.';

  @override
  String get guideKingBody =>
      'Goal:\nKing is a card game for four players, each playing for themselves, over 20 deals. In some deals the aim is to avoid taking unwanted cards or tricks (the penalty games); in others it is to take as many tricks as possible (the trump games). The player with the highest total after twenty deals wins.\nSetup and Deal:\nA single 52-card deck is used, with no jokers. Cards rank Ace, King, Queen, Jack, 10, 9, …, 2. Each player is dealt 13 cards; dealing, choosing and play all move counter-clockwise. The most common form is dejenere: in each deal the player whose turn it is looks at their hand, chooses what will be played, and leads the first card. Over the game each player chooses 3 penalty games and 2 trump games, making 12 penalty and 8 trump deals, 20 in total. Each of the six penalty games may be played at most twice in the whole game. At many tables only penalty games may be chosen in the first four deals; this rule can be turned off in setup. The player holding the 2 of diamonds chooses the first deal.\nGameplay:\nA trick is one round of four cards, one from each player; a deal consists of 13 tricks. You must follow suit if you can. The highest card of the suit led wins the trick; in a trump game the highest trump wins it. The winner of a trick leads the next one. In a trump game the chooser names the trump suit; a player who cannot follow suit must play a trump if they hold one. Penalty games have no trump; a player who cannot follow suit must discard a penalty card if they hold one. In Kupa almaz (no hearts) and Rıfkı (no king of hearts), hearts may not be led until a heart has been played, unless a player holds only hearts. Once every penalty card has appeared, the deal ends early and the remaining cards are not played. If a player takes 10 or more tricks in a trump game, they have made King and the match ends at once; that deal\'s points do not count, the previous totals stand, and the King maker alone is counted as out.\nScoring:\nPenalty games score negative points and trump games positive points. In El almaz (no tricks) each trick taken is −50; in Kupa almaz each heart taken is −30; in Erkek almaz each King and Jack taken is −60; in Kız almaz each Queen taken is −100; in Rıfkı taking the King of hearts is −320; in Son iki each of the last two tricks is −180. In a trump game every trick taken is +50. With these values the six penalties played twice total −5200 and the eight trump deals total +5200, so the four players\' scores always add up to zero. Point values can be changed in the setup Points settings; the balance check follows the configured values.\nEnd of the Match:\nAfter twenty deals the match ends and the totals are compared. The player with the highest total wins; a tie shares first place. Players finishing on 0 or more are counted as out, and those on −10 or below as down; in between is neither (the threshold can also be set to below 0 in setup). Making King in a trump deal can end the match before the twenty deals are complete.';

  @override
  String get guideOkey101Body =>
      'Objective:\n101 Okey is played by four players, either individually or in partnerships with players sitting opposite each other. Scores are penalty points: everyone scores at the end of each hand, and the player or team with the lowest total at the end of the match wins. The aim is to open your tiles onto the table and be the first to finish your hand.\nSetup and Deal:\nThe game uses 106 tiles: two each of the numbers 1 to 13 in red, yellow, blue and black, plus two false jokers. The starting player receives 22 tiles and the others 21 each. One tile is turned face up in the middle; this is the indicator. The tile one number higher than the indicator in the same colour is the okey (if the indicator is a 13, the okey is the 1 of that colour), and it can stand for any tile. The false jokers are not wild; each counts as the okey tile itself. The remaining tiles form the face-down stock in the middle.\nGameplay:\nOn your turn you draw a tile from the stock or take the tile discarded by the player on your left, then discard one tile. A player who has not opened yet may take the discard only if they open their hand in that same turn. To open, you lay down in a single turn either runs and sets totalling at least 101 points (at least three consecutive tiles of one colour, or at least three tiles of the same number in different colours) or at least 5 pairs; the two cannot be mixed. After opening, you may add tiles to the melds on the table. A player who opened with pairs cannot open runs, and may add only a limited number of tiles to pairs and melds. An okey lying in a meld can be taken by replacing it with the tile it stands for. A player who has opened and laid off all their tiles finishes the hand by discarding their last tile. Opening and finishing in a single turn before anyone else has opened is called finishing straight out (elden).\nScoring:\nFor a normal finish, the finisher scores −101. Finishing by discarding the okey, finishing as a pairs opener, or finishing straight out doubles the score: the finisher scores −202. Finishing with pairs and the okey, or straight out with the okey, scores −404. An opened player writes the sum of the numbers left in hand, a pairs opener writes twice that sum, and these amounts are multiplied by the finish multiplier (×2 or ×4). A player who never opened writes 202 for a normal finish, and 404 or 808 for multiplied finishes. A player who went for pairs but never opened writes a flat 202 (some tables apply 404 times the multiplier). In a straight-out finish everyone except the finisher writes 404, or 808 if the okey was discarded. Each okey left in an opened player\'s hand is an extra +101 penalty. At a penalty table, discarding a playable tile, discarding the okey, taking back your melds, and having an okey you laid off taken by another player each cost +101. In partnership play the finisher\'s partner scores 0; whether the partner also pays in a straight-out finish depends on the table.\nEnd of Hand and Match:\nA hand ends when a player finishes or the stock runs out. If the stock runs out there is no finisher; opened players write their remaining tiles and players who never opened write 202. The match ends after the agreed number of hands (usually 5, 7 or 11); the player or team with the lowest total wins.';

  @override
  String get guideOkeyClassicBody =>
      'Objective:\nClassic Okey (plain Okey) is played by four players, either individually or in partnerships. The aim is to arrange all the tiles in your hand into runs and sets, or into seven pairs, and to finish the hand first. Tiles are not opened onto the table and nothing is laid off; everyone arranges their tiles on their own rack.\nSetup and Deal:\nThe game uses 106 tiles: two each of the numbers 1 to 13 in red, yellow, blue and black, plus two false jokers. The starting player receives 15 tiles and the others 14 each, and the starting player opens the game by discarding one tile without drawing. One tile is turned face up in the middle; this is the indicator. The tile one number higher than the indicator in the same colour is the okey (if the indicator is a 13, the okey is the 1 of that colour), and it can stand for any tile. The false jokers are not wild; each counts as the okey tile itself. The remaining tiles form the face-down stock in the middle.\nGameplay:\nOn your turn you draw a tile from the stock or take the tile discarded by the player on your left, then discard one tile. The valid arrangements are: at least three consecutive tiles of the same colour (a run; 12-13-1 is valid, 13-1-2 is not) and three or four tiles of the same number in different colours (a set). If all 14 tiles in your hand fit into these arrangements, you finish the hand by discarding your 15th tile. The 14 tiles may also be arranged as seven pairs (two tiles of the same colour and number); pairs and melds cannot be mixed. A player holding the twin of the indicator may show it on their first turn.\nScoring:\nEveryone usually starts with 20 points and scores only go down; the player who finishes the hand loses nothing. In a normal finish the other players lose 2 points. Finishing by discarding the okey, or finishing with seven pairs, makes them lose 4 points, and doing both makes them lose 8. A player who shows the indicator loses nothing, while everyone else loses 1 point. In partnership play, the partner of the finisher or of the player who showed the indicator loses nothing; the loss is charged once to the opposing team (the indicator penalty is likewise 1 point per team). At a coloured-Okey table, if the indicator is red or black, all losses in that hand are doubled.\nEnd of Hand and Match:\nIf the stock runs out and nobody finishes the hand, the hand is drawn; no finishing points are scored, but the indicator point still counts. The match ends when a player\'s score falls to zero or below, and the player or team with the highest score wins. If a fixed number of hands is played, the match ends after that many hands and the highest score again wins.';

  @override
  String get guideBatakBody =>
      'Objective:\nBatak is a trick-taking game about keeping your contract, played with a 52-card deck. Cards rank from high to low: ace, king, queen, jack, 10, 9, 8, 7, 6, 5, 4, 3, 2. Auction, Teams and Trump Spades are played by four players, Gömmeli by three. The aim is to take at least as many tricks as you bid and to finish the match with the highest total.\nSetup and Deal:\nIn the four-player game everyone is dealt 13 cards. In Auction and Teams Batak, players in turn bid a number higher than the previous bid or pass; a player who passes cannot bid again in that deal. A single bid is at least 5, a Teams bid at least 8 on behalf of the team, and at most 13; if everyone passes, the first speaker must take 4 tricks in the single game, or 7 on behalf of the team in Teams. The winning bidder chooses the trump suit and leads the first trick. In Teams Batak, players sitting opposite each other are partners and the partners\' tricks are added together. In Trump Spades there is no auction, trump is always spades, and everyone states how many tricks, between 1 and 13, they will take. In Gömmeli everyone is dealt 16 cards and 4 cards stay face down in the middle as the buried pile; bids run from 5 to 16, the winning bidder takes the buried cards into their hand, buries 4 cards, and then chooses trump.\nGameplay:\nIf you hold a card of the suit led, you must play that suit; if you can beat the highest card on the table, you must play a higher card. If you have none of the suit led, you must play a trump; if a trump is already on the table and you hold a higher trump, you must overtrump. If you have neither the suit led nor a trump, you may play any card. Trump may not be led until it is broken, that is, until the first trump has been played to a trick; if you hold only trumps, you may lead trump. The trick is won by the highest trump played, or if there is none, by the highest card of the suit led, and the winner leads the next trick. A deal lasts 13 tricks, or 16 in Gömmeli.\nScoring:\nThe scoring profile is chosen before the game starts. In the tricks-as-is profile, a bidder who makes the contract scores the tricks taken, a bidder who fails scores minus the bid, and the others score the tricks they took. In the ten-times profile, a bidder who makes the contract scores 10 × bid plus 1 for each overtrick, a bidder who fails scores −10 × bid, and the others score 1 or 10 points per trick taken, depending on the table. Many tables also play the side bust: a non-bidder who takes no tricks, a player who takes fewer than 2 tricks in Gömmeli, or a team that takes no tricks in total in Teams, goes bust by the bid. In Teams, the team\'s score is written for both partners. In Trump Spades, a player who makes their contract scores 10 × contract plus 1 per overtrick, and a player who takes fewer scores −10 × contract; at many tables, taking 3 or more tricks over the contract also busts.\nEnd of Game and Match:\nA match usually lasts 11 deals; a short match is 7 deals, or a target score is agreed in advance. At the end, the player with the highest total wins, or in Teams the team with the highest score. If first place is tied, one more deal is played.';

  @override
  String get guidePistiBody =>
      'Objective:\nPişti is a card-collecting game played with a 52-card deck by two players, or by four players in partnerships sitting opposite each other. The aim is to collect the pile on the table to win the valuable cards and piştis, and to finish the match with the highest total. Only the rank of a card matters, not its suit.\nSetup and Deal:\nThe dealer places four cards in the middle, three face down and the top one face up. If the face-up card is a jack, it is put back into the deck and a new card is turned up instead. Then four cards are dealt to each player. When everyone\'s hand is empty, four more cards are dealt from the deck; no new card is placed on the table. A hand is completed in six deals in the single game and three deals in the partnership game. The dealer changes every hand.\nGameplay:\nThe player whose turn it is plays one card from their hand onto the pile. If the card played is the same rank as the top card of the pile, that player takes the whole pile. A jack takes the pile whatever the top card is; a jack played onto an empty table takes nothing and starts a new pile. A card that does not take the pile stays on top and the turn passes to the next player. The three face-down cards in the middle go to the side that first takes the pile. At the end of the hand, the cards left on the table go to the side that last took the pile. In the partnership game, the cards and piştis collected by the partners are counted together.\nScoring:\nTaking a single card on the table with a card of the same rank is a pişti and is worth 10 points. If the single card is a jack and it is taken with a jack, that is a jack pişti and gives 20 points. Taking a single card with a jack does not count as a pişti; only the cards are collected. At the end of the hand, each ace is worth 1, each jack 1, the two of clubs 2, and the ten of diamonds 3 points. The side that collected the most cards scores 3 points; if the cards are equal, 26-26 in the single game, nobody scores these points. So, apart from piştis, a total of 16 points is shared in every hand; piştis are added on top of this total.\nEnd of Game and Match:\nA match is usually played to 101 points; 51 or 151 points can also be chosen. At the end of a hand, the side that has reached the target and has the highest total wins the match. If both sides pass the target in the same hand, the higher total wins; if the totals are equal, one more hand is played.';

  @override
  String get guideTavlaBody =>
      'Objective:\nBackgammon is played by two players. Each player moves their 15 checkers around the board toward their home board, then bears them off the board. The first player to bear off all their checkers wins the game; in a match, the first player to reach the agreed point target wins the match.\nSetup:\nThe board has 24 points in four quarters of six; the raised strip in the middle is the bar. Each player numbers the points from their own side: points 1-6 form their home board. Place 2 checkers on your 24-point, 5 on your 13-point, 3 on your 8-point and 5 on your 6-point; your opponent sets up the mirror image, moving in the opposite direction. In international play each player rolls one die and the higher roller plays both numbers as the opening move; ties are re-rolled. In traditional Turkish tavla, the higher roller rolls both dice again for the first move.\nGameplay:\nOn your turn, roll two dice. Each die is a separate move; the numbers may be played with the same checker or two different checkers, but with one checker the intermediate point must also be open. A checker may land on an empty point, on your own checkers, or on a single opposing checker. A point with two or more opposing checkers is blocked. Doubles are played four times. Dice must be used if legally possible: play both if you can; if only one can be played, play it; if either can be played but not both, play the higher number. If neither can be played, your turn ends. Landing on a single opposing checker hits it and sends it to the bar. A player with a checker on the bar must re-enter it into the opponent\'s home board, on the point matching a die, before moving any other checker. Bearing off begins once all 15 checkers are in your home board. A die bears off a checker from the matching point; if that point is empty, make a legal move inside the home board, and if no checker sits on a higher point, bear off from your highest occupied point. If a checker is hit while bearing off, it must return home before you can bear off again.\nScoring:\nIf the loser has borne off at least one checker, a normal win scores 1 point. If the loser has borne off none, it is a gammon worth 2 points. If the loser has borne off none and still has a checker on the bar or in the winner\'s home board, it is a backgammon (katmerli mars) worth 3 points. The doubling cube shows the value of the game and starts at 1. Before rolling, the player to move may offer to double. If the opponent passes, they lose the game at the value before the double; if they take, play continues for twice the value and the cube passes to them. Only the cube owner may offer the next double; the cube can reach 2, 4, 8, 16, 32 and 64. Points scored equal the win type multiplied by the cube value. Traditional Turkish tavla has no cube, no backgammon and no Crawford rule; a game is worth at most 2 points. In the app, new games default to traditional; the modern format with the cube can be selected in setup.\nEnd of Game and Match:\nThe game ends when a player bears off their fifteenth checker or the opponent passes a double, and the winner scores the points. A match is usually played to an odd target such as 3, 5, 7 or 11 points; reaching or passing the target wins the match, and excess points do not carry over. Under the Crawford rule, when a player first reaches one point short of the target, the next single game is played without the cube; the cube then returns. If both players are one point short, the cube is dead, because the winner of the game also wins the match.';

  @override
  String get widgetDescription => 'Latest finished game summary';

  @override
  String get widgetNoGame => 'No finished games yet';

  @override
  String widgetWinnerFormat(String arg1) {
    return 'Winner: $arg1';
  }

  @override
  String get widgetPreviewWinner => 'Winner: Ayşe';

  @override
  String get widgetPreviewTotals => 'Ayşe: 120\nMehmet: 85\nFatma: 60\nAli: 40';

  @override
  String kingRightsChoiceFormat(String arg1, int arg2, int arg3) {
    return '$arg1 — Penalty games left: $arg2, Trump games left: $arg3';
  }

  @override
  String get genericScoreChartTitle => 'Score Chart';

  @override
  String batakTeamsPartnerHint(String arg1) {
    return 'Partner: $arg1 (trick totals are combined per team)';
  }

  @override
  String get batakKozSozNote =>
      'Each player sets their own contract; making it scores 10×contract + overtricks, failing scores −10×contract.';

  @override
  String penaltyDeleteConfirmFormat(String arg1, int arg2) {
    return 'The $arg1 penalty ($arg2 points) will be deleted.';
  }

  @override
  String stepperIncreaseFormat(String arg1) {
    return 'Increase $arg1';
  }

  @override
  String stepperDecreaseFormat(String arg1) {
    return 'Decrease $arg1';
  }

  @override
  String get stepperValueLabel => 'Value';

  @override
  String get kingEarlyFinishNote =>
      'The game ended early with a King made; totals are running totals and are not expected to balance.';

  @override
  String get genericFinishConfirmMessage =>
      'The game will finish now. Only saved scores will be included; unsaved entries will be discarded.';

  @override
  String get genericResultStartOffsetNote =>
      'Totals include the starting points.';

  @override
  String batakZeroBidFormat(int arg1) {
    return 'Bid Amount (e.g. −$arg1)';
  }

  @override
  String statsByGameFormat(
      String arg1, String arg2, int arg3, int arg4, int arg5) {
    return '$arg1: avg $arg2 · best $arg3 · worst $arg4 ($arg5 games)';
  }

  @override
  String playersCount(int arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 Players',
      one: '$arg1 Player',
    );
    return '$_temp0';
  }

  @override
  String kutGamesCount(int arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 games',
      one: '$arg1 game',
    );
    return '$_temp0';
  }

  @override
  String get panelRemainingTiles => 'Remaining tiles';

  @override
  String get panelJokersLeft => 'Jokers left';

  @override
  String get panelNoIndicator => 'No indicator';

  @override
  String get panelDeadCube => 'Dead cube';

  @override
  String get panelCrawfordGame => 'Crawford game';

  @override
  String kutTaskCount(int count) {
    return '$count tasks';
  }

  @override
  String get pistiErrorCountOutOfRange => 'Counts out of range.';

  @override
  String get pistiErrorCardsTotal => 'Cards taken must total 52.';

  @override
  String get pistiErrorAceJackTotal => 'Aces and jacks exceed 4 in total.';

  @override
  String get pistiErrorSpecialCard =>
      '2 of clubs and 10 of diamonds must appear once each.';

  @override
  String get pistiErrorMostCardsDuplicate =>
      'Most cards cannot be awarded to both sides.';

  @override
  String get pistiErrorValePistiJacks =>
      'Vale pişti requires at least twice as many jacks.';

  @override
  String get pistiErrorCardsTooFew =>
      'Cards taken too few for the claimed points.';

  @override
  String get pistiErrorPointsTotal =>
      'Card points do not match the declared combination.';

  @override
  String get kutSpeakerStar => '★';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountGuestTitle => 'You are using Çetele without an account';

  @override
  String get accountGuestBody =>
      'Çetele works fully offline without an account. Sign in with Google and your records will also be kept in the cloud, so you can restore them after reinstalling.';

  @override
  String get accountSignInGoogle => 'Sign in with Google';

  @override
  String get accountContinueGuest => 'Continue without an account';

  @override
  String get accountSignedInAs => 'Signed in';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutTitle => 'Sign out?';

  @override
  String get accountSignOutBody =>
      'Game records on this device are not deleted; you can keep using Çetele without an account.';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteTitle => 'Delete your account?';

  @override
  String get accountDeleteBody =>
      'You will first re-verify with Google. Your cloud data and account are permanently deleted; local records on this device are not deleted.';

  @override
  String get accountDeleteConfirm => 'Permanently delete account';

  @override
  String get accountDeleted => 'Your account was deleted.';

  @override
  String get accountSignedOut => 'Signed out.';

  @override
  String accountWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get accountErrorOffline => 'You are offline; sign-in needs internet.';

  @override
  String get accountErrorCancelled => 'Sign-in was cancelled.';

  @override
  String get accountErrorPopup =>
      'The sign-in window could not open; allow popups and try again.';

  @override
  String get accountErrorNotConfigured =>
      'Google sign-in is not configured in this build yet.';

  @override
  String get accountErrorRecentLogin => 'For security, please sign in again.';

  @override
  String get accountErrorUnknown => 'Something went wrong; please try again.';

  @override
  String get accountInstallTitle => 'Install on home screen / desktop';

  @override
  String get accountInstallBody =>
      'Install Çetele to open it like an app; no account needed.';

  @override
  String get accountInstallButton => 'Install now';

  @override
  String get accountInstallIosSteps =>
      '1. Tap the Share button in Safari.\n2. Scroll down and tap \"Add to Home Screen\".\n3. Tap \"Add\"; Çetele opens like an app.';

  @override
  String get accountInstallManualSteps =>
      '1. Tap the install icon in Chrome\'s address bar or the ⋮ menu.\n2. Choose \"Install Çetele\" / \"Install app\".\n3. Çetele opens in its own window with its own icon.';

  @override
  String get accountHomeCardTitle => 'Keep your records in the cloud too?';

  @override
  String get accountHomeCardBody =>
      'Optional Google sign-in; account-free use stays as it is.';

  @override
  String get accountHomeCardAction => 'Open account';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAccountGuest => 'No account (offline)';

  @override
  String get genericSaveFailed => 'The hand could not be saved. Try again.';

  @override
  String get kingComplete20 => 'All 20 hands are complete.';

  @override
  String accountErrorCode(Object arg1) {
    return 'Error code: $arg1';
  }

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncStatusSynced => 'Synced';

  @override
  String get syncStatusSyncing => 'Syncing…';

  @override
  String get syncStatusIdle => 'Not synced yet';

  @override
  String get syncStatusError => 'Sync error';

  @override
  String syncPending(String count) {
    return '$count pending changes';
  }

  @override
  String syncLastAt(String time) {
    return 'Last sync: $time';
  }

  @override
  String get syncNowButton => 'Sync now';

  @override
  String get syncChoiceTitle => 'How should your records combine?';

  @override
  String syncChoiceBody(String localPlayers, String localSessions,
      String cloudPlayers, String cloudSessions) {
    return 'This device has $localPlayers players and $localSessions games; your account has $cloudPlayers players and $cloudSessions games. No choice silently loses data.';
  }

  @override
  String get syncChoiceMerge => 'Merge (recommended)';

  @override
  String get syncChoiceMergeBody =>
      'Records from both sides combine; on conflict the latest wins.';

  @override
  String get syncChoiceDownload => 'Download from cloud';

  @override
  String get syncChoiceDownloadBody =>
      'Device records are backed up automatically first, then replaced with your account records.';

  @override
  String get syncChoiceUpload => 'Upload this device';

  @override
  String get syncChoiceUploadBody =>
      'Account records are replaced with this device\'s. Asks for confirmation.';

  @override
  String get syncUploadConfirmTitle => 'Replace cloud records?';

  @override
  String get syncUploadConfirmBody =>
      'Your account records will be replaced with this device\'s. This cannot be undone.';

  @override
  String get syncWelcomeDownloaded =>
      'Your account records were downloaded to this device.';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get profileSetupTitle => 'Choose your username';

  @override
  String get profileSetupBody =>
      'Friends find you by this name when adding players. Your code stays as a backup to tell apart people with the same name.';

  @override
  String get profileUsernameLabel => 'Username';

  @override
  String get profileUsernameHint => 'e.g. ercanilman';

  @override
  String get profileUsernameInvalid =>
      '3–20 characters; use lowercase letters, digits and underscores.';

  @override
  String get profileUsernameTaken => 'This username is taken.';

  @override
  String get profileUsernameAvailable => 'This username is available.';

  @override
  String get profileChecking => 'Checking…';

  @override
  String get profileClaimButton => 'Save username';

  @override
  String get profileCodeLabel => 'Your code';

  @override
  String get profileCopyCode => 'Copy code';

  @override
  String get profileCodeCopied => 'Code copied.';

  @override
  String get profileSearchableTitle => 'Appear in search';

  @override
  String get profileSearchableBody =>
      'If off, you won\'t appear in username search; you can still be added by code.';

  @override
  String get profileLoadError => 'Profile could not be loaded; try again.';

  @override
  String get playerSearchTitle => 'Search registered users';

  @override
  String get playerSearchHint => 'Type a username (at least 3 letters)';

  @override
  String get playerSearchError =>
      'Search is unavailable right now. Check your connection and try again.';

  @override
  String get playerSearchEmpty => 'No similar user found.';

  @override
  String get playerSearchGuest =>
      'Sign in with Google to add registered users.';

  @override
  String get playerCodeLabel => 'or add by code';

  @override
  String get playerCodeHint => 'CT-XXXXXX';

  @override
  String get playerCodeAdd => 'Find by code';

  @override
  String get playerCodeNotFound => 'Code not found.';

  @override
  String get playerLinkConfirmTitle => 'Add this person as a player?';

  @override
  String get playerLinkedBadge => 'Linked account';

  @override
  String get playerUnlinkAction => 'Remove account link';

  @override
  String get playerAlreadyLinked =>
      'This account is already in your player list.';

  @override
  String get sharingSetupTitle => 'Share scores with linked players';

  @override
  String get sharingSetupBody =>
      'Linked players get tagged; those who accept watch the scores live, read-only, on their own device. Only you enter scores.';

  @override
  String get sharingSetupGuest =>
      'Sharing needs Google sign-in; in a guest game scores stay only on this device.';

  @override
  String get sharingOn => 'Sharing on';

  @override
  String get sharingOff => 'Sharing off';

  @override
  String get sharingPausedGuest =>
      'Sharing is paused: it resumes when you sign in. Scores stay only on this device for now.';

  @override
  String get sharingOwnerNote =>
      'Tagged players see scores live once they accept; only you enter scores.';

  @override
  String get sharingWithdrawn =>
      'Sharing withdrawn; viewers can no longer see the scores.';

  @override
  String get tagStatusPending => 'Tag pending';

  @override
  String get tagStatusAccepted => 'Accepted · watching live';

  @override
  String get tagStatusRejected => 'Declined the tag';

  @override
  String get tagStatusRemoved => 'Removed the tag';

  @override
  String get tagStatusNone => 'Tag could not be sent';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get tagsEmpty =>
      'No tags yet. When someone tags you in a game it shows up here.';

  @override
  String get tagsPendingSection => 'Pending tags';

  @override
  String get tagsAcceptedSection => 'Accepted';

  @override
  String get tagsFinishedSection => 'Finished games';

  @override
  String get tagsPastSection => 'Past';

  @override
  String tagInvitedYou(String name) {
    return '$name tagged you in a game';
  }

  @override
  String get tagAccept => 'Accept';

  @override
  String get tagReject => 'Decline';

  @override
  String get tagRemove => 'Remove tag';

  @override
  String get tagRemoveConfirm =>
      'You will no longer see this game, and you cannot be tagged in it again.';

  @override
  String get tagHiddenNote =>
      'Scores and players stay hidden until you accept.';

  @override
  String get joinedGamesTitle => 'Games I joined';

  @override
  String get joinedGamesEmpty =>
      'Tags you accept show up here with live scores.';

  @override
  String get sharedLive => 'Live';

  @override
  String get sharedFinished => 'Finished';

  @override
  String get sharedEnded => 'Sharing ended';

  @override
  String get sharedEndedBody =>
      'The game owner withdrew sharing; scores are no longer visible.';

  @override
  String get sharedReadOnly => 'Read-only · only the owner enters scores';

  @override
  String sharedLastUpdate(String date) {
    return 'Last updated: $date';
  }

  @override
  String get sharedTotals => 'Totals';

  @override
  String get sharedRounds => 'Hands';

  @override
  String get sharedFinalTable => 'Final scoreboard';

  @override
  String sharedRoundLabel(int n) {
    return 'Hand $n';
  }

  @override
  String sharedOwnerLabel(String name) {
    return 'Game owner: $name';
  }

  @override
  String get sharedLeave => 'Leave game';

  @override
  String get profileTaggableTitle => 'Allow being tagged';

  @override
  String get profileTaggableBody =>
      'If off, nobody can tag you in a new game; your existing tags are unaffected.';

  @override
  String get blockAction => 'Block';

  @override
  String get unblockAction => 'Unblock';

  @override
  String get blockedTitle => 'Blocked people';

  @override
  String get blockedEmpty => 'You have not blocked anyone.';

  @override
  String blockConfirmBody(String name) {
    return '$name cannot tag you, and you cannot tag them.';
  }

  @override
  String get blockDone => 'Blocked.';

  @override
  String get unblockDone => 'Block removed.';

  @override
  String get profileChangeUsername => 'Change username';

  @override
  String get profileChangeUsernameBody =>
      'Your new name is also updated in games you own and tags. Your old name becomes available to others.';

  @override
  String get profileChangeUsernameDone => 'Your username was updated.';

  @override
  String get profileUsernameSame => 'This is already your username.';

  @override
  String get stepperDecrease => 'Decrease';

  @override
  String get stepperIncrease => 'Increase';

  @override
  String get chartSummary => 'Score chart';
}
