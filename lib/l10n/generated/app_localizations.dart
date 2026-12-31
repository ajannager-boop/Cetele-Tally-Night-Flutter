import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr')
  ];

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Tally Night'**
  String get homeTitle;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// No description provided for @loadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Brewing tea…'**
  String get loadingMessage;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueGame;

  /// No description provided for @otherActiveGames.
  ///
  /// In en, this message translates to:
  /// **'Other active games ({count})'**
  String otherActiveGames(Object count);

  /// No description provided for @gameRoundCount.
  ///
  /// In en, this message translates to:
  /// **'{count} rounds'**
  String gameRoundCount(Object count);

  /// No description provided for @players.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get players;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @playerListTitle.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get playerListTitle;

  /// No description provided for @addPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add player'**
  String get addPlayer;

  /// No description provided for @editPlayer.
  ///
  /// In en, this message translates to:
  /// **'Edit player'**
  String get editPlayer;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @archivePlayer.
  ///
  /// In en, this message translates to:
  /// **'Remove player'**
  String get archivePlayer;

  /// No description provided for @archivePlayerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to archive this player?'**
  String get archivePlayerConfirm;

  /// No description provided for @duplicatePlayer.
  ///
  /// In en, this message translates to:
  /// **'A player with this name already exists.'**
  String get duplicatePlayer;

  /// No description provided for @requiredName.
  ///
  /// In en, this message translates to:
  /// **'First name is required.'**
  String get requiredName;

  /// No description provided for @noPlayers.
  ///
  /// In en, this message translates to:
  /// **'There are no players yet.'**
  String get noPlayers;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Player profile'**
  String get profile;

  /// No description provided for @completedGames.
  ///
  /// In en, this message translates to:
  /// **'Completed games'**
  String get completedGames;

  /// No description provided for @wins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get wins;

  /// No description provided for @headToHead.
  ///
  /// In en, this message translates to:
  /// **'Head to head'**
  String get headToHead;

  /// No description provided for @noHeadToHead.
  ///
  /// In en, this message translates to:
  /// **'No completed games together yet.'**
  String get noHeadToHead;

  /// No description provided for @activeGameDate.
  ///
  /// In en, this message translates to:
  /// **'{date} · Hand {count}'**
  String activeGameDate(Object count, Object date);

  /// No description provided for @deleteGame.
  ///
  /// In en, this message translates to:
  /// **'Delete game'**
  String get deleteGame;

  /// No description provided for @deleteGameConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete this active game?'**
  String get deleteGameConfirm;

  /// No description provided for @loadingError.
  ///
  /// In en, this message translates to:
  /// **'Could not load content.'**
  String get loadingError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @gameNameKut.
  ///
  /// In en, this message translates to:
  /// **'Americano'**
  String get gameNameKut;

  /// No description provided for @gameNameKing.
  ///
  /// In en, this message translates to:
  /// **'King'**
  String get gameNameKing;

  /// No description provided for @gameNameOkey101.
  ///
  /// In en, this message translates to:
  /// **'101 Okey'**
  String get gameNameOkey101;

  /// No description provided for @gameNameClassicOkey.
  ///
  /// In en, this message translates to:
  /// **'Classic Okey'**
  String get gameNameClassicOkey;

  /// No description provided for @gameNameBatak.
  ///
  /// In en, this message translates to:
  /// **'Batak'**
  String get gameNameBatak;

  /// No description provided for @gameNamePisti.
  ///
  /// In en, this message translates to:
  /// **'Pişti'**
  String get gameNamePisti;

  /// No description provided for @gameNameTavla.
  ///
  /// In en, this message translates to:
  /// **'Backgammon'**
  String get gameNameTavla;

  /// No description provided for @gameNameCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom game'**
  String get gameNameCustom;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Game setup'**
  String get setupTitle;

  /// No description provided for @setupPlayers.
  ///
  /// In en, this message translates to:
  /// **'Choose players'**
  String get setupPlayers;

  /// No description provided for @setupOptions.
  ///
  /// In en, this message translates to:
  /// **'Game options'**
  String get setupOptions;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @gameMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get gameMode;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @invalidPlayerCount.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid number of players for this game.'**
  String get invalidPlayerCount;

  /// No description provided for @roundLabel.
  ///
  /// In en, this message translates to:
  /// **'Round {count}'**
  String roundLabel(Object count);

  /// No description provided for @saveRound.
  ///
  /// In en, this message translates to:
  /// **'Save round'**
  String get saveRound;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @finishGame.
  ///
  /// In en, this message translates to:
  /// **'Finish game'**
  String get finishGame;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Game result'**
  String get resultTitle;

  /// No description provided for @tieResult.
  ///
  /// In en, this message translates to:
  /// **'Tie game'**
  String get tieResult;

  /// No description provided for @winnerResult.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get winnerResult;

  /// No description provided for @totals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get totals;

  /// No description provided for @shareResult.
  ///
  /// In en, this message translates to:
  /// **'Share result'**
  String get shareResult;

  /// No description provided for @copyResultText.
  ///
  /// In en, this message translates to:
  /// **'Copy result text'**
  String get copyResultText;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @manualScore.
  ///
  /// In en, this message translates to:
  /// **'Enter score'**
  String get manualScore;

  /// No description provided for @genericScoreHint.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get genericScoreHint;

  /// No description provided for @kingMadeResult.
  ///
  /// In en, this message translates to:
  /// **'King made'**
  String get kingMadeResult;

  /// No description provided for @earlyFinishNote.
  ///
  /// In en, this message translates to:
  /// **'This game ended early.'**
  String get earlyFinishNote;

  /// No description provided for @scoreValue.
  ///
  /// In en, this message translates to:
  /// **'Score for {name}'**
  String scoreValue(Object name);

  /// No description provided for @modeChoice.
  ///
  /// In en, this message translates to:
  /// **'Choice'**
  String get modeChoice;

  /// No description provided for @modeFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get modeFixed;

  /// No description provided for @modeSingle.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get modeSingle;

  /// No description provided for @modeTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get modeTeams;

  /// No description provided for @modeAuction.
  ///
  /// In en, this message translates to:
  /// **'Auction'**
  String get modeAuction;

  /// No description provided for @modeKozMaca.
  ///
  /// In en, this message translates to:
  /// **'Koz match'**
  String get modeKozMaca;

  /// No description provided for @modeGommeli.
  ///
  /// In en, this message translates to:
  /// **'Trump'**
  String get modeGommeli;

  /// No description provided for @modeSelectable.
  ///
  /// In en, this message translates to:
  /// **'Selectable'**
  String get modeSelectable;

  /// No description provided for @modeSequential.
  ///
  /// In en, this message translates to:
  /// **'Sequential'**
  String get modeSequential;

  /// No description provided for @roundSaved.
  ///
  /// In en, this message translates to:
  /// **'Round saved'**
  String get roundSaved;

  /// No description provided for @confirmFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish this game?'**
  String get confirmFinish;

  /// No description provided for @confirmUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo the last round?'**
  String get confirmUndo;

  /// No description provided for @confirmDeletePenalty.
  ///
  /// In en, this message translates to:
  /// **'Delete this penalty?'**
  String get confirmDeletePenalty;

  /// No description provided for @rematch.
  ///
  /// In en, this message translates to:
  /// **'Rematch'**
  String get rematch;

  /// No description provided for @homeButton.
  ///
  /// In en, this message translates to:
  /// **'Home screen'**
  String get homeButton;

  /// No description provided for @returnToGame.
  ///
  /// In en, this message translates to:
  /// **'Return to game'**
  String get returnToGame;

  /// No description provided for @penalty.
  ///
  /// In en, this message translates to:
  /// **'Penalty'**
  String get penalty;

  /// No description provided for @penalties.
  ///
  /// In en, this message translates to:
  /// **'Penalties'**
  String get penalties;

  /// No description provided for @leader.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get leader;

  /// No description provided for @leadsBy.
  ///
  /// In en, this message translates to:
  /// **'{name} leads by {points}'**
  String leadsBy(Object name, Object points);

  /// No description provided for @noLeader.
  ///
  /// In en, this message translates to:
  /// **'No leader'**
  String get noLeader;

  /// No description provided for @gameNotFound.
  ///
  /// In en, this message translates to:
  /// **'Game not found.'**
  String get gameNotFound;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home screen'**
  String get goHome;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share result.'**
  String get shareFailed;

  /// No description provided for @copiedClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedClipboard;

  /// No description provided for @sectionEl.
  ///
  /// In en, this message translates to:
  /// **'Tricks'**
  String get sectionEl;

  /// No description provided for @sectionKupa.
  ///
  /// In en, this message translates to:
  /// **'Cups'**
  String get sectionKupa;

  /// No description provided for @sectionErkek.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get sectionErkek;

  /// No description provided for @sectionKiz.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get sectionKiz;

  /// No description provided for @sectionKoz.
  ///
  /// In en, this message translates to:
  /// **'Trump'**
  String get sectionKoz;

  /// No description provided for @sectionRifki.
  ///
  /// In en, this message translates to:
  /// **'Rifki'**
  String get sectionRifki;

  /// No description provided for @sectionSonIki.
  ///
  /// In en, this message translates to:
  /// **'Last two'**
  String get sectionSonIki;

  /// No description provided for @currentSection.
  ///
  /// In en, this message translates to:
  /// **'Section: {name}'**
  String currentSection(Object name);

  /// No description provided for @remainingPoints.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {points}'**
  String remainingPoints(Object points);

  /// No description provided for @teamLabel.
  ///
  /// In en, this message translates to:
  /// **'Team {number}'**
  String teamLabel(Object number);

  /// No description provided for @saveInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid score.'**
  String get saveInvalid;

  /// No description provided for @confirmFinishDesc.
  ///
  /// In en, this message translates to:
  /// **'The winner is decided from the current totals.'**
  String get confirmFinishDesc;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @addPenalty.
  ///
  /// In en, this message translates to:
  /// **'Add penalty'**
  String get addPenalty;

  /// No description provided for @bidder.
  ///
  /// In en, this message translates to:
  /// **'Bidder'**
  String get bidder;

  /// No description provided for @bid.
  ///
  /// In en, this message translates to:
  /// **'Bid'**
  String get bid;

  /// No description provided for @trumpSuit.
  ///
  /// In en, this message translates to:
  /// **'Trump suit'**
  String get trumpSuit;

  /// No description provided for @handCount.
  ///
  /// In en, this message translates to:
  /// **'Tricks'**
  String get handCount;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @rawHands.
  ///
  /// In en, this message translates to:
  /// **'Tricks taken: {count}'**
  String rawHands(Object count);

  /// No description provided for @bidMade.
  ///
  /// In en, this message translates to:
  /// **'made the bid'**
  String get bidMade;

  /// No description provided for @bidFailed.
  ///
  /// In en, this message translates to:
  /// **'failed the bid'**
  String get bidFailed;

  /// No description provided for @handsMustTotal.
  ///
  /// In en, this message translates to:
  /// **'Tricks must total {total}.'**
  String handsMustTotal(Object total);

  /// No description provided for @sideLabel.
  ///
  /// In en, this message translates to:
  /// **'Side {number}'**
  String sideLabel(Object number);

  /// No description provided for @pistiCount.
  ///
  /// In en, this message translates to:
  /// **'Pişti Count'**
  String get pistiCount;

  /// No description provided for @valePisti.
  ///
  /// In en, this message translates to:
  /// **'Vale pişti'**
  String get valePisti;

  /// No description provided for @aceCount.
  ///
  /// In en, this message translates to:
  /// **'Aces'**
  String get aceCount;

  /// No description provided for @valeCount.
  ///
  /// In en, this message translates to:
  /// **'Jacks'**
  String get valeCount;

  /// No description provided for @sinek2.
  ///
  /// In en, this message translates to:
  /// **'2 of clubs'**
  String get sinek2;

  /// No description provided for @karo10.
  ///
  /// In en, this message translates to:
  /// **'10 of diamonds'**
  String get karo10;

  /// No description provided for @mostCards.
  ///
  /// In en, this message translates to:
  /// **'Most cards'**
  String get mostCards;

  /// No description provided for @cardsTaken.
  ///
  /// In en, this message translates to:
  /// **'Cards taken'**
  String get cardsTaken;

  /// No description provided for @fixErrors.
  ///
  /// In en, this message translates to:
  /// **'Fix the errors before saving.'**
  String get fixErrors;

  /// No description provided for @soz.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get soz;

  /// No description provided for @validationErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get validationErrors;

  /// No description provided for @pointsPreview.
  ///
  /// In en, this message translates to:
  /// **'Points: {points}'**
  String pointsPreview(Object points);

  /// No description provided for @selectorLabel.
  ///
  /// In en, this message translates to:
  /// **'Selector'**
  String get selectorLabel;

  /// No description provided for @remainingRights.
  ///
  /// In en, this message translates to:
  /// **'Rights left: {penalties} penalties, {trumps} trumps'**
  String remainingRights(Object penalties, Object trumps);

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @countsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Totals do not match (expected {total}). Save anyway?'**
  String countsMismatch(Object total);

  /// No description provided for @rifkiRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the Rifki taker.'**
  String get rifkiRequired;

  /// No description provided for @sonIkiRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose both last-two takers.'**
  String get sonIkiRequired;

  /// No description provided for @kingMadeRule.
  ///
  /// In en, this message translates to:
  /// **'King made rule'**
  String get kingMadeRule;

  /// No description provided for @kingMadeIgnored.
  ///
  /// In en, this message translates to:
  /// **'Trump Points Ignored + Game Ends (King Alone)'**
  String get kingMadeIgnored;

  /// No description provided for @kingMadeCounted.
  ///
  /// In en, this message translates to:
  /// **'Trump Points Count + Game Ends'**
  String get kingMadeCounted;

  /// No description provided for @kingMadeCelebrate.
  ///
  /// In en, this message translates to:
  /// **'Celebrate Only (Game Continues to 20)'**
  String get kingMadeCelebrate;

  /// No description provided for @suitSpades.
  ///
  /// In en, this message translates to:
  /// **'Spades'**
  String get suitSpades;

  /// No description provided for @suitHearts.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get suitHearts;

  /// No description provided for @suitDiamonds.
  ///
  /// In en, this message translates to:
  /// **'Diamonds'**
  String get suitDiamonds;

  /// No description provided for @suitClubs.
  ///
  /// In en, this message translates to:
  /// **'Clubs'**
  String get suitClubs;

  /// No description provided for @kutSeatOrder.
  ///
  /// In en, this message translates to:
  /// **'Seat order'**
  String get kutSeatOrder;

  /// No description provided for @kutFirstSpeaker.
  ///
  /// In en, this message translates to:
  /// **'First speaker'**
  String get kutFirstSpeaker;

  /// No description provided for @kutReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get kutReady;

  /// No description provided for @kutShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get kutShuffle;

  /// No description provided for @kutSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get kutSummary;

  /// No description provided for @kutSeries.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get kutSeries;

  /// No description provided for @kutCustomSeries.
  ///
  /// In en, this message translates to:
  /// **'Custom series'**
  String get kutCustomSeries;

  /// No description provided for @kutCustomSeriesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create custom series'**
  String get kutCustomSeriesCreate;

  /// No description provided for @kutCustomSeriesName.
  ///
  /// In en, this message translates to:
  /// **'Series name'**
  String get kutCustomSeriesName;

  /// No description provided for @kutCustomSeriesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Series name is required.'**
  String get kutCustomSeriesNameRequired;

  /// No description provided for @kutCustomSeriesAtLeastOneTask.
  ///
  /// In en, this message translates to:
  /// **'Select at least one task.'**
  String get kutCustomSeriesAtLeastOneTask;

  /// No description provided for @kutIslerPenalty.
  ///
  /// In en, this message translates to:
  /// **'İş penalty'**
  String get kutIslerPenalty;

  /// No description provided for @kutSpeakerBonus.
  ///
  /// In en, this message translates to:
  /// **'Speaker bonus'**
  String get kutSpeakerBonus;

  /// No description provided for @kutSpeakerBonusPoints.
  ///
  /// In en, this message translates to:
  /// **'Bonus points'**
  String get kutSpeakerBonusPoints;

  /// No description provided for @kutWarningOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'3–5 players suggested.'**
  String get kutWarningOutOfRange;

  /// No description provided for @kutTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get kutTask;

  /// No description provided for @kutTaskHint.
  ///
  /// In en, this message translates to:
  /// **'No task selected'**
  String get kutTaskHint;

  /// No description provided for @kutFinal.
  ///
  /// In en, this message translates to:
  /// **'Finish by hand'**
  String get kutFinal;

  /// No description provided for @kutFinalLocked.
  ///
  /// In en, this message translates to:
  /// **'Final is locked until all tasks are done.'**
  String get kutFinalLocked;

  /// No description provided for @kutSpeakerLabel.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get kutSpeakerLabel;

  /// No description provided for @kutScoreEntry.
  ///
  /// In en, this message translates to:
  /// **'Enter score'**
  String get kutScoreEntry;

  /// No description provided for @kutFinishChip.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get kutFinishChip;

  /// No description provided for @kutRoundPenalty.
  ///
  /// In en, this message translates to:
  /// **'Round penalty'**
  String get kutRoundPenalty;

  /// No description provided for @kutTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get kutTotalLabel;

  /// No description provided for @kutOutcomeFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get kutOutcomeFinished;

  /// No description provided for @kutOutcomeOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get kutOutcomeOpened;

  /// No description provided for @kutOutcomeNotOpened.
  ///
  /// In en, this message translates to:
  /// **'Not opened'**
  String get kutOutcomeNotOpened;

  /// No description provided for @kutOutcomeSelect.
  ///
  /// In en, this message translates to:
  /// **'Speaker outcome'**
  String get kutOutcomeSelect;

  /// No description provided for @kutFinishNow.
  ///
  /// In en, this message translates to:
  /// **'Finish now'**
  String get kutFinishNow;

  /// No description provided for @kutNextRound.
  ///
  /// In en, this message translates to:
  /// **'Next Game'**
  String get kutNextRound;

  /// No description provided for @kutEditScores.
  ///
  /// In en, this message translates to:
  /// **'Edit Scores'**
  String get kutEditScores;

  /// No description provided for @kutInvalidScores.
  ///
  /// In en, this message translates to:
  /// **'Some fields are invalid.'**
  String get kutInvalidScores;

  /// No description provided for @kutNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No available tasks.'**
  String get kutNoTasks;

  /// No description provided for @kutSeriesName1.
  ///
  /// In en, this message translates to:
  /// **'Table Standard'**
  String get kutSeriesName1;

  /// No description provided for @kutSeriesName2.
  ///
  /// In en, this message translates to:
  /// **'Quick 5'**
  String get kutSeriesName2;

  /// No description provided for @kutSeriesName3.
  ///
  /// In en, this message translates to:
  /// **'Coffee house'**
  String get kutSeriesName3;

  /// No description provided for @kutSeriesName4.
  ///
  /// In en, this message translates to:
  /// **'Triples'**
  String get kutSeriesName4;

  /// No description provided for @kutSeriesName5.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get kutSeriesName5;

  /// No description provided for @kutSeriesName6.
  ///
  /// In en, this message translates to:
  /// **'Marathon'**
  String get kutSeriesName6;

  /// No description provided for @kutSeriesDetail.
  ///
  /// In en, this message translates to:
  /// **'Series: {name}'**
  String kutSeriesDetail(Object name);

  /// No description provided for @kutModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get kutModeLabel;

  /// No description provided for @kutIslerPenaltyPoints.
  ///
  /// In en, this message translates to:
  /// **'İş penalty points'**
  String get kutIslerPenaltyPoints;

  /// No description provided for @kutBonusEnabled.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get kutBonusEnabled;

  /// No description provided for @kutBonusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get kutBonusDisabled;

  /// No description provided for @kutCurrentSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker: {name}'**
  String kutCurrentSpeaker(Object name);

  /// No description provided for @kutTaskLabel.
  ///
  /// In en, this message translates to:
  /// **'Task: {name}'**
  String kutTaskLabel(Object name);

  /// No description provided for @kutAvailableTasks.
  ///
  /// In en, this message translates to:
  /// **'Available Tasks'**
  String get kutAvailableTasks;

  /// No description provided for @kutFinalRound.
  ///
  /// In en, this message translates to:
  /// **'Final round'**
  String get kutFinalRound;

  /// No description provided for @kutLeaderStar.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get kutLeaderStar;

  /// No description provided for @kutCurrentRound.
  ///
  /// In en, this message translates to:
  /// **'Round {count}'**
  String kutCurrentRound(Object count);

  /// No description provided for @kutIslerPenaltyChip.
  ///
  /// In en, this message translates to:
  /// **'İş +{points}'**
  String kutIslerPenaltyChip(Object points);

  /// No description provided for @kutSpeakerBonusChip.
  ///
  /// In en, this message translates to:
  /// **'Bonus {points}'**
  String kutSpeakerBonusChip(Object points);

  /// No description provided for @kutScoreValue.
  ///
  /// In en, this message translates to:
  /// **'Score for {name}'**
  String kutScoreValue(Object name);

  /// No description provided for @kutSaveRoundTask.
  ///
  /// In en, this message translates to:
  /// **'Save round'**
  String get kutSaveRoundTask;

  /// No description provided for @kutRoundResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Round result'**
  String get kutRoundResultTitle;

  /// No description provided for @kutRoundOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Round {round} / {total}'**
  String kutRoundOfTotal(int round, int total);

  /// No description provided for @kutRoundPoints.
  ///
  /// In en, this message translates to:
  /// **'Round Points'**
  String get kutRoundPoints;

  /// No description provided for @kutBreakdownFormat.
  ///
  /// In en, this message translates to:
  /// **'Remaining {arg1} + Penalty {arg2}'**
  String kutBreakdownFormat(int arg1, int arg2);

  /// No description provided for @kutBreakdownBonusFormat.
  ///
  /// In en, this message translates to:
  /// **'Speaker bonus: {arg1}'**
  String kutBreakdownBonusFormat(String arg1);

  /// No description provided for @kutExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the game?'**
  String get kutExitTitle;

  /// No description provided for @kutExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'The game is saved; you can continue from the home screen.'**
  String get kutExitConfirm;

  /// No description provided for @kutExit.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get kutExit;

  /// No description provided for @historyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyAll;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No finished games yet.'**
  String get historyEmpty;

  /// No description provided for @historyDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Game Details'**
  String get historyDetailTitle;

  /// No description provided for @historyOffset.
  ///
  /// In en, this message translates to:
  /// **'Starting offset: {points}'**
  String historyOffset(Object points);

  /// No description provided for @historyCumulative.
  ///
  /// In en, this message translates to:
  /// **'Cumulative'**
  String get historyCumulative;

  /// No description provided for @historyRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get historyRounds;

  /// No description provided for @historyEditRound.
  ///
  /// In en, this message translates to:
  /// **'Edit round'**
  String get historyEditRound;

  /// No description provided for @historyEditHistory.
  ///
  /// In en, this message translates to:
  /// **'Edit history'**
  String get historyEditHistory;

  /// No description provided for @historyNoEdits.
  ///
  /// In en, this message translates to:
  /// **'No edits yet.'**
  String get historyNoEdits;

  /// No description provided for @historyAuditEntry.
  ///
  /// In en, this message translates to:
  /// **'Round {round} · {name}: {oldValue} → {newValue}'**
  String historyAuditEntry(
      Object name, Object newValue, Object oldValue, Object round);

  /// No description provided for @historyKingBalance.
  ///
  /// In en, this message translates to:
  /// **'King zero balance: {total}'**
  String historyKingBalance(Object total);

  /// No description provided for @historyRoundLine.
  ///
  /// In en, this message translates to:
  /// **'{score} ({penalty}) = {total}'**
  String historyRoundLine(Object penalty, Object score, Object total);

  /// No description provided for @statsTotalGames.
  ///
  /// In en, this message translates to:
  /// **'Total Games'**
  String get statsTotalGames;

  /// No description provided for @statsTotalRounds.
  ///
  /// In en, this message translates to:
  /// **'Total Hands/Rounds'**
  String get statsTotalRounds;

  /// No description provided for @statsUniquePlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get statsUniquePlayers;

  /// No description provided for @statsMostPlayed.
  ///
  /// In en, this message translates to:
  /// **'Most Played'**
  String get statsMostPlayed;

  /// No description provided for @statsPlayed.
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get statsPlayed;

  /// No description provided for @statsBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get statsBest;

  /// No description provided for @statsWorst.
  ///
  /// In en, this message translates to:
  /// **'Worst'**
  String get statsWorst;

  /// No description provided for @statsAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statsAverage;

  /// No description provided for @statsGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get statsGames;

  /// No description provided for @toolsDice.
  ///
  /// In en, this message translates to:
  /// **'Dice'**
  String get toolsDice;

  /// No description provided for @toolsDiceCount.
  ///
  /// In en, this message translates to:
  /// **'Number of dice'**
  String get toolsDiceCount;

  /// No description provided for @toolsRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get toolsRoll;

  /// No description provided for @toolsDiceResult.
  ///
  /// In en, this message translates to:
  /// **'Dice result: {values}'**
  String toolsDiceResult(Object values);

  /// No description provided for @toolsCoin.
  ///
  /// In en, this message translates to:
  /// **'Coin flip'**
  String get toolsCoin;

  /// No description provided for @toolsHeads.
  ///
  /// In en, this message translates to:
  /// **'Heads'**
  String get toolsHeads;

  /// No description provided for @toolsTails.
  ///
  /// In en, this message translates to:
  /// **'Tails'**
  String get toolsTails;

  /// No description provided for @toolsFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get toolsFlip;

  /// No description provided for @toolsTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get toolsTimer;

  /// No description provided for @toolsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String toolsMinutes(Object count);

  /// No description provided for @toolsStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get toolsStart;

  /// No description provided for @toolsPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get toolsPause;

  /// No description provided for @toolsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get toolsReset;

  /// No description provided for @toolsTimerDone.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up!'**
  String get toolsTimerDone;

  /// No description provided for @toolsNamePicker.
  ///
  /// In en, this message translates to:
  /// **'Name picker'**
  String get toolsNamePicker;

  /// No description provided for @toolsPick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get toolsPick;

  /// No description provided for @toolsNamePickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a player first.'**
  String get toolsNamePickerEmpty;

  /// No description provided for @toolsPickedName.
  ///
  /// In en, this message translates to:
  /// **'Picked: {name}'**
  String toolsPickedName(Object name);

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get guideTitle;

  /// No description provided for @guideKut.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nKüt, also known as Amerikano, is a rummy-style game in which every hand has a different opening contract. The aim is to complete that hand\'s contract, empty your hand before anyone else, and finish with the lowest total score after all hands. Every card left in your hand is a penalty point, so opening early and shedding expensive cards matters almost as much as going out.\nSetup and Deal:\nThe game is usually played by 3-5 players with two decks of cards plus jokers; tables use either 2 or 4 jokers. Each player is dealt 13 cards, one card is turned face up to start the discard pile, and the rest form the draw pile. The list of contracts is fixed in advance: for example one set of three, two runs of three, a set of four plus a run of four, or five to seven pairs, growing harder as the game goes on. In each hand the player whose turn it is to speak chooses one of the remaining contracts, and the speaking turn passes to the next player every hand. Some tables play with a bonus for the speaker: minus the bonus if they go out, plus the bonus if they never open. Whether a bonus applies, and how much it is, should be agreed before starting; in the app the speaker bonus is off by default and can be enabled in setup.\nGameplay:\nA küt is at least three cards of the same rank in different suits, such as three 7s. A seri is a run of at least three consecutive cards in the same suit, such as the 4-5-6 of hearts; an ace works in A-2-3 and Q-K-A but not in K-A-2. A çift is two identical cards from the two decks and only counts in pair contracts. A joker stands for any missing card. On your turn you draw one card from the deck or take the top card of the discard pile, play if you can, and end your turn by discarding one card. Nobody may open in the first round after the deal. Opening means laying down the contract\'s groups at exactly the required size, all at once; jokers may not be used in the opening groups, and no further cards may be added on the turn you open. From the next turn on, you may add cards to any group on the table, lay down new sets or runs, and take a joker from the table by replacing it with the real card it stands for. A player who has not opened may not add cards to the table. A player whose turn it is not may take a discarded card by also drawing a penalty card from the deck; this is usually allowed at most four times per hand. Discarding a card that could be added to a group on the table is a playable discard and costs 25 penalty points. A joker may not be discarded unless it is your last card.\nScoring:\nWhen a player discards their last card and goes out, the hand ends and that player scores 0. Everyone else scores the cards left in their hand: cards from 2 to 9 at face value, 10, Jack, Queen and King 10 each, Ace 11, and Joker 25. A player who never opened scores their whole hand. If the player who goes out discards a joker as their last card, everyone else\'s card points are doubled. Playable-discard penalties and any speaker bonus are added on top.\nEnd of the Game:\nEvery contract on the list is played once. The last hand is always Elden Bitiş, going out from the hand: without having opened before, a player discards one card and lays down all the rest at once as valid sets and runs. After the last hand the scores are totalled and the player with the lowest total wins. In case of a tie, first place is shared or the table plays one more hand.'**
  String get guideKut;

  /// No description provided for @guideKing.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nKing is a card game for four players, each playing for themselves, over 20 deals. In some deals the aim is to avoid taking unwanted cards or tricks (the penalty games); in others it is to take as many tricks as possible (the trump games). The player with the highest total after twenty deals wins.\nSetup and Deal:\nA single 52-card deck is used, with no jokers. Cards rank Ace, King, Queen, Jack, 10, 9, …, 2. Each player is dealt 13 cards; dealing, choosing and play all move counter-clockwise. The most common form is dejenere: in each deal the player whose turn it is looks at their hand, chooses what will be played, and leads the first card. Over the game each player chooses 3 penalty games and 2 trump games, making 12 penalty and 8 trump deals, 20 in total. Each of the six penalty games may be played at most twice in the whole game. At many tables only penalty games may be chosen in the first four deals; this rule can be turned off in setup. The player holding the 2 of diamonds chooses the first deal.\nGameplay:\nA trick is one round of four cards, one from each player; a deal consists of 13 tricks. You must follow suit if you can. The highest card of the suit led wins the trick; in a trump game the highest trump wins it. The winner of a trick leads the next one. In a trump game the chooser names the trump suit; a player who cannot follow suit must play a trump if they hold one. Penalty games have no trump; a player who cannot follow suit must discard a penalty card if they hold one. In Kupa almaz (no hearts) and Rıfkı (no king of hearts), hearts may not be led until a heart has been played, unless a player holds only hearts. Once every penalty card has appeared, the deal ends early and the remaining cards are not played. If a player takes 10 or more tricks in a trump game, they have made King and the match ends at once; that deal\'s points do not count, the previous totals stand, and the King maker alone is counted as out.\nScoring:\nPenalty games score negative points and trump games positive points. In El almaz (no tricks) each trick taken is −50; in Kupa almaz each heart taken is −30; in Erkek almaz each King and Jack taken is −60; in Kız almaz each Queen taken is −100; in Rıfkı taking the King of hearts is −320; in Son iki each of the last two tricks is −180. In a trump game every trick taken is +50. With these values the six penalties played twice total −5200 and the eight trump deals total +5200, so the four players\' scores always add up to zero. Point values can be changed in the setup Points settings; the balance check follows the configured values.\nEnd of the Match:\nAfter twenty deals the match ends and the totals are compared. The player with the highest total wins; a tie shares first place. Players finishing on 0 or more are counted as out, and those on −10 or below as down; in between is neither (the threshold can also be set to below 0 in setup). Making King in a trump deal can end the match before the twenty deals are complete.'**
  String get guideKing;

  /// No description provided for @guideOkey101.
  ///
  /// In en, this message translates to:
  /// **'Objective:\n101 Okey is played by four players, either individually or in partnerships with players sitting opposite each other. Scores are penalty points: everyone scores at the end of each hand, and the player or team with the lowest total at the end of the match wins. The aim is to open your tiles onto the table and be the first to finish your hand.\nSetup and Deal:\nThe game uses 106 tiles: two each of the numbers 1 to 13 in red, yellow, blue and black, plus two false jokers. The starting player receives 22 tiles and the others 21 each. One tile is turned face up in the middle; this is the indicator. The tile one number higher than the indicator in the same colour is the okey (if the indicator is a 13, the okey is the 1 of that colour), and it can stand for any tile. The false jokers are not wild; each counts as the okey tile itself. The remaining tiles form the face-down stock in the middle.\nGameplay:\nOn your turn you draw a tile from the stock or take the tile discarded by the player on your left, then discard one tile. A player who has not opened yet may take the discard only if they open their hand in that same turn. To open, you lay down in a single turn either runs and sets totalling at least 101 points (at least three consecutive tiles of one colour, or at least three tiles of the same number in different colours) or at least 5 pairs; the two cannot be mixed. After opening, you may add tiles to the melds on the table. A player who opened with pairs cannot open runs, and may add only a limited number of tiles to pairs and melds. An okey lying in a meld can be taken by replacing it with the tile it stands for. A player who has opened and laid off all their tiles finishes the hand by discarding their last tile. Opening and finishing in a single turn before anyone else has opened is called finishing straight out (elden).\nScoring:\nFor a normal finish, the finisher scores −101. Finishing by discarding the okey, finishing as a pairs opener, or finishing straight out doubles the score: the finisher scores −202. Finishing with pairs and the okey, or straight out with the okey, scores −404. An opened player writes the sum of the numbers left in hand, a pairs opener writes twice that sum, and these amounts are multiplied by the finish multiplier (×2 or ×4). A player who never opened writes 202 for a normal finish, and 404 or 808 for multiplied finishes. A player who went for pairs but never opened writes a flat 202 (some tables apply 404 times the multiplier). In a straight-out finish everyone except the finisher writes 404, or 808 if the okey was discarded. Each okey left in an opened player\'s hand is an extra +101 penalty. At a penalty table, discarding a playable tile, discarding the okey, taking back your melds, and having an okey you laid off taken by another player each cost +101. In partnership play the finisher\'s partner scores 0; whether the partner also pays in a straight-out finish depends on the table.\nEnd of Hand and Match:\nA hand ends when a player finishes or the stock runs out. If the stock runs out there is no finisher; opened players write their remaining tiles and players who never opened write 202. The match ends after the agreed number of hands (usually 5, 7 or 11); the player or team with the lowest total wins.'**
  String get guideOkey101;

  /// No description provided for @guideClassicOkey.
  ///
  /// In en, this message translates to:
  /// **'Objective:\nClassic Okey (plain Okey) is played by four players, either individually or in partnerships. The aim is to arrange all the tiles in your hand into runs and sets, or into seven pairs, and to finish the hand first. Tiles are not opened onto the table and nothing is laid off; everyone arranges their tiles on their own rack.\nSetup and Deal:\nThe game uses 106 tiles: two each of the numbers 1 to 13 in red, yellow, blue and black, plus two false jokers. The starting player receives 15 tiles and the others 14 each, and the starting player opens the game by discarding one tile without drawing. One tile is turned face up in the middle; this is the indicator. The tile one number higher than the indicator in the same colour is the okey (if the indicator is a 13, the okey is the 1 of that colour), and it can stand for any tile. The false jokers are not wild; each counts as the okey tile itself. The remaining tiles form the face-down stock in the middle.\nGameplay:\nOn your turn you draw a tile from the stock or take the tile discarded by the player on your left, then discard one tile. The valid arrangements are: at least three consecutive tiles of the same colour (a run; 12-13-1 is valid, 13-1-2 is not) and three or four tiles of the same number in different colours (a set). If all 14 tiles in your hand fit into these arrangements, you finish the hand by discarding your 15th tile. The 14 tiles may also be arranged as seven pairs (two tiles of the same colour and number); pairs and melds cannot be mixed. A player holding the twin of the indicator may show it on their first turn.\nScoring:\nEveryone usually starts with 20 points and scores only go down; the player who finishes the hand loses nothing. In a normal finish the other players lose 2 points. Finishing by discarding the okey, or finishing with seven pairs, makes them lose 4 points, and doing both makes them lose 8. A player who shows the indicator loses nothing, while everyone else loses 1 point. In partnership play, the partner of the finisher or of the player who showed the indicator loses nothing; the loss is charged once to the opposing team (the indicator penalty is likewise 1 point per team). At a coloured-Okey table, if the indicator is red or black, all losses in that hand are doubled.\nEnd of Hand and Match:\nIf the stock runs out and nobody finishes the hand, the hand is drawn; no finishing points are scored, but the indicator point still counts. The match ends when a player\'s score falls to zero or below, and the player or team with the highest score wins. If a fixed number of hands is played, the match ends after that many hands and the highest score again wins.'**
  String get guideClassicOkey;

  /// No description provided for @guideBatak.
  ///
  /// In en, this message translates to:
  /// **'Objective:\nBatak is a trick-taking game about keeping your contract, played with a 52-card deck. Cards rank from high to low: ace, king, queen, jack, 10, 9, 8, 7, 6, 5, 4, 3, 2. Auction, Teams and Trump Spades are played by four players, Gömmeli by three. The aim is to take at least as many tricks as you bid and to finish the match with the highest total.\nSetup and Deal:\nIn the four-player game everyone is dealt 13 cards. In Auction and Teams Batak, players in turn bid a number higher than the previous bid or pass; a player who passes cannot bid again in that deal. A single bid is at least 5, a Teams bid at least 8 on behalf of the team, and at most 13; if everyone passes, the first speaker must take 4 tricks in the single game, or 7 on behalf of the team in Teams. The winning bidder chooses the trump suit and leads the first trick. In Teams Batak, players sitting opposite each other are partners and the partners\' tricks are added together. In Trump Spades there is no auction, trump is always spades, and everyone states how many tricks, between 1 and 13, they will take. In Gömmeli everyone is dealt 16 cards and 4 cards stay face down in the middle as the buried pile; bids run from 5 to 16, the winning bidder takes the buried cards into their hand, buries 4 cards, and then chooses trump.\nGameplay:\nIf you hold a card of the suit led, you must play that suit; if you can beat the highest card on the table, you must play a higher card. If you have none of the suit led, you must play a trump; if a trump is already on the table and you hold a higher trump, you must overtrump. If you have neither the suit led nor a trump, you may play any card. Trump may not be led until it is broken, that is, until the first trump has been played to a trick; if you hold only trumps, you may lead trump. The trick is won by the highest trump played, or if there is none, by the highest card of the suit led, and the winner leads the next trick. A deal lasts 13 tricks, or 16 in Gömmeli.\nScoring:\nThe scoring profile is chosen before the game starts. In the tricks-as-is profile, a bidder who makes the contract scores the tricks taken, a bidder who fails scores minus the bid, and the others score the tricks they took. In the ten-times profile, a bidder who makes the contract scores 10 × bid plus 1 for each overtrick, a bidder who fails scores −10 × bid, and the others score 1 or 10 points per trick taken, depending on the table. Many tables also play the side bust: a non-bidder who takes no tricks, a player who takes fewer than 2 tricks in Gömmeli, or a team that takes no tricks in total in Teams, goes bust by the bid. In Teams, the team\'s score is written for both partners. In Trump Spades, a player who makes their contract scores 10 × contract plus 1 per overtrick, and a player who takes fewer scores −10 × contract; at many tables, taking 3 or more tricks over the contract also busts.\nEnd of Game and Match:\nA match usually lasts 11 deals; a short match is 7 deals, or a target score is agreed in advance. At the end, the player with the highest total wins, or in Teams the team with the highest score. If first place is tied, one more deal is played.'**
  String get guideBatak;

  /// No description provided for @guidePisti.
  ///
  /// In en, this message translates to:
  /// **'Objective:\nPişti is a card-collecting game played with a 52-card deck by two players, or by four players in partnerships sitting opposite each other. The aim is to collect the pile on the table to win the valuable cards and piştis, and to finish the match with the highest total. Only the rank of a card matters, not its suit.\nSetup and Deal:\nThe dealer places four cards in the middle, three face down and the top one face up. If the face-up card is a jack, it is put back into the deck and a new card is turned up instead. Then four cards are dealt to each player. When everyone\'s hand is empty, four more cards are dealt from the deck; no new card is placed on the table. A hand is completed in six deals in the single game and three deals in the partnership game. The dealer changes every hand.\nGameplay:\nThe player whose turn it is plays one card from their hand onto the pile. If the card played is the same rank as the top card of the pile, that player takes the whole pile. A jack takes the pile whatever the top card is; a jack played onto an empty table takes nothing and starts a new pile. A card that does not take the pile stays on top and the turn passes to the next player. The three face-down cards in the middle go to the side that first takes the pile. At the end of the hand, the cards left on the table go to the side that last took the pile. In the partnership game, the cards and piştis collected by the partners are counted together.\nScoring:\nTaking a single card on the table with a card of the same rank is a pişti and is worth 10 points. If the single card is a jack and it is taken with a jack, that is a jack pişti and gives 20 points. Taking a single card with a jack does not count as a pişti; only the cards are collected. At the end of the hand, each ace is worth 1, each jack 1, the two of clubs 2, and the ten of diamonds 3 points. The side that collected the most cards scores 3 points; if the cards are equal, 26-26 in the single game, nobody scores these points. So, apart from piştis, a total of 16 points is shared in every hand; piştis are added on top of this total.\nEnd of Game and Match:\nA match is usually played to 101 points; 51 or 151 points can also be chosen. At the end of a hand, the side that has reached the target and has the highest total wins the match. If both sides pass the target in the same hand, the higher total wins; if the totals are equal, one more hand is played.'**
  String get guidePisti;

  /// No description provided for @guideTavla.
  ///
  /// In en, this message translates to:
  /// **'Objective:\nBackgammon is played by two players. Each player moves their 15 checkers around the board toward their home board, then bears them off the board. The first player to bear off all their checkers wins the game; in a match, the first player to reach the agreed point target wins the match.\nSetup:\nThe board has 24 points in four quarters of six; the raised strip in the middle is the bar. Each player numbers the points from their own side: points 1-6 form their home board. Place 2 checkers on your 24-point, 5 on your 13-point, 3 on your 8-point and 5 on your 6-point; your opponent sets up the mirror image, moving in the opposite direction. In international play each player rolls one die and the higher roller plays both numbers as the opening move; ties are re-rolled. In traditional Turkish tavla, the higher roller rolls both dice again for the first move.\nGameplay:\nOn your turn, roll two dice. Each die is a separate move; the numbers may be played with the same checker or two different checkers, but with one checker the intermediate point must also be open. A checker may land on an empty point, on your own checkers, or on a single opposing checker. A point with two or more opposing checkers is blocked. Doubles are played four times. Dice must be used if legally possible: play both if you can; if only one can be played, play it; if either can be played but not both, play the higher number. If neither can be played, your turn ends. Landing on a single opposing checker hits it and sends it to the bar. A player with a checker on the bar must re-enter it into the opponent\'s home board, on the point matching a die, before moving any other checker. Bearing off begins once all 15 checkers are in your home board. A die bears off a checker from the matching point; if that point is empty, make a legal move inside the home board, and if no checker sits on a higher point, bear off from your highest occupied point. If a checker is hit while bearing off, it must return home before you can bear off again.\nScoring:\nIf the loser has borne off at least one checker, a normal win scores 1 point. If the loser has borne off none, it is a gammon worth 2 points. If the loser has borne off none and still has a checker on the bar or in the winner\'s home board, it is a backgammon (katmerli mars) worth 3 points. The doubling cube shows the value of the game and starts at 1. Before rolling, the player to move may offer to double. If the opponent passes, they lose the game at the value before the double; if they take, play continues for twice the value and the cube passes to them. Only the cube owner may offer the next double; the cube can reach 2, 4, 8, 16, 32 and 64. Points scored equal the win type multiplied by the cube value. Traditional Turkish tavla has no cube, no backgammon and no Crawford rule; a game is worth at most 2 points. In the app, new games default to traditional; the modern format with the cube can be selected in setup.\nEnd of Game and Match:\nThe game ends when a player bears off their fifteenth checker or the opponent passes a double, and the winner scores the points. A match is usually played to an odd target such as 3, 5, 7 or 11 points; reaching or passing the target wins the match, and excess points do not carry over. Under the Crawford rule, when a player first reaches one point short of the target, the next single game is played without the cube; the cube then returns. If both players are one point short, the cube is dead, because the winner of the game also wins the match.'**
  String get guideTavla;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageTr.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get settingsLanguageTr;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsVibration;

  /// No description provided for @settingsKeepScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep screen on'**
  String get settingsKeepScreenOn;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackup;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get backupExport;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get backupImport;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupExported;

  /// No description provided for @backupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the backup.'**
  String get backupExportFailed;

  /// No description provided for @backupImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import the backup.'**
  String get backupImportFailed;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupImported;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'The backup file is invalid.'**
  String get backupInvalid;

  /// No description provided for @backupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File is too large (max 10 MB).'**
  String get backupTooLarge;

  /// No description provided for @backupPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get backupPreviewTitle;

  /// No description provided for @backupPreviewPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players: {count}'**
  String backupPreviewPlayers(Object count);

  /// No description provided for @backupPreviewGames.
  ///
  /// In en, this message translates to:
  /// **'Games: {count}'**
  String backupPreviewGames(Object count);

  /// No description provided for @backupPreviewActive.
  ///
  /// In en, this message translates to:
  /// **'Active games: {count}'**
  String backupPreviewActive(Object count);

  /// No description provided for @backupPreviewRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds: {count}'**
  String backupPreviewRounds(Object count);

  /// No description provided for @backupOverwriteWarning.
  ///
  /// In en, this message translates to:
  /// **'All existing data will be replaced by this backup.'**
  String get backupOverwriteWarning;

  /// No description provided for @backupImportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Current data will be deleted and the backup loaded. Are you sure?'**
  String get backupImportConfirm;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Suggestions & Feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(Object version);

  /// No description provided for @privacyOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get privacyOpenFailed;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggestions & Feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get feedbackCategory;

  /// No description provided for @feedbackCategorySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get feedbackCategorySuggestion;

  /// No description provided for @feedbackCategoryComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get feedbackCategoryComplaint;

  /// No description provided for @feedbackCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackCategoryOther;

  /// No description provided for @feedbackName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get feedbackName;

  /// No description provided for @feedbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get feedbackMessage;

  /// No description provided for @feedbackMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write a message'**
  String get feedbackMessageRequired;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get feedbackSuccess;

  /// No description provided for @feedbackSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Your feedback has been sent.'**
  String get feedbackSuccessDesc;

  /// No description provided for @feedbackError.
  ///
  /// In en, this message translates to:
  /// **'Could not send the message. Check your connection and try again.'**
  String get feedbackError;

  /// No description provided for @feedbackSendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send by email'**
  String get feedbackSendEmail;

  /// No description provided for @feedbackEmailFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the email app.'**
  String get feedbackEmailFailed;

  /// No description provided for @feedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'Çetele feedback: {category}'**
  String feedbackSubject(Object category);

  /// No description provided for @scoreSettings.
  ///
  /// In en, this message translates to:
  /// **'Score settings'**
  String get scoreSettings;

  /// No description provided for @setupIncompatibleMode.
  ///
  /// In en, this message translates to:
  /// **'The selected mode is incompatible with the player count. Change the mode or return to player selection.'**
  String get setupIncompatibleMode;

  /// No description provided for @handsCount.
  ///
  /// In en, this message translates to:
  /// **'Number of hands'**
  String get handsCount;

  /// No description provided for @lossRule.
  ///
  /// In en, this message translates to:
  /// **'Loser rule'**
  String get lossRule;

  /// No description provided for @lossLast1.
  ///
  /// In en, this message translates to:
  /// **'Last 1'**
  String get lossLast1;

  /// No description provided for @lossLast2.
  ///
  /// In en, this message translates to:
  /// **'Last 2'**
  String get lossLast2;

  /// No description provided for @penaltyPoints.
  ///
  /// In en, this message translates to:
  /// **'Penalty points'**
  String get penaltyPoints;

  /// No description provided for @pairsNotOpenRule.
  ///
  /// In en, this message translates to:
  /// **'Pairs not opened rule'**
  String get pairsNotOpenRule;

  /// No description provided for @ruleFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get ruleFlat;

  /// No description provided for @ruleMultiplied.
  ///
  /// In en, this message translates to:
  /// **'Multiplied'**
  String get ruleMultiplied;

  /// No description provided for @deckOutRule.
  ///
  /// In en, this message translates to:
  /// **'Deck runs out'**
  String get deckOutRule;

  /// No description provided for @deckFull.
  ///
  /// In en, this message translates to:
  /// **'Full penalty'**
  String get deckFull;

  /// No description provided for @deckHalf.
  ///
  /// In en, this message translates to:
  /// **'Half penalty'**
  String get deckHalf;

  /// No description provided for @deckCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel hand'**
  String get deckCancel;

  /// No description provided for @kafaRule.
  ///
  /// In en, this message translates to:
  /// **'Kafa'**
  String get kafaRule;

  /// No description provided for @optionOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get optionOn;

  /// No description provided for @optionOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get optionOff;

  /// No description provided for @eldenPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner on hand finish'**
  String get eldenPartner;

  /// No description provided for @partnerPenalty.
  ///
  /// In en, this message translates to:
  /// **'Gets penalty'**
  String get partnerPenalty;

  /// No description provided for @partnerZero.
  ///
  /// In en, this message translates to:
  /// **'Scores 0'**
  String get partnerZero;

  /// No description provided for @finisherPoints.
  ///
  /// In en, this message translates to:
  /// **'Finisher points'**
  String get finisherPoints;

  /// No description provided for @notOpenPoints.
  ///
  /// In en, this message translates to:
  /// **'Not opened points'**
  String get notOpenPoints;

  /// No description provided for @jokerLeftPoints.
  ///
  /// In en, this message translates to:
  /// **'Joker left points'**
  String get jokerLeftPoints;

  /// No description provided for @endMode.
  ///
  /// In en, this message translates to:
  /// **'Ending'**
  String get endMode;

  /// No description provided for @endRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get endRace;

  /// No description provided for @endFixedHands.
  ///
  /// In en, this message translates to:
  /// **'Fixed hands'**
  String get endFixedHands;

  /// No description provided for @endTarget.
  ///
  /// In en, this message translates to:
  /// **'Target score'**
  String get endTarget;

  /// No description provided for @endFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get endFree;

  /// No description provided for @endValue.
  ///
  /// In en, this message translates to:
  /// **'End value'**
  String get endValue;

  /// No description provided for @startPoints.
  ///
  /// In en, this message translates to:
  /// **'Starting points'**
  String get startPoints;

  /// No description provided for @dropProfile.
  ///
  /// In en, this message translates to:
  /// **'Drop profile'**
  String get dropProfile;

  /// No description provided for @optionCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get optionCustom;

  /// No description provided for @dropBase.
  ///
  /// In en, this message translates to:
  /// **'Drop base'**
  String get dropBase;

  /// No description provided for @indicator.
  ///
  /// In en, this message translates to:
  /// **'Indicator'**
  String get indicator;

  /// No description provided for @teamScoring.
  ///
  /// In en, this message translates to:
  /// **'Team scoring'**
  String get teamScoring;

  /// No description provided for @teamTotalScoring.
  ///
  /// In en, this message translates to:
  /// **'Team total'**
  String get teamTotalScoring;

  /// No description provided for @individualScoring.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get individualScoring;

  /// No description provided for @indicatorPoints.
  ///
  /// In en, this message translates to:
  /// **'Indicator points'**
  String get indicatorPoints;

  /// No description provided for @scoringProfile.
  ///
  /// In en, this message translates to:
  /// **'Scoring profile'**
  String get scoringProfile;

  /// No description provided for @profileElKadar.
  ///
  /// In en, this message translates to:
  /// **'Per trick'**
  String get profileElKadar;

  /// No description provided for @profileX10.
  ///
  /// In en, this message translates to:
  /// **'x10'**
  String get profileX10;

  /// No description provided for @zeroPenalty.
  ///
  /// In en, this message translates to:
  /// **'Side bust'**
  String get zeroPenalty;

  /// No description provided for @zeroMode.
  ///
  /// In en, this message translates to:
  /// **'Side bust scoring'**
  String get zeroMode;

  /// No description provided for @zeroBid.
  ///
  /// In en, this message translates to:
  /// **'Bid amount'**
  String get zeroBid;

  /// No description provided for @zeroFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed points'**
  String get zeroFixed;

  /// No description provided for @zeroOff.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get zeroOff;

  /// No description provided for @kozSoz.
  ///
  /// In en, this message translates to:
  /// **'Contract koz match'**
  String get kozSoz;

  /// No description provided for @kozOver.
  ///
  /// In en, this message translates to:
  /// **'Over-contract penalty'**
  String get kozOver;

  /// No description provided for @teamDefenderScoring.
  ///
  /// In en, this message translates to:
  /// **'Defending team scoring'**
  String get teamDefenderScoring;

  /// No description provided for @othersPerTrick.
  ///
  /// In en, this message translates to:
  /// **'Others per trick'**
  String get othersPerTrick;

  /// No description provided for @zeroFixedPoints.
  ///
  /// In en, this message translates to:
  /// **'Fixed side bust points'**
  String get zeroFixedPoints;

  /// No description provided for @kingFirstFourPenalty.
  ///
  /// In en, this message translates to:
  /// **'No trump in first 4 hands'**
  String get kingFirstFourPenalty;

  /// No description provided for @kingBatanRule.
  ///
  /// In en, this message translates to:
  /// **'Bust threshold'**
  String get kingBatanRule;

  /// No description provided for @batanMinus10.
  ///
  /// In en, this message translates to:
  /// **'-10 and below'**
  String get batanMinus10;

  /// No description provided for @batanBelowZero.
  ///
  /// In en, this message translates to:
  /// **'Below 0'**
  String get batanBelowZero;

  /// No description provided for @kingThreshold.
  ///
  /// In en, this message translates to:
  /// **'King making trick threshold'**
  String get kingThreshold;

  /// No description provided for @pointsSuffix.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get pointsSuffix;

  /// No description provided for @pistiPoints.
  ///
  /// In en, this message translates to:
  /// **'Pişti points'**
  String get pistiPoints;

  /// No description provided for @pistiValePoints.
  ///
  /// In en, this message translates to:
  /// **'Jack pişti points'**
  String get pistiValePoints;

  /// No description provided for @pistiAcePoints.
  ///
  /// In en, this message translates to:
  /// **'Ace points'**
  String get pistiAcePoints;

  /// No description provided for @pistiJackPoints.
  ///
  /// In en, this message translates to:
  /// **'Jack points'**
  String get pistiJackPoints;

  /// No description provided for @pistiSinek2Points.
  ///
  /// In en, this message translates to:
  /// **'2 of clubs points'**
  String get pistiSinek2Points;

  /// No description provided for @pistiKaro10Points.
  ///
  /// In en, this message translates to:
  /// **'10 of diamonds points'**
  String get pistiKaro10Points;

  /// No description provided for @pistiMostCardsPoints.
  ///
  /// In en, this message translates to:
  /// **'Most cards points'**
  String get pistiMostCardsPoints;

  /// No description provided for @tavlaPreset.
  ///
  /// In en, this message translates to:
  /// **'Backgammon rules'**
  String get tavlaPreset;

  /// No description provided for @presetTraditional.
  ///
  /// In en, this message translates to:
  /// **'Traditional'**
  String get presetTraditional;

  /// No description provided for @presetModern.
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get presetModern;

  /// No description provided for @cube.
  ///
  /// In en, this message translates to:
  /// **'Doubling cube'**
  String get cube;

  /// No description provided for @katmerli.
  ///
  /// In en, this message translates to:
  /// **'Katmerli'**
  String get katmerli;

  /// No description provided for @crawford.
  ///
  /// In en, this message translates to:
  /// **'Crawford'**
  String get crawford;

  /// No description provided for @tavlaNormalPoints.
  ///
  /// In en, this message translates to:
  /// **'Normal points'**
  String get tavlaNormalPoints;

  /// No description provided for @tavlaMarsPoints.
  ///
  /// In en, this message translates to:
  /// **'Mars points'**
  String get tavlaMarsPoints;

  /// No description provided for @tavlaKatmerliPoints.
  ///
  /// In en, this message translates to:
  /// **'Katmerli points'**
  String get tavlaKatmerliPoints;

  /// No description provided for @customGames.
  ///
  /// In en, this message translates to:
  /// **'Custom games'**
  String get customGames;

  /// No description provided for @createCustomGame.
  ///
  /// In en, this message translates to:
  /// **'Create custom game'**
  String get createCustomGame;

  /// No description provided for @customGameName.
  ///
  /// In en, this message translates to:
  /// **'Game name'**
  String get customGameName;

  /// No description provided for @customNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Game name is required.'**
  String get customNameRequired;

  /// No description provided for @noCustomGames.
  ///
  /// In en, this message translates to:
  /// **'No custom games yet.'**
  String get noCustomGames;

  /// No description provided for @minPlayers.
  ///
  /// In en, this message translates to:
  /// **'Minimum players'**
  String get minPlayers;

  /// No description provided for @maxPlayers.
  ///
  /// In en, this message translates to:
  /// **'Maximum players'**
  String get maxPlayers;

  /// No description provided for @winnerDirection.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get winnerDirection;

  /// No description provided for @winnerHigh.
  ///
  /// In en, this message translates to:
  /// **'Highest score'**
  String get winnerHigh;

  /// No description provided for @winnerLow.
  ///
  /// In en, this message translates to:
  /// **'Lowest score'**
  String get winnerLow;

  /// No description provided for @startingScore.
  ///
  /// In en, this message translates to:
  /// **'Starting score'**
  String get startingScore;

  /// No description provided for @quickButtons.
  ///
  /// In en, this message translates to:
  /// **'Quick buttons'**
  String get quickButtons;

  /// No description provided for @penaltyPresets.
  ///
  /// In en, this message translates to:
  /// **'Penalty presets'**
  String get penaltyPresets;

  /// No description provided for @presetLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get presetLabel;

  /// No description provided for @presetPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get presetPoints;

  /// No description provided for @addPreset.
  ///
  /// In en, this message translates to:
  /// **'Add row'**
  String get addPreset;

  /// No description provided for @deleteCustomGame.
  ///
  /// In en, this message translates to:
  /// **'Delete custom game'**
  String get deleteCustomGame;

  /// No description provided for @deleteCustomGameConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this custom game definition? Started games are not affected.'**
  String get deleteCustomGameConfirm;

  /// No description provided for @playerRange.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} players'**
  String playerRange(int min, int max);

  /// No description provided for @customSetupSummary.
  ///
  /// In en, this message translates to:
  /// **'Definition options cannot be changed during setup.'**
  String get customSetupSummary;

  /// No description provided for @selectionOrder.
  ///
  /// In en, this message translates to:
  /// **'Selection order {order}'**
  String selectionOrder(int order);

  /// No description provided for @totalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get totalsTitle;

  /// No description provided for @inHandPenalties.
  ///
  /// In en, this message translates to:
  /// **'In-Hand Penalties'**
  String get inHandPenalties;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @penaltyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete penalty?'**
  String get penaltyDeleteTitle;

  /// No description provided for @penaltyDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'The {label} penalty ({points} points) will be deleted.'**
  String penaltyDeleteConfirm(String label, int points);

  /// No description provided for @penaltyIslekTas.
  ///
  /// In en, this message translates to:
  /// **'Working Tile Discard'**
  String get penaltyIslekTas;

  /// No description provided for @penaltyOkeyAtma.
  ///
  /// In en, this message translates to:
  /// **'Joker Discard'**
  String get penaltyOkeyAtma;

  /// No description provided for @penaltyGeriToplama.
  ///
  /// In en, this message translates to:
  /// **'Taking Back Opened Tiles'**
  String get penaltyGeriToplama;

  /// No description provided for @penaltyOkeyAlinmasi.
  ///
  /// In en, this message translates to:
  /// **'Your Joker Taken'**
  String get penaltyOkeyAlinmasi;

  /// No description provided for @penaltyElGosterme.
  ///
  /// In en, this message translates to:
  /// **'Showing Hand'**
  String get penaltyElGosterme;

  /// No description provided for @penaltyIslerAtma.
  ///
  /// In en, this message translates to:
  /// **'Tile Discard'**
  String get penaltyIslerAtma;

  /// No description provided for @speakerBonusTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaker Bonus'**
  String get speakerBonusTitle;

  /// No description provided for @kingSelector.
  ///
  /// In en, this message translates to:
  /// **'Selector: {name}'**
  String kingSelector(String name);

  /// No description provided for @kingTaker.
  ///
  /// In en, this message translates to:
  /// **'Caller: {name}'**
  String kingTaker(String name);

  /// No description provided for @kingUnitPoints.
  ///
  /// In en, this message translates to:
  /// **'Unit: {points} points'**
  String kingUnitPoints(int points);

  /// No description provided for @kingCountsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter how many tricks/cards each player took'**
  String get kingCountsHint;

  /// No description provided for @kingRightsChoice.
  ///
  /// In en, this message translates to:
  /// **'{name} — Penalty games left: {penalties}, Trump games left: {trumps}'**
  String kingRightsChoice(String name, int penalties, int trumps);

  /// No description provided for @kingRightsFixed.
  ///
  /// In en, this message translates to:
  /// **'{name} — trump rounds left: {count}/2'**
  String kingRightsFixed(String name, int count);

  /// No description provided for @leaderGap.
  ///
  /// In en, this message translates to:
  /// **'Leader: {name} · Gap: {gap}'**
  String leaderGap(String name, int gap);

  /// No description provided for @homeTagline.
  ///
  /// In en, this message translates to:
  /// **'Scorebook · Tally Night'**
  String get homeTagline;

  /// No description provided for @homeNewGameSub.
  ///
  /// In en, this message translates to:
  /// **'Choose a game and start'**
  String get homeNewGameSub;

  /// No description provided for @homeHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Completed games'**
  String get homeHistorySub;

  /// No description provided for @homeStatisticsSub.
  ///
  /// In en, this message translates to:
  /// **'Player and game statistics'**
  String get homeStatisticsSub;

  /// No description provided for @homeSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Language, theme and app settings'**
  String get homeSettingsSub;

  /// No description provided for @toolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dice, coin flip, timer and name picker'**
  String get toolsSubtitle;

  /// No description provided for @homeFooter.
  ///
  /// In en, this message translates to:
  /// **'Tally Night · Scorebook v{arg1}'**
  String homeFooter(String arg1);

  /// No description provided for @playersRegistered.
  ///
  /// In en, this message translates to:
  /// **'{arg1, plural, one{{arg1} player registered} other{{arg1} players registered}}'**
  String playersRegistered(int arg1);

  /// No description provided for @playersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search players'**
  String get playersSearchHint;

  /// No description provided for @shareColumnPlayer.
  ///
  /// In en, this message translates to:
  /// **'PLAYER'**
  String get shareColumnPlayer;

  /// No description provided for @shareColumnScore.
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get shareColumnScore;

  /// No description provided for @shareWinnerFormat.
  ///
  /// In en, this message translates to:
  /// **'Winner: {arg1}'**
  String shareWinnerFormat(String arg1);

  /// No description provided for @shareFooter.
  ///
  /// In en, this message translates to:
  /// **'Çetele · Tally Night'**
  String get shareFooter;

  /// No description provided for @shareChooserTitle.
  ///
  /// In en, this message translates to:
  /// **'Share score'**
  String get shareChooserTitle;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Çetele - Tally Night'**
  String get appName;

  /// No description provided for @loadingContentDescription.
  ///
  /// In en, this message translates to:
  /// **'Loading Çetele'**
  String get loadingContentDescription;

  /// No description provided for @homeNewGame.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get homeNewGame;

  /// No description provided for @homeContinueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue Game'**
  String get homeContinueGame;

  /// No description provided for @homeOtherActiveGames.
  ///
  /// In en, this message translates to:
  /// **'Other games in progress ({arg1})'**
  String homeOtherActiveGames(int arg1);

  /// No description provided for @homeExpandOtherGames.
  ///
  /// In en, this message translates to:
  /// **'Show other games'**
  String get homeExpandOtherGames;

  /// No description provided for @homeCollapseOtherGames.
  ///
  /// In en, this message translates to:
  /// **'Hide other games'**
  String get homeCollapseOtherGames;

  /// No description provided for @homePlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get homePlayers;

  /// No description provided for @homeHistory.
  ///
  /// In en, this message translates to:
  /// **'Game History'**
  String get homeHistory;

  /// No description provided for @homeStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get homeStatistics;

  /// No description provided for @homeSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettings;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @playersTitle.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get playersTitle;

  /// No description provided for @playersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Player'**
  String get playersAdd;

  /// No description provided for @playersEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Player'**
  String get playersEditTitle;

  /// No description provided for @playersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No players yet'**
  String get playersEmptyTitle;

  /// No description provided for @playersEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Start by adding your first player.'**
  String get playersEmptySub;

  /// No description provided for @playersNoResultTitle.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get playersNoResultTitle;

  /// No description provided for @playersNoResultSub.
  ///
  /// In en, this message translates to:
  /// **'No players match your search.'**
  String get playersNoResultSub;

  /// No description provided for @fieldFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get fieldFirstName;

  /// No description provided for @fieldLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name (optional)'**
  String get fieldLastName;

  /// No description provided for @playerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'First name is required'**
  String get playerNameRequired;

  /// No description provided for @playerDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This player is already registered'**
  String get playerDuplicate;

  /// No description provided for @playerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {arg1}?'**
  String playerDeleteTitle(String arg1);

  /// No description provided for @playerDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'The player will be removed from the list; their past games and statistics will be kept. You can add a new player with the same name.'**
  String get playerDeleteConfirm;

  /// No description provided for @playerRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get playerRemoveAction;

  /// No description provided for @gamesTitle.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get gamesTitle;

  /// No description provided for @gamesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the game you want to play'**
  String get gamesSubtitle;

  /// No description provided for @gamesComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get gamesComingSoon;

  /// No description provided for @gamesComingSoonMsg.
  ///
  /// In en, this message translates to:
  /// **'This game is coming very soon.'**
  String get gamesComingSoonMsg;

  /// No description provided for @gameKut.
  ///
  /// In en, this message translates to:
  /// **'Amerikano (Küt)'**
  String get gameKut;

  /// No description provided for @gameKutSub.
  ///
  /// In en, this message translates to:
  /// **'Score tracking with series and tasks'**
  String get gameKutSub;

  /// No description provided for @gameKing.
  ///
  /// In en, this message translates to:
  /// **'King'**
  String get gameKing;

  /// No description provided for @gameKingSub.
  ///
  /// In en, this message translates to:
  /// **'Penalties and trumps · 20 hands'**
  String get gameKingSub;

  /// No description provided for @game101.
  ///
  /// In en, this message translates to:
  /// **'101 Okey'**
  String get game101;

  /// No description provided for @game101Sub.
  ///
  /// In en, this message translates to:
  /// **'Single and teams · penalties and finishes'**
  String get game101Sub;

  /// No description provided for @gameOkey.
  ///
  /// In en, this message translates to:
  /// **'Classic Okey'**
  String get gameOkey;

  /// No description provided for @gameOkeySub.
  ///
  /// In en, this message translates to:
  /// **'Fixed hands or race to zero'**
  String get gameOkeySub;

  /// No description provided for @gameBatak.
  ///
  /// In en, this message translates to:
  /// **'Batak'**
  String get gameBatak;

  /// No description provided for @gameBatakSub.
  ///
  /// In en, this message translates to:
  /// **'Contract, teams and Trump Spades'**
  String get gameBatakSub;

  /// No description provided for @gamePisti.
  ///
  /// In en, this message translates to:
  /// **'Pişti'**
  String get gamePisti;

  /// No description provided for @gamePistiSub.
  ///
  /// In en, this message translates to:
  /// **'Race to target with pisti and card points'**
  String get gamePistiSub;

  /// No description provided for @gameTavla.
  ///
  /// In en, this message translates to:
  /// **'Backgammon'**
  String get gameTavla;

  /// No description provided for @gameTavlaSub.
  ///
  /// In en, this message translates to:
  /// **'Match tracking with gammon and cube'**
  String get gameTavlaSub;

  /// No description provided for @gameCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Game'**
  String get gameCustom;

  /// No description provided for @gameCustomSub.
  ///
  /// In en, this message translates to:
  /// **'Build your own scoreboard'**
  String get gameCustomSub;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Game History'**
  String get historyTitle;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No completed games yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Played games will be listed here.'**
  String get historyEmptySub;

  /// No description provided for @statisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statisticsTitle;

  /// No description provided for @statisticsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No statistics yet'**
  String get statisticsEmptyTitle;

  /// No description provided for @statisticsEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Statistics will appear here as you play.'**
  String get statisticsEmptySub;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSoundSub.
  ///
  /// In en, this message translates to:
  /// **'Score and penalty sounds'**
  String get settingsSoundSub;

  /// No description provided for @settingsVibrationSub.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get settingsVibrationSub;

  /// No description provided for @settingsKeepScreen.
  ///
  /// In en, this message translates to:
  /// **'Keep Screen On'**
  String get settingsKeepScreen;

  /// No description provided for @settingsKeepScreenSub.
  ///
  /// In en, this message translates to:
  /// **'Screen will not dim during games'**
  String get settingsKeepScreenSub;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {arg1}'**
  String settingsVersion(String arg1);

  /// No description provided for @homeContinueTitle.
  ///
  /// In en, this message translates to:
  /// **'Game in Progress'**
  String get homeContinueTitle;

  /// No description provided for @homeContinueSub.
  ///
  /// In en, this message translates to:
  /// **'Continue your unfinished Küt game'**
  String get homeContinueSub;

  /// No description provided for @kutSeriesFormat.
  ///
  /// In en, this message translates to:
  /// **'Series {arg1}'**
  String kutSeriesFormat(int arg1);

  /// No description provided for @kutDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get kutDetails;

  /// No description provided for @kutSelectPlayersTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Players'**
  String get kutSelectPlayersTitle;

  /// No description provided for @kutMinPlayers.
  ///
  /// In en, this message translates to:
  /// **'Select at least 2 players to play ({arg1} selected)'**
  String kutMinPlayers(int arg1);

  /// No description provided for @kutSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Amerikano Setup'**
  String get kutSetupTitle;

  /// No description provided for @kutSetupSeries.
  ///
  /// In en, this message translates to:
  /// **'Game Series'**
  String get kutSetupSeries;

  /// No description provided for @kutSetupMode.
  ///
  /// In en, this message translates to:
  /// **'Game Mode'**
  String get kutSetupMode;

  /// No description provided for @kutModeSelectable.
  ///
  /// In en, this message translates to:
  /// **'Selectable'**
  String get kutModeSelectable;

  /// No description provided for @kutModeSelectableSub.
  ///
  /// In en, this message translates to:
  /// **'The speaker picks a task each round'**
  String get kutModeSelectableSub;

  /// No description provided for @kutModeSequential.
  ///
  /// In en, this message translates to:
  /// **'Sequential'**
  String get kutModeSequential;

  /// No description provided for @kutModeSequentialSub.
  ///
  /// In en, this message translates to:
  /// **'Tasks follow the series order'**
  String get kutModeSequentialSub;

  /// No description provided for @kutSeriesDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Series Details — {arg1} ({arg2})'**
  String kutSeriesDetailsTitle(String arg1, String arg2);

  /// No description provided for @kutSeriesDetailsNote.
  ///
  /// In en, this message translates to:
  /// **'Total game count includes Finish From Hand, which is always the final game.'**
  String get kutSeriesDetailsNote;

  /// No description provided for @kutSeatOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Seat Order'**
  String get kutSeatOrderTitle;

  /// No description provided for @kutSeatOrderSub.
  ///
  /// In en, this message translates to:
  /// **'Reorder players with the arrow buttons or shuffle randomly.'**
  String get kutSeatOrderSub;

  /// No description provided for @kutFirstSpeakerTitle.
  ///
  /// In en, this message translates to:
  /// **'First Speaker'**
  String get kutFirstSpeakerTitle;

  /// No description provided for @kutFirstSpeakerSub.
  ///
  /// In en, this message translates to:
  /// **'Choose who starts the game.'**
  String get kutFirstSpeakerSub;

  /// No description provided for @kutReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Game Ready'**
  String get kutReadyTitle;

  /// No description provided for @kutReadySeries.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get kutReadySeries;

  /// No description provided for @kutReadyMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get kutReadyMode;

  /// No description provided for @kutReadyPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players ({arg1})'**
  String kutReadyPlayers(int arg1);

  /// No description provided for @kutReadyFirstSpeaker.
  ///
  /// In en, this message translates to:
  /// **'First speaker'**
  String get kutReadyFirstSpeaker;

  /// No description provided for @kutOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get kutOn;

  /// No description provided for @kutOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get kutOff;

  /// No description provided for @kutMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get kutMoveUp;

  /// No description provided for @kutMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get kutMoveDown;

  /// No description provided for @kutStartGame.
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get kutStartGame;

  /// No description provided for @kutContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get kutContinue;

  /// No description provided for @kutRoundFormat.
  ///
  /// In en, this message translates to:
  /// **'Game {arg1} / {arg2}'**
  String kutRoundFormat(int arg1, int arg2);

  /// No description provided for @kutTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get kutTaskTitle;

  /// No description provided for @kutTaskNotSelected.
  ///
  /// In en, this message translates to:
  /// **'No task selected'**
  String get kutTaskNotSelected;

  /// No description provided for @kutTaskSelectFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick the task to play first.'**
  String get kutTaskSelectFirst;

  /// No description provided for @kutSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get kutSpeaker;

  /// No description provided for @kutLeader.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get kutLeader;

  /// No description provided for @kutSelectTask.
  ///
  /// In en, this message translates to:
  /// **'Pick Task'**
  String get kutSelectTask;

  /// No description provided for @kutEnterScores.
  ///
  /// In en, this message translates to:
  /// **'Enter Scores'**
  String get kutEnterScores;

  /// No description provided for @kutAddPenalty.
  ///
  /// In en, this message translates to:
  /// **'Add Penalty'**
  String get kutAddPenalty;

  /// No description provided for @kutAddPenaltyTo.
  ///
  /// In en, this message translates to:
  /// **'Penalty for whom?'**
  String get kutAddPenaltyTo;

  /// No description provided for @kutPenaltyIsler.
  ///
  /// In en, this message translates to:
  /// **'Tile Discard'**
  String get kutPenaltyIsler;

  /// No description provided for @kutPenaltyPointsFormat.
  ///
  /// In en, this message translates to:
  /// **'{arg1} points'**
  String kutPenaltyPointsFormat(int arg1);

  /// No description provided for @kutPenaltyChipFormat.
  ///
  /// In en, this message translates to:
  /// **'Penalty: {arg1}'**
  String kutPenaltyChipFormat(int arg1);

  /// No description provided for @kutTaskSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Selection'**
  String get kutTaskSelectionTitle;

  /// No description provided for @kutTaskSelectionSub.
  ///
  /// In en, this message translates to:
  /// **'{arg1} will pick a task'**
  String kutTaskSelectionSub(String arg1);

  /// No description provided for @kutSpecialGames.
  ///
  /// In en, this message translates to:
  /// **'Special Games'**
  String get kutSpecialGames;

  /// No description provided for @kutLockedFinal.
  ///
  /// In en, this message translates to:
  /// **'Always the final game'**
  String get kutLockedFinal;

  /// No description provided for @kutScoreEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Score Entry'**
  String get kutScoreEntryTitle;

  /// No description provided for @kutScoreEntrySub.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 for the player who finished. Everyone counts their own remaining cards and announces the total.'**
  String get kutScoreEntrySub;

  /// No description provided for @kutFinishedQuick.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get kutFinishedQuick;

  /// No description provided for @kutScoreEntryError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid score for every player.'**
  String get kutScoreEntryError;

  /// No description provided for @kutResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Round Result'**
  String get kutResultTitle;

  /// No description provided for @kutTotalPoints.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get kutTotalPoints;

  /// No description provided for @kutFinishGame.
  ///
  /// In en, this message translates to:
  /// **'Finish Game'**
  String get kutFinishGame;

  /// No description provided for @kutWinnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get kutWinnerTitle;

  /// No description provided for @kutTieTitle.
  ///
  /// In en, this message translates to:
  /// **'Tie'**
  String get kutTieTitle;

  /// No description provided for @kutFinalRanking.
  ///
  /// In en, this message translates to:
  /// **'Final Ranking'**
  String get kutFinalRanking;

  /// No description provided for @kutHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get kutHome;

  /// No description provided for @kutRematch.
  ///
  /// In en, this message translates to:
  /// **'New Game with Same Players'**
  String get kutRematch;

  /// No description provided for @kutExitGame.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get kutExitGame;

  /// No description provided for @kutTaskOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'1 Triple Set'**
  String get kutTaskOneTripleSet;

  /// No description provided for @kutTaskOneTripleRun.
  ///
  /// In en, this message translates to:
  /// **'1 Triple Run'**
  String get kutTaskOneTripleRun;

  /// No description provided for @kutTaskOneTripleSetOneTripleRun.
  ///
  /// In en, this message translates to:
  /// **'1 Triple Set + 1 Triple Run'**
  String get kutTaskOneTripleSetOneTripleRun;

  /// No description provided for @kutTaskTwoTripleSets.
  ///
  /// In en, this message translates to:
  /// **'2 Triple Sets'**
  String get kutTaskTwoTripleSets;

  /// No description provided for @kutTaskTwoTripleRuns.
  ///
  /// In en, this message translates to:
  /// **'2 Triple Runs'**
  String get kutTaskTwoTripleRuns;

  /// No description provided for @kutTaskTwoTripleSetsOneTripleRun.
  ///
  /// In en, this message translates to:
  /// **'2 Triple Sets + 1 Triple Run'**
  String get kutTaskTwoTripleSetsOneTripleRun;

  /// No description provided for @kutTaskTwoTripleRunsOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'2 Triple Runs + 1 Triple Set'**
  String get kutTaskTwoTripleRunsOneTripleSet;

  /// No description provided for @kutTaskTwoTripleRunsTwoTripleSets.
  ///
  /// In en, this message translates to:
  /// **'2 Triple Runs + 2 Triple Sets'**
  String get kutTaskTwoTripleRunsTwoTripleSets;

  /// No description provided for @kutTaskThreeTripleSets.
  ///
  /// In en, this message translates to:
  /// **'3 Triple Sets'**
  String get kutTaskThreeTripleSets;

  /// No description provided for @kutTaskThreeTripleRuns.
  ///
  /// In en, this message translates to:
  /// **'3 Triple Runs'**
  String get kutTaskThreeTripleRuns;

  /// No description provided for @kutTaskThreeTripleSetsOneTripleRun.
  ///
  /// In en, this message translates to:
  /// **'3 Triple Sets + 1 Triple Run'**
  String get kutTaskThreeTripleSetsOneTripleRun;

  /// No description provided for @kutTaskThreeTripleRunsOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'3 Triple Runs + 1 Triple Set'**
  String get kutTaskThreeTripleRunsOneTripleSet;

  /// No description provided for @kutTaskFourTripleSets.
  ///
  /// In en, this message translates to:
  /// **'4 Triple Sets'**
  String get kutTaskFourTripleSets;

  /// No description provided for @kutTaskFourTripleRuns.
  ///
  /// In en, this message translates to:
  /// **'4 Triple Runs'**
  String get kutTaskFourTripleRuns;

  /// No description provided for @kutTaskOneFourSet.
  ///
  /// In en, this message translates to:
  /// **'1 Four Set'**
  String get kutTaskOneFourSet;

  /// No description provided for @kutTaskOneFourRun.
  ///
  /// In en, this message translates to:
  /// **'1 Four Run'**
  String get kutTaskOneFourRun;

  /// No description provided for @kutTaskOneFourSetOneFourRun.
  ///
  /// In en, this message translates to:
  /// **'1 Four Set + 1 Four Run'**
  String get kutTaskOneFourSetOneFourRun;

  /// No description provided for @kutTaskOneFourSetOneTripleRun.
  ///
  /// In en, this message translates to:
  /// **'1 Four Set + 1 Triple Run'**
  String get kutTaskOneFourSetOneTripleRun;

  /// No description provided for @kutTaskOneFourRunOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'1 Four Run + 1 Triple Set'**
  String get kutTaskOneFourRunOneTripleSet;

  /// No description provided for @kutTaskTwoFourSets.
  ///
  /// In en, this message translates to:
  /// **'2 Four Sets'**
  String get kutTaskTwoFourSets;

  /// No description provided for @kutTaskTwoFourRuns.
  ///
  /// In en, this message translates to:
  /// **'2 Four Runs'**
  String get kutTaskTwoFourRuns;

  /// No description provided for @kutTaskTwoFourSetsOneFourRun.
  ///
  /// In en, this message translates to:
  /// **'2 Four Sets + 1 Four Run'**
  String get kutTaskTwoFourSetsOneFourRun;

  /// No description provided for @kutTaskTwoFourRunsOneFourSet.
  ///
  /// In en, this message translates to:
  /// **'2 Four Runs + 1 Four Set'**
  String get kutTaskTwoFourRunsOneFourSet;

  /// No description provided for @kutTaskThreeFourSets.
  ///
  /// In en, this message translates to:
  /// **'3 Four Sets'**
  String get kutTaskThreeFourSets;

  /// No description provided for @kutTaskThreeFourRuns.
  ///
  /// In en, this message translates to:
  /// **'3 Four Runs'**
  String get kutTaskThreeFourRuns;

  /// No description provided for @kutTaskOneFiveRun.
  ///
  /// In en, this message translates to:
  /// **'1 Five Run'**
  String get kutTaskOneFiveRun;

  /// No description provided for @kutTaskTwoFiveRuns.
  ///
  /// In en, this message translates to:
  /// **'2 Five Runs'**
  String get kutTaskTwoFiveRuns;

  /// No description provided for @kutTaskOneSixRun.
  ///
  /// In en, this message translates to:
  /// **'1 Six Run'**
  String get kutTaskOneSixRun;

  /// No description provided for @kutTaskTwoSixRuns.
  ///
  /// In en, this message translates to:
  /// **'2 Six Runs'**
  String get kutTaskTwoSixRuns;

  /// No description provided for @kutTaskOneSevenRun.
  ///
  /// In en, this message translates to:
  /// **'1 Seven Run'**
  String get kutTaskOneSevenRun;

  /// No description provided for @kutTaskOneEightRun.
  ///
  /// In en, this message translates to:
  /// **'1 Eight Run'**
  String get kutTaskOneEightRun;

  /// No description provided for @kutTaskOneFiveRunOneFourSet.
  ///
  /// In en, this message translates to:
  /// **'1 Five Run + 1 Four Set'**
  String get kutTaskOneFiveRunOneFourSet;

  /// No description provided for @kutTaskOneSixRunOneFourSet.
  ///
  /// In en, this message translates to:
  /// **'1 Six Run + 1 Four Set'**
  String get kutTaskOneSixRunOneFourSet;

  /// No description provided for @kutTaskOneSevenRunOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'1 Seven Run + 1 Triple Set'**
  String get kutTaskOneSevenRunOneTripleSet;

  /// No description provided for @kutTaskOneEightRunOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'1 Eight Run + 1 Triple Set'**
  String get kutTaskOneEightRunOneTripleSet;

  /// No description provided for @kutTaskThreePairs.
  ///
  /// In en, this message translates to:
  /// **'3 Pairs'**
  String get kutTaskThreePairs;

  /// No description provided for @kutTaskFourPairs.
  ///
  /// In en, this message translates to:
  /// **'4 Pairs'**
  String get kutTaskFourPairs;

  /// No description provided for @kutTaskFivePairs.
  ///
  /// In en, this message translates to:
  /// **'5 Pairs'**
  String get kutTaskFivePairs;

  /// No description provided for @kutTaskSixPairs.
  ///
  /// In en, this message translates to:
  /// **'6 Pairs'**
  String get kutTaskSixPairs;

  /// No description provided for @kutTaskSevenPairs.
  ///
  /// In en, this message translates to:
  /// **'7 Pairs'**
  String get kutTaskSevenPairs;

  /// No description provided for @kutTaskThreePairsOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'3 Pairs + 1 Triple Set'**
  String get kutTaskThreePairsOneTripleSet;

  /// No description provided for @kutTaskThreePairsOneTripleRun.
  ///
  /// In en, this message translates to:
  /// **'3 Pairs + 1 Triple Run'**
  String get kutTaskThreePairsOneTripleRun;

  /// No description provided for @kutTaskThreePairsOneFourSet.
  ///
  /// In en, this message translates to:
  /// **'3 Pairs + 1 Four Set'**
  String get kutTaskThreePairsOneFourSet;

  /// No description provided for @kutTaskThreePairsOneFourRun.
  ///
  /// In en, this message translates to:
  /// **'3 Pairs + 1 Four Run'**
  String get kutTaskThreePairsOneFourRun;

  /// No description provided for @kutTaskThreePairsOneFiveRun.
  ///
  /// In en, this message translates to:
  /// **'3 Pairs + 1 Five Run'**
  String get kutTaskThreePairsOneFiveRun;

  /// No description provided for @kutTaskFourPairsOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'4 Pairs + 1 Triple Set'**
  String get kutTaskFourPairsOneTripleSet;

  /// No description provided for @kutTaskFourPairsOneTripleRun.
  ///
  /// In en, this message translates to:
  /// **'4 Pairs + 1 Triple Run'**
  String get kutTaskFourPairsOneTripleRun;

  /// No description provided for @kutTaskFourPairsOneFourSet.
  ///
  /// In en, this message translates to:
  /// **'4 Pairs + 1 Four Set'**
  String get kutTaskFourPairsOneFourSet;

  /// No description provided for @kutTaskFourPairsOneFourRun.
  ///
  /// In en, this message translates to:
  /// **'4 Pairs + 1 Four Run'**
  String get kutTaskFourPairsOneFourRun;

  /// No description provided for @kutTaskArabitis.
  ///
  /// In en, this message translates to:
  /// **'Arabitiş'**
  String get kutTaskArabitis;

  /// No description provided for @kutTaskFinalRound.
  ///
  /// In en, this message translates to:
  /// **'Finish From Hand'**
  String get kutTaskFinalRound;

  /// No description provided for @kutCustomSeriesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Custom Series'**
  String get kutCustomSeriesTitle;

  /// No description provided for @kutCustomEmpty.
  ///
  /// In en, this message translates to:
  /// **'No custom series yet. Create and save your own task set.'**
  String get kutCustomEmpty;

  /// No description provided for @kutCustomCreateButton.
  ///
  /// In en, this message translates to:
  /// **'New Custom Series'**
  String get kutCustomCreateButton;

  /// No description provided for @kutCustomCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Custom Series'**
  String get kutCustomCreateTitle;

  /// No description provided for @kutCustomNameHint.
  ///
  /// In en, this message translates to:
  /// **'Set name'**
  String get kutCustomNameHint;

  /// No description provided for @kutCustomNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Set name is required'**
  String get kutCustomNameRequired;

  /// No description provided for @kutCustomTasksHint.
  ///
  /// In en, this message translates to:
  /// **'Tap tasks to add them in order. You can remove a task from the selected list.'**
  String get kutCustomTasksHint;

  /// No description provided for @kutCustomSelectedTasks.
  ///
  /// In en, this message translates to:
  /// **'Selected Tasks'**
  String get kutCustomSelectedTasks;

  /// No description provided for @kutCustomNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks added yet'**
  String get kutCustomNoTasks;

  /// No description provided for @kutCustomSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{arg1} tasks selected'**
  String kutCustomSelectedCount(int arg1);

  /// No description provided for @kutCustomSaved.
  ///
  /// In en, this message translates to:
  /// **'Custom series saved'**
  String get kutCustomSaved;

  /// No description provided for @kutCustomDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {arg1}?'**
  String kutCustomDeleteTitle(String arg1);

  /// No description provided for @kutCustomDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This custom series will be permanently deleted.'**
  String get kutCustomDeleteConfirm;

  /// No description provided for @kutCustomBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get kutCustomBadge;

  /// No description provided for @genericHandFormat.
  ///
  /// In en, this message translates to:
  /// **'Hand {arg1}'**
  String genericHandFormat(int arg1);

  /// No description provided for @genericHandOfFormat.
  ///
  /// In en, this message translates to:
  /// **'Hand {arg1} / {arg2}'**
  String genericHandOfFormat(int arg1, int arg2);

  /// No description provided for @genericNextHand.
  ///
  /// In en, this message translates to:
  /// **'Next Hand'**
  String get genericNextHand;

  /// No description provided for @genericTeamA.
  ///
  /// In en, this message translates to:
  /// **'Team 1'**
  String get genericTeamA;

  /// No description provided for @genericTeamB.
  ///
  /// In en, this message translates to:
  /// **'Team 2'**
  String get genericTeamB;

  /// No description provided for @genericModeSingle.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get genericModeSingle;

  /// No description provided for @genericModeTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get genericModeTeams;

  /// No description provided for @genericEndTitle.
  ///
  /// In en, this message translates to:
  /// **'Ending'**
  String get genericEndTitle;

  /// No description provided for @genericEndTarget.
  ///
  /// In en, this message translates to:
  /// **'Target Points'**
  String get genericEndTarget;

  /// No description provided for @genericEndHands.
  ///
  /// In en, this message translates to:
  /// **'Fixed Number of Hands'**
  String get genericEndHands;

  /// No description provided for @genericPlayersNeeded.
  ///
  /// In en, this message translates to:
  /// **'Select between {arg1} and {arg2} players ({arg3} selected)'**
  String genericPlayersNeeded(int arg1, int arg2, int arg3);

  /// No description provided for @genericExactPlayersNeeded.
  ///
  /// In en, this message translates to:
  /// **'Select exactly {arg1} players ({arg2} selected)'**
  String genericExactPlayersNeeded(int arg1, int arg2);

  /// No description provided for @genericPlayersNeededOptions.
  ///
  /// In en, this message translates to:
  /// **'Select {arg1} players ({arg2} selected)'**
  String genericPlayersNeededOptions(String arg1, int arg2);

  /// No description provided for @kingThresholdTitle.
  ///
  /// In en, this message translates to:
  /// **'King-made threshold (tricks)'**
  String get kingThresholdTitle;

  /// No description provided for @kingSectionEl.
  ///
  /// In en, this message translates to:
  /// **'No Tricks'**
  String get kingSectionEl;

  /// No description provided for @kingSectionKupa.
  ///
  /// In en, this message translates to:
  /// **'No Hearts'**
  String get kingSectionKupa;

  /// No description provided for @kingSectionErkek.
  ///
  /// In en, this message translates to:
  /// **'No Kings'**
  String get kingSectionErkek;

  /// No description provided for @kingSectionKiz.
  ///
  /// In en, this message translates to:
  /// **'No Queens'**
  String get kingSectionKiz;

  /// No description provided for @kingSectionRifki.
  ///
  /// In en, this message translates to:
  /// **'Rıfkı'**
  String get kingSectionRifki;

  /// No description provided for @kingSectionSoniki.
  ///
  /// In en, this message translates to:
  /// **'Last Two'**
  String get kingSectionSoniki;

  /// No description provided for @kingSectionKoz.
  ///
  /// In en, this message translates to:
  /// **'Trump'**
  String get kingSectionKoz;

  /// No description provided for @kingTakerFormat.
  ///
  /// In en, this message translates to:
  /// **'Caller: {arg1}'**
  String kingTakerFormat(String arg1);

  /// No description provided for @kingCountsExpected.
  ///
  /// In en, this message translates to:
  /// **'Total should be {arg1} (entered: {arg2})'**
  String kingCountsExpected(int arg1, int arg2);

  /// No description provided for @kingRifkiSelect.
  ///
  /// In en, this message translates to:
  /// **'Player who took Rıfkı'**
  String get kingRifkiSelect;

  /// No description provided for @kingSoniki12.
  ///
  /// In en, this message translates to:
  /// **'Took the 12th trick'**
  String get kingSoniki12;

  /// No description provided for @kingSoniki13.
  ///
  /// In en, this message translates to:
  /// **'Took the 13th trick'**
  String get kingSoniki13;

  /// No description provided for @kingUnitPointsFormat.
  ///
  /// In en, this message translates to:
  /// **'Unit: {arg1} points'**
  String kingUnitPointsFormat(int arg1);

  /// No description provided for @kingRightsFormat.
  ///
  /// In en, this message translates to:
  /// **'{arg1} — trump rounds left: {arg2}/2'**
  String kingRightsFormat(String arg1, int arg2);

  /// No description provided for @kingMadeBanner.
  ///
  /// In en, this message translates to:
  /// **'King made! Game over.'**
  String get kingMadeBanner;

  /// No description provided for @kingSumZeroOk.
  ///
  /// In en, this message translates to:
  /// **'Totals balance out (0)'**
  String get kingSumZeroOk;

  /// No description provided for @kingSumZeroWarn.
  ///
  /// In en, this message translates to:
  /// **'Totals do not balance out'**
  String get kingSumZeroWarn;

  /// No description provided for @okey101HandsTitle.
  ///
  /// In en, this message translates to:
  /// **'Number of Hands'**
  String get okey101HandsTitle;

  /// No description provided for @okey101LossLast1.
  ///
  /// In en, this message translates to:
  /// **'Only the highest scorer loses'**
  String get okey101LossLast1;

  /// No description provided for @okey101LossLast2.
  ///
  /// In en, this message translates to:
  /// **'The two highest scorers lose'**
  String get okey101LossLast2;

  /// No description provided for @okey101QuickFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished (−101)'**
  String get okey101QuickFinished;

  /// No description provided for @okey101QuickCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'Did Not Open (202)'**
  String get okey101QuickCannotOpen;

  /// No description provided for @okey101QuickCannotDouble.
  ///
  /// In en, this message translates to:
  /// **'Did Not Open Pairs (202)'**
  String get okey101QuickCannotDouble;

  /// No description provided for @okey101FinishTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish Type'**
  String get okey101FinishTypeTitle;

  /// No description provided for @okey101FinishNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal finish'**
  String get okey101FinishNormal;

  /// No description provided for @okey101FinishOkey.
  ///
  /// In en, this message translates to:
  /// **'Finish with joker'**
  String get okey101FinishOkey;

  /// No description provided for @okey101FinishPairs.
  ///
  /// In en, this message translates to:
  /// **'Pairs finish'**
  String get okey101FinishPairs;

  /// No description provided for @okey101FinishPairsOkey.
  ///
  /// In en, this message translates to:
  /// **'Pairs + joker finish'**
  String get okey101FinishPairsOkey;

  /// No description provided for @okey101FinishElden.
  ///
  /// In en, this message translates to:
  /// **'From-hand (head) finish'**
  String get okey101FinishElden;

  /// No description provided for @okey101FinishEldenOkey.
  ///
  /// In en, this message translates to:
  /// **'From-hand + joker finish'**
  String get okey101FinishEldenOkey;

  /// No description provided for @okey101StatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get okey101StatusOpen;

  /// No description provided for @okey101StatusPairs.
  ///
  /// In en, this message translates to:
  /// **'Opened pairs'**
  String get okey101StatusPairs;

  /// No description provided for @okey101StatusNotopen.
  ///
  /// In en, this message translates to:
  /// **'Did not open'**
  String get okey101StatusNotopen;

  /// No description provided for @okey101RemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining tile total (include the joker\'s number if left)'**
  String get okey101RemainingLabel;

  /// No description provided for @okey101JokerLeft.
  ///
  /// In en, this message translates to:
  /// **'Jokers left in hand'**
  String get okey101JokerLeft;

  /// No description provided for @okey101NoFinisher.
  ///
  /// In en, this message translates to:
  /// **'No finisher (tiles ran out)'**
  String get okey101NoFinisher;

  /// No description provided for @okeyClassicFinishPairs.
  ///
  /// In en, this message translates to:
  /// **'Pairs finish'**
  String get okeyClassicFinishPairs;

  /// No description provided for @okeyClassicFinishPairsOkey.
  ///
  /// In en, this message translates to:
  /// **'Pairs + joker finish'**
  String get okeyClassicFinishPairsOkey;

  /// No description provided for @okeyEndFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed Hands'**
  String get okeyEndFixed;

  /// No description provided for @okeyEndRace.
  ///
  /// In en, this message translates to:
  /// **'Race to Zero'**
  String get okeyEndRace;

  /// No description provided for @okeyFixedHandsTitle.
  ///
  /// In en, this message translates to:
  /// **'Number of Hands'**
  String get okeyFixedHandsTitle;

  /// No description provided for @okeyStartPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Starting Points'**
  String get okeyStartPointsTitle;

  /// No description provided for @okeyDropProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop Profile'**
  String get okeyDropProfileTitle;

  /// No description provided for @okeyDrop12.
  ///
  /// In en, this message translates to:
  /// **'1 / 2'**
  String get okeyDrop12;

  /// No description provided for @okeyDrop24.
  ///
  /// In en, this message translates to:
  /// **'2 / 4'**
  String get okeyDrop24;

  /// No description provided for @okeyIndicatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Indicator (holder 0, others −1)'**
  String get okeyIndicatorTitle;

  /// No description provided for @okeyIndicatorSelect.
  ///
  /// In en, this message translates to:
  /// **'Who holds the indicator?'**
  String get okeyIndicatorSelect;

  /// No description provided for @okeyFinisherTitle.
  ///
  /// In en, this message translates to:
  /// **'Finisher'**
  String get okeyFinisherTitle;

  /// No description provided for @okeyNoFinisher.
  ///
  /// In en, this message translates to:
  /// **'No finisher'**
  String get okeyNoFinisher;

  /// No description provided for @okeyFinishNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal finish'**
  String get okeyFinishNormal;

  /// No description provided for @okeyFinishOkey.
  ///
  /// In en, this message translates to:
  /// **'Finish with joker'**
  String get okeyFinishOkey;

  /// No description provided for @okeyRemainingPoints.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {arg1}'**
  String okeyRemainingPoints(int arg1);

  /// No description provided for @batakModeAuction.
  ///
  /// In en, this message translates to:
  /// **'Auction (Single)'**
  String get batakModeAuction;

  /// No description provided for @batakModeTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get batakModeTeams;

  /// No description provided for @batakModeKozMaca.
  ///
  /// In en, this message translates to:
  /// **'Trump Spades'**
  String get batakModeKozMaca;

  /// No description provided for @batakModeGommeli.
  ///
  /// In en, this message translates to:
  /// **'Gömmeli (3 players)'**
  String get batakModeGommeli;

  /// No description provided for @batakProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Auction Scoring'**
  String get batakProfileTitle;

  /// No description provided for @batakProfileEl.
  ///
  /// In en, this message translates to:
  /// **'Tricks taken as-is'**
  String get batakProfileEl;

  /// No description provided for @batakProfileX10.
  ///
  /// In en, this message translates to:
  /// **'10 times'**
  String get batakProfileX10;

  /// No description provided for @batakZeroPenaltyTitle.
  ///
  /// In en, this message translates to:
  /// **'Side Bust (zero tricks penalty)'**
  String get batakZeroPenaltyTitle;

  /// No description provided for @batakBidderTitle.
  ///
  /// In en, this message translates to:
  /// **'Auction Winner (Trump Bidder)'**
  String get batakBidderTitle;

  /// No description provided for @batakBidTitle.
  ///
  /// In en, this message translates to:
  /// **'Bid Value'**
  String get batakBidTitle;

  /// No description provided for @batakTrumpTitle.
  ///
  /// In en, this message translates to:
  /// **'Trump'**
  String get batakTrumpTitle;

  /// No description provided for @batakHandsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tricks Taken'**
  String get batakHandsTitle;

  /// No description provided for @batakMade.
  ///
  /// In en, this message translates to:
  /// **'Bid made'**
  String get batakMade;

  /// No description provided for @batakFailed.
  ///
  /// In en, this message translates to:
  /// **'Bid failed'**
  String get batakFailed;

  /// No description provided for @batakPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Hand Score Preview'**
  String get batakPreviewTitle;

  /// No description provided for @pistiTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get pistiTargetTitle;

  /// No description provided for @pistiSingleHand.
  ///
  /// In en, this message translates to:
  /// **'Single Hand'**
  String get pistiSingleHand;

  /// No description provided for @pistiVale.
  ///
  /// In en, this message translates to:
  /// **'Jack Pişti'**
  String get pistiVale;

  /// No description provided for @pistiAces.
  ///
  /// In en, this message translates to:
  /// **'Ace Count'**
  String get pistiAces;

  /// No description provided for @pistiJacks.
  ///
  /// In en, this message translates to:
  /// **'Jack Count'**
  String get pistiJacks;

  /// No description provided for @pistiSinek2.
  ///
  /// In en, this message translates to:
  /// **'I have the 2 of Clubs'**
  String get pistiSinek2;

  /// No description provided for @pistiKaro10.
  ///
  /// In en, this message translates to:
  /// **'I have the 10 of Diamonds'**
  String get pistiKaro10;

  /// No description provided for @pistiMostCards.
  ///
  /// In en, this message translates to:
  /// **'Most cards'**
  String get pistiMostCards;

  /// No description provided for @pistiSideScoreFormat.
  ///
  /// In en, this message translates to:
  /// **'Hand points: {arg1}'**
  String pistiSideScoreFormat(int arg1);

  /// No description provided for @tavlaWinnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get tavlaWinnerTitle;

  /// No description provided for @tavlaTypeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal Game'**
  String get tavlaTypeNormal;

  /// No description provided for @tavlaTypeMars.
  ///
  /// In en, this message translates to:
  /// **'Gammon'**
  String get tavlaTypeMars;

  /// No description provided for @tavlaTypeKatmerli.
  ///
  /// In en, this message translates to:
  /// **'Backgammon'**
  String get tavlaTypeKatmerli;

  /// No description provided for @tavlaCubeTitle.
  ///
  /// In en, this message translates to:
  /// **'Doubling Cube'**
  String get tavlaCubeTitle;

  /// No description provided for @tavlaCubeOn.
  ///
  /// In en, this message translates to:
  /// **'Cube enabled'**
  String get tavlaCubeOn;

  /// No description provided for @tavlaKatmerliTitle.
  ///
  /// In en, this message translates to:
  /// **'Backgammon'**
  String get tavlaKatmerliTitle;

  /// No description provided for @tavlaPresetTitle.
  ///
  /// In en, this message translates to:
  /// **'Game format'**
  String get tavlaPresetTitle;

  /// No description provided for @tavlaPresetTraditional.
  ///
  /// In en, this message translates to:
  /// **'Traditional'**
  String get tavlaPresetTraditional;

  /// No description provided for @tavlaPresetModern.
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get tavlaPresetModern;

  /// No description provided for @tavlaPresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get tavlaPresetCustom;

  /// No description provided for @tavlaPresetHint.
  ///
  /// In en, this message translates to:
  /// **'Traditional: no cube, backgammon or Crawford (game 1, gammon 2). Modern: all three on. Use the options below for house-rule mixes.'**
  String get tavlaPresetHint;

  /// No description provided for @tavlaTypeDrop.
  ///
  /// In en, this message translates to:
  /// **'Pass (drop)'**
  String get tavlaTypeDrop;

  /// No description provided for @tavlaDropHint.
  ///
  /// In en, this message translates to:
  /// **'The player who passes loses a normal game at the cube value before the double. Select the doubler as winner.'**
  String get tavlaDropHint;

  /// No description provided for @tavlaDropCubeTitle.
  ///
  /// In en, this message translates to:
  /// **'Cube value before the double'**
  String get tavlaDropCubeTitle;

  /// No description provided for @tavlaDeadCubeNote.
  ///
  /// In en, this message translates to:
  /// **'Dead cube game: both players are at match point, the doubling cube cannot be used.'**
  String get tavlaDeadCubeNote;

  /// No description provided for @pistiPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pişti points'**
  String get pistiPointsTitle;

  /// No description provided for @pistiValePointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Jack pişti points'**
  String get pistiValePointsTitle;

  /// No description provided for @pistiAcePointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ace points'**
  String get pistiAcePointsTitle;

  /// No description provided for @pistiJackPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Jack points'**
  String get pistiJackPointsTitle;

  /// No description provided for @pistiSinek2PointsTitle.
  ///
  /// In en, this message translates to:
  /// **'2 of clubs points'**
  String get pistiSinek2PointsTitle;

  /// No description provided for @pistiKaro10PointsTitle.
  ///
  /// In en, this message translates to:
  /// **'10 of diamonds points'**
  String get pistiKaro10PointsTitle;

  /// No description provided for @pistiMostCardsPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Most cards points'**
  String get pistiMostCardsPointsTitle;

  /// No description provided for @tavlaNormalPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Normal game points'**
  String get tavlaNormalPointsTitle;

  /// No description provided for @tavlaMarsPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Gammon points'**
  String get tavlaMarsPointsTitle;

  /// No description provided for @tavlaKatmerliPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Backgammon points'**
  String get tavlaKatmerliPointsTitle;

  /// No description provided for @tavlaKatmerliOn.
  ///
  /// In en, this message translates to:
  /// **'Backgammon enabled'**
  String get tavlaKatmerliOn;

  /// No description provided for @tavlaPointsFormat.
  ///
  /// In en, this message translates to:
  /// **'+{arg1} points'**
  String tavlaPointsFormat(int arg1);

  /// No description provided for @customGamesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Custom Games'**
  String get customGamesTitle;

  /// No description provided for @customGameCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Custom Game'**
  String get customGameCreateTitle;

  /// No description provided for @customGameNameHint.
  ///
  /// In en, this message translates to:
  /// **'Game name'**
  String get customGameNameHint;

  /// No description provided for @customGameNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Game name is required'**
  String get customGameNameRequired;

  /// No description provided for @customGameEmpty.
  ///
  /// In en, this message translates to:
  /// **'No custom games yet. Build your own scoreboard and save it.'**
  String get customGameEmpty;

  /// No description provided for @customGameCreateButton.
  ///
  /// In en, this message translates to:
  /// **'New Custom Game'**
  String get customGameCreateButton;

  /// No description provided for @customGameMinPlayers.
  ///
  /// In en, this message translates to:
  /// **'Min players'**
  String get customGameMinPlayers;

  /// No description provided for @customGameMaxPlayers.
  ///
  /// In en, this message translates to:
  /// **'Max players'**
  String get customGameMaxPlayers;

  /// No description provided for @customGameWinnerHigh.
  ///
  /// In en, this message translates to:
  /// **'Winner: highest points'**
  String get customGameWinnerHigh;

  /// No description provided for @customGameWinnerLow.
  ///
  /// In en, this message translates to:
  /// **'Winner: lowest points'**
  String get customGameWinnerLow;

  /// No description provided for @customGameStartPoints.
  ///
  /// In en, this message translates to:
  /// **'Starting points'**
  String get customGameStartPoints;

  /// No description provided for @customGameQuickTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Score Buttons'**
  String get customGameQuickTitle;

  /// No description provided for @customGamePenaltiesTitle.
  ///
  /// In en, this message translates to:
  /// **'In-Hand Penalty Buttons'**
  String get customGamePenaltiesTitle;

  /// No description provided for @customGameQuickHint.
  ///
  /// In en, this message translates to:
  /// **'Label and value'**
  String get customGameQuickHint;

  /// No description provided for @customGameDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This custom game will be permanently deleted.'**
  String get customGameDeleteConfirm;

  /// No description provided for @customGamePlayersRangeFormat.
  ///
  /// In en, this message translates to:
  /// **'{arg1}–{arg2} players'**
  String customGamePlayersRangeFormat(int arg1, int arg2);

  /// No description provided for @customGameBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom Game'**
  String get customGameBadge;

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historyNoRounds.
  ///
  /// In en, this message translates to:
  /// **'No round records'**
  String get historyNoRounds;

  /// No description provided for @statsPlayersTitle.
  ///
  /// In en, this message translates to:
  /// **'Player Statistics'**
  String get statsPlayersTitle;

  /// No description provided for @statsPlayedFormat.
  ///
  /// In en, this message translates to:
  /// **'Played: {arg1}'**
  String statsPlayedFormat(int arg1);

  /// No description provided for @statsWinsFormat.
  ///
  /// In en, this message translates to:
  /// **'Wins: {arg1}'**
  String statsWinsFormat(int arg1);

  /// No description provided for @statsAvgFormat.
  ///
  /// In en, this message translates to:
  /// **'Avg points: {arg1}'**
  String statsAvgFormat(String arg1);

  /// No description provided for @statsMinmaxFormat.
  ///
  /// In en, this message translates to:
  /// **'Best: {arg1} · Worst: {arg2}'**
  String statsMinmaxFormat(int arg1, int arg2);

  /// No description provided for @statsEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Statistics will appear here as games are finished.'**
  String get statsEmptySub;

  /// No description provided for @genericSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get genericSetupTitle;

  /// No description provided for @genericStartGame.
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get genericStartGame;

  /// No description provided for @genericSaveHand.
  ///
  /// In en, this message translates to:
  /// **'Save Hand'**
  String get genericSaveHand;

  /// No description provided for @genericFinishNow.
  ///
  /// In en, this message translates to:
  /// **'Finish Game'**
  String get genericFinishNow;

  /// No description provided for @genericTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get genericTotalsTitle;

  /// No description provided for @genericModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get genericModeTitle;

  /// No description provided for @genericNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get genericNone;

  /// No description provided for @genericRematch.
  ///
  /// In en, this message translates to:
  /// **'Rematch'**
  String get genericRematch;

  /// No description provided for @genericHomeButton.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get genericHomeButton;

  /// No description provided for @genericGameNotFound.
  ///
  /// In en, this message translates to:
  /// **'No game in progress was found.'**
  String get genericGameNotFound;

  /// No description provided for @genericLoadError.
  ///
  /// In en, this message translates to:
  /// **'The game could not be loaded. Try again.'**
  String get genericLoadError;

  /// No description provided for @genericRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get genericRetry;

  /// No description provided for @genericResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Game in Progress'**
  String get genericResumeTitle;

  /// No description provided for @genericPenaltyTitle.
  ///
  /// In en, this message translates to:
  /// **'In-Hand Penalties'**
  String get genericPenaltyTitle;

  /// No description provided for @genericSelectWinnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Winner'**
  String get genericSelectWinnerTitle;

  /// No description provided for @genericHandSaved.
  ///
  /// In en, this message translates to:
  /// **'Hand saved'**
  String get genericHandSaved;

  /// No description provided for @customGameQuickValueHint.
  ///
  /// In en, this message translates to:
  /// **'Value (+50 / -10)'**
  String get customGameQuickValueHint;

  /// No description provided for @customGameEndNone.
  ///
  /// In en, this message translates to:
  /// **'Free (no ending)'**
  String get customGameEndNone;

  /// No description provided for @customGameAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add Row'**
  String get customGameAddRow;

  /// No description provided for @historyWinnersFormat.
  ///
  /// In en, this message translates to:
  /// **'Winner: {arg1}'**
  String historyWinnersFormat(String arg1);

  /// No description provided for @settingsFeedbackSub.
  ///
  /// In en, this message translates to:
  /// **'Share your thoughts and suggestions with us'**
  String get settingsFeedbackSub;

  /// No description provided for @settingsPrivacySub.
  ///
  /// In en, this message translates to:
  /// **'Read how your data is handled'**
  String get settingsPrivacySub;

  /// No description provided for @feedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write your message and tap Send.'**
  String get feedbackSubtitle;

  /// No description provided for @feedbackNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name (optional)'**
  String get feedbackNameHint;

  /// No description provided for @feedbackMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get feedbackMessageHint;

  /// No description provided for @feedbackNoMailApp.
  ///
  /// In en, this message translates to:
  /// **'No email app found on this device'**
  String get feedbackNoMailApp;

  /// No description provided for @homeActiveGames.
  ///
  /// In en, this message translates to:
  /// **'Games in Progress'**
  String get homeActiveGames;

  /// No description provided for @activeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this game?'**
  String get activeDeleteTitle;

  /// No description provided for @activeDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This unfinished game will be permanently deleted.'**
  String get activeDeleteConfirm;

  /// No description provided for @feedbackSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get feedbackSending;

  /// No description provided for @feedbackSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Message received'**
  String get feedbackSentTitle;

  /// No description provided for @feedbackSentSub.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your feedback.'**
  String get feedbackSentSub;

  /// No description provided for @feedbackSendViaEmail.
  ///
  /// In en, this message translates to:
  /// **'Send via email'**
  String get feedbackSendViaEmail;

  /// No description provided for @feedbackRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get feedbackRetry;

  /// No description provided for @feedbackPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Privacy: When you tap Send, your name (if provided), your message and device info (app version, platform version, device model, language) are sent to us. Your game data stays on your device and is not sent.'**
  String get feedbackPrivacyNote;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @genericUndoSavedHand.
  ///
  /// In en, this message translates to:
  /// **'Undo Last Hand'**
  String get genericUndoSavedHand;

  /// No description provided for @undoConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The last saved hand will be deleted. Are you sure?'**
  String get undoConfirmMessage;

  /// No description provided for @genericLeaderGapFormat.
  ///
  /// In en, this message translates to:
  /// **'Leader: {arg1} · Gap: {arg2}'**
  String genericLeaderGapFormat(String arg1, String arg2);

  /// No description provided for @genericDealerFormat.
  ///
  /// In en, this message translates to:
  /// **'Dealer: {arg1}'**
  String genericDealerFormat(String arg1);

  /// No description provided for @shareScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Score'**
  String get shareScoreTitle;

  /// No description provided for @kingModeTitle.
  ///
  /// In en, this message translates to:
  /// **'King Mode'**
  String get kingModeTitle;

  /// No description provided for @kingModeFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed Sequence'**
  String get kingModeFixed;

  /// No description provided for @kingModeChoice.
  ///
  /// In en, this message translates to:
  /// **'Choice'**
  String get kingModeChoice;

  /// No description provided for @kingMadeRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'King Made Rule'**
  String get kingMadeRuleTitle;

  /// No description provided for @kingOut.
  ///
  /// In en, this message translates to:
  /// **'Survived'**
  String get kingOut;

  /// No description provided for @kingIn.
  ///
  /// In en, this message translates to:
  /// **'Bankrupt'**
  String get kingIn;

  /// No description provided for @kingChooseSection.
  ///
  /// In en, this message translates to:
  /// **'Choose Section'**
  String get kingChooseSection;

  /// No description provided for @kingSelectorFormat.
  ///
  /// In en, this message translates to:
  /// **'Selector: {arg1}'**
  String kingSelectorFormat(String arg1);

  /// No description provided for @kingTrumpTitle.
  ///
  /// In en, this message translates to:
  /// **'Trump Suit'**
  String get kingTrumpTitle;

  /// No description provided for @kingFirstFourTitle.
  ///
  /// In en, this message translates to:
  /// **'First 4 deals penalty only'**
  String get kingFirstFourTitle;

  /// No description provided for @kingBatanTitle.
  ///
  /// In en, this message translates to:
  /// **'Bankrupt threshold'**
  String get kingBatanTitle;

  /// No description provided for @kingBatanMinus10.
  ///
  /// In en, this message translates to:
  /// **'−10 or below'**
  String get kingBatanMinus10;

  /// No description provided for @kingBatanBelowZero.
  ///
  /// In en, this message translates to:
  /// **'Below 0'**
  String get kingBatanBelowZero;

  /// No description provided for @kingBetween.
  ///
  /// In en, this message translates to:
  /// **'In between'**
  String get kingBetween;

  /// No description provided for @kingSectionPlayedFormat.
  ///
  /// In en, this message translates to:
  /// **'{arg1} ({arg2}/2)'**
  String kingSectionPlayedFormat(String arg1, int arg2);

  /// No description provided for @kingCountsMismatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Total does not match'**
  String get kingCountsMismatchTitle;

  /// No description provided for @kingSaveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get kingSaveAnyway;

  /// No description provided for @kingSumOkFormat.
  ///
  /// In en, this message translates to:
  /// **'Totals match the expected sum ({arg1})'**
  String kingSumOkFormat(int arg1);

  /// No description provided for @kingSumWarnFormat.
  ///
  /// In en, this message translates to:
  /// **'Totals do not match the expected sum (expected: {arg1}, total: {arg2})'**
  String kingSumWarnFormat(int arg1, int arg2);

  /// No description provided for @kingElPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Tricks (per trick)'**
  String get kingElPointsTitle;

  /// No description provided for @kingKupaPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Hearts (per heart)'**
  String get kingKupaPointsTitle;

  /// No description provided for @kingErkekPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Kings (per card)'**
  String get kingErkekPointsTitle;

  /// No description provided for @kingKizPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Queens (per queen)'**
  String get kingKizPointsTitle;

  /// No description provided for @kingRifkiPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rıfkı (player who takes it)'**
  String get kingRifkiPointsTitle;

  /// No description provided for @kingSonikiPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Last Two (per trick)'**
  String get kingSonikiPointsTitle;

  /// No description provided for @kingKozPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trump (per trick)'**
  String get kingKozPointsTitle;

  /// No description provided for @batakZeroFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed (−{arg1})'**
  String batakZeroFixed(int arg1);

  /// No description provided for @batakZeroBid.
  ///
  /// In en, this message translates to:
  /// **'Bid Amount'**
  String get batakZeroBid;

  /// No description provided for @batakKozSozTitle.
  ///
  /// In en, this message translates to:
  /// **'Trump Spades Contract'**
  String get batakKozSozTitle;

  /// No description provided for @batakKozSozOn.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get batakKozSozOn;

  /// No description provided for @batakKozSozOff.
  ///
  /// In en, this message translates to:
  /// **'No Contract (Tricks×10)'**
  String get batakKozSozOff;

  /// No description provided for @batakContractTitle.
  ///
  /// In en, this message translates to:
  /// **'Your contract'**
  String get batakContractTitle;

  /// No description provided for @batakOverPenaltyTitle.
  ///
  /// In en, this message translates to:
  /// **'3+ Overtrick Penalty'**
  String get batakOverPenaltyTitle;

  /// No description provided for @batakThreePlayerHint.
  ///
  /// In en, this message translates to:
  /// **'With 3 players, play Gömmeli (16 tricks).'**
  String get batakThreePlayerHint;

  /// No description provided for @batakOthersPerTrickTitle.
  ///
  /// In en, this message translates to:
  /// **'Others (points per trick)'**
  String get batakOthersPerTrickTitle;

  /// No description provided for @batakZeroFixedPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Side bust (fixed penalty)'**
  String get batakZeroFixedPointsTitle;

  /// No description provided for @okey101PartnerZero.
  ///
  /// In en, this message translates to:
  /// **'Partner (0 pts)'**
  String get okey101PartnerZero;

  /// No description provided for @okey101StatusPairsNotopen.
  ///
  /// In en, this message translates to:
  /// **'Did Not Open Pairs'**
  String get okey101StatusPairsNotopen;

  /// No description provided for @okey101KafaTitle.
  ///
  /// In en, this message translates to:
  /// **'Kafa Softening'**
  String get okey101KafaTitle;

  /// No description provided for @okey101PenaltyPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'In-Hand Penalty Points'**
  String get okey101PenaltyPointsTitle;

  /// No description provided for @okeyDropCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get okeyDropCustom;

  /// No description provided for @okeyDropBaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Drop (base)'**
  String get okeyDropBaseTitle;

  /// No description provided for @pointsSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Point settings'**
  String get pointsSettingsTitle;

  /// No description provided for @okey101FinisherPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Finisher points'**
  String get okey101FinisherPointsTitle;

  /// No description provided for @okey101NotopenPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Not-opened points'**
  String get okey101NotopenPointsTitle;

  /// No description provided for @okey101JokerPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Joker left penalty (per joker)'**
  String get okey101JokerPointsTitle;

  /// No description provided for @okey101PairsNotopenRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Went for pairs, did not open'**
  String get okey101PairsNotopenRuleTitle;

  /// No description provided for @okey101PairsNotopenFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat 202 (no multiplier)'**
  String get okey101PairsNotopenFlat;

  /// No description provided for @okey101PairsNotopenMultiplied.
  ///
  /// In en, this message translates to:
  /// **'404 × multiplier'**
  String get okey101PairsNotopenMultiplied;

  /// No description provided for @okey101EldenPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner in straight-out finish'**
  String get okey101EldenPartnerTitle;

  /// No description provided for @okey101EldenPartnerPenalty.
  ///
  /// In en, this message translates to:
  /// **'Pays penalty'**
  String get okey101EldenPartnerPenalty;

  /// No description provided for @okey101EldenPartnerZero.
  ///
  /// In en, this message translates to:
  /// **'Scores 0'**
  String get okey101EldenPartnerZero;

  /// No description provided for @okey101DeckOutTitle.
  ///
  /// In en, this message translates to:
  /// **'If stock runs out, not-opened'**
  String get okey101DeckOutTitle;

  /// No description provided for @okey101DeckOutFull.
  ///
  /// In en, this message translates to:
  /// **'Writes 202'**
  String get okey101DeckOutFull;

  /// No description provided for @okey101DeckOutHalf.
  ///
  /// In en, this message translates to:
  /// **'Writes 101'**
  String get okey101DeckOutHalf;

  /// No description provided for @okey101DeckOutCancel.
  ///
  /// In en, this message translates to:
  /// **'Hand cancelled'**
  String get okey101DeckOutCancel;

  /// No description provided for @okeyDropPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Normal finish drop'**
  String get okeyDropPointsTitle;

  /// No description provided for @okeyIndicatorPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Indicator penalty'**
  String get okeyIndicatorPointsTitle;

  /// No description provided for @tavlaTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Game Type'**
  String get tavlaTypeTitle;

  /// No description provided for @tavlaCrawfordTitle.
  ///
  /// In en, this message translates to:
  /// **'Crawford'**
  String get tavlaCrawfordTitle;

  /// No description provided for @tavlaCrawfordNote.
  ///
  /// In en, this message translates to:
  /// **'Crawford game: the doubling cube cannot be used.'**
  String get tavlaCrawfordNote;

  /// No description provided for @pistiCardsTaken.
  ///
  /// In en, this message translates to:
  /// **'Cards Taken'**
  String get pistiCardsTaken;

  /// No description provided for @pistiMostCardsResult.
  ///
  /// In en, this message translates to:
  /// **'Most cards: {arg1}'**
  String pistiMostCardsResult(String arg1);

  /// No description provided for @pistiYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get pistiYes;

  /// No description provided for @pistiNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get pistiNo;

  /// No description provided for @pistiWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Validation'**
  String get pistiWarningTitle;

  /// No description provided for @pistiWarnCards.
  ///
  /// In en, this message translates to:
  /// **'Card total is {arg1} (should be 52); enter both sides’ card counts.'**
  String pistiWarnCards(int arg1);

  /// No description provided for @pistiWarnAceJack.
  ///
  /// In en, this message translates to:
  /// **'Ace total exceeds 4, or jack total exceeds 4.'**
  String get pistiWarnAceJack;

  /// No description provided for @pistiWarnDuplicate.
  ///
  /// In en, this message translates to:
  /// **'The 2 of clubs and 10 of diamonds must each belong to exactly one side; most cards cannot be marked for both.'**
  String get pistiWarnDuplicate;

  /// No description provided for @pistiWarnTotal.
  ///
  /// In en, this message translates to:
  /// **'Points excluding pisti bonuses should total {arg1} (computed: {arg2}).'**
  String pistiWarnTotal(int arg1, int arg2);

  /// No description provided for @pistiWarnValeJacks.
  ///
  /// In en, this message translates to:
  /// **'A side with a jack pişti must have collected 2 jacks per jack pişti.'**
  String get pistiWarnValeJacks;

  /// No description provided for @pistiWarnCountRange.
  ///
  /// In en, this message translates to:
  /// **'Counts are outside physical limits (at most 26 piştis and 2 jack piştis in total; cards taken cannot be fewer than the marked cards).'**
  String get pistiWarnCountRange;

  /// No description provided for @kutIslerPenaltyTitle.
  ///
  /// In en, this message translates to:
  /// **'Tile Discard Penalty'**
  String get kutIslerPenaltyTitle;

  /// No description provided for @kutCustomPoints.
  ///
  /// In en, this message translates to:
  /// **'Custom points'**
  String get kutCustomPoints;

  /// No description provided for @kutSpeakerBonusTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaker Bonus'**
  String get kutSpeakerBonusTitle;

  /// No description provided for @kutSpeakerBonusSub.
  ///
  /// In en, this message translates to:
  /// **'Off by default. When on, the speaker scores minus the bonus for going out and plus the bonus for never opening; opening without going out means no bonus.'**
  String get kutSpeakerBonusSub;

  /// No description provided for @kutSpeakerBonusEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaker bonus — {arg1} (bonus {arg2})'**
  String kutSpeakerBonusEntryTitle(String arg1, int arg2);

  /// No description provided for @kutSpeakerOutcomeFinished.
  ///
  /// In en, this message translates to:
  /// **'Went out (−{arg1})'**
  String kutSpeakerOutcomeFinished(int arg1);

  /// No description provided for @kutSpeakerOutcomeOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened, didn\'t go out'**
  String get kutSpeakerOutcomeOpened;

  /// No description provided for @kutSpeakerOutcomeNotOpened.
  ///
  /// In en, this message translates to:
  /// **'Never opened (+{arg1})'**
  String kutSpeakerOutcomeNotOpened(int arg1);

  /// No description provided for @kutPlayerCountWarning.
  ///
  /// In en, this message translates to:
  /// **'Küt is usually played by 3-5 players; you can still continue with {arg1}.'**
  String kutPlayerCountWarning(int arg1);

  /// No description provided for @kutTaskOneFiveRunOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'1 Five Run + 1 Triple Set'**
  String get kutTaskOneFiveRunOneTripleSet;

  /// No description provided for @kutTaskOneSixRunOneTripleSet.
  ///
  /// In en, this message translates to:
  /// **'1 Six Run + 1 Triple Set'**
  String get kutTaskOneSixRunOneTripleSet;

  /// No description provided for @toolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsTitle;

  /// No description provided for @toolsDiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Dice'**
  String get toolsDiceTitle;

  /// No description provided for @toolsDiceValueFormat.
  ///
  /// In en, this message translates to:
  /// **'Dice: {arg1}'**
  String toolsDiceValueFormat(int arg1);

  /// No description provided for @toolsCoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Coin Flip'**
  String get toolsCoinTitle;

  /// No description provided for @toolsCoinFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get toolsCoinFlip;

  /// No description provided for @toolsCoinHeads.
  ///
  /// In en, this message translates to:
  /// **'Heads'**
  String get toolsCoinHeads;

  /// No description provided for @toolsCoinTails.
  ///
  /// In en, this message translates to:
  /// **'Tails'**
  String get toolsCoinTails;

  /// No description provided for @toolsTimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get toolsTimerTitle;

  /// No description provided for @toolsTimerMinutesFormat.
  ///
  /// In en, this message translates to:
  /// **'{arg1} min'**
  String toolsTimerMinutesFormat(int arg1);

  /// No description provided for @toolsTimerStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get toolsTimerStart;

  /// No description provided for @toolsTimerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get toolsTimerPause;

  /// No description provided for @toolsTimerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get toolsTimerReset;

  /// No description provided for @toolsNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name Picker'**
  String get toolsNameTitle;

  /// No description provided for @toolsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Names (one per line)'**
  String get toolsNameHint;

  /// No description provided for @toolsNamePick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get toolsNamePick;

  /// No description provided for @toolsNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one name first.'**
  String get toolsNameEmpty;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupSub.
  ///
  /// In en, this message translates to:
  /// **'Save all your data as a JSON file or restore it'**
  String get backupSub;

  /// No description provided for @backupExportDone.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupExportDone;

  /// No description provided for @backupImportDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupImportDone;

  /// No description provided for @backupImportSummary.
  ///
  /// In en, this message translates to:
  /// **'Backup contains {arg1} players, {arg2} games ({arg3} in progress), and {arg4} round records.'**
  String backupImportSummary(int arg1, int arg2, int arg3, int arg4);

  /// No description provided for @backupError.
  ///
  /// In en, this message translates to:
  /// **'The operation failed.'**
  String get backupError;

  /// No description provided for @historyEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Hand'**
  String get historyEditTitle;

  /// No description provided for @historyAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Change History'**
  String get historyAuditTitle;

  /// No description provided for @historyAuditFormat.
  ///
  /// In en, this message translates to:
  /// **'{arg1} · Hand {arg2} · {arg3}: {arg4} → {arg5}'**
  String historyAuditFormat(
      String arg1, int arg2, String arg3, int arg4, int arg5);

  /// No description provided for @playerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Player Profile'**
  String get playerProfileTitle;

  /// No description provided for @profileGamesFormat.
  ///
  /// In en, this message translates to:
  /// **'Games: {arg1}'**
  String profileGamesFormat(int arg1);

  /// No description provided for @profileWinsFormat.
  ///
  /// In en, this message translates to:
  /// **'Wins: {arg1}'**
  String profileWinsFormat(int arg1);

  /// No description provided for @profileNoGames.
  ///
  /// In en, this message translates to:
  /// **'This player has no finished games.'**
  String get profileNoGames;

  /// No description provided for @profileHeadToHead.
  ///
  /// In en, this message translates to:
  /// **'Head to Head'**
  String get profileHeadToHead;

  /// No description provided for @profileH2hFormat.
  ///
  /// In en, this message translates to:
  /// **'{arg1}: {arg2} — {arg3}: {arg4}'**
  String profileH2hFormat(String arg1, int arg2, String arg3, int arg4);

  /// No description provided for @guideKutBody.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nKüt, also known as Amerikano, is a rummy-style game in which every hand has a different opening contract. The aim is to complete that hand\'s contract, empty your hand before anyone else, and finish with the lowest total score after all hands. Every card left in your hand is a penalty point, so opening early and shedding expensive cards matters almost as much as going out.\nSetup and Deal:\nThe game is usually played by 3-5 players with two decks of cards plus jokers; tables use either 2 or 4 jokers. Each player is dealt 13 cards, one card is turned face up to start the discard pile, and the rest form the draw pile. The list of contracts is fixed in advance: for example one set of three, two runs of three, a set of four plus a run of four, or five to seven pairs, growing harder as the game goes on. In each hand the player whose turn it is to speak chooses one of the remaining contracts, and the speaking turn passes to the next player every hand. Some tables play with a bonus for the speaker: minus the bonus if they go out, plus the bonus if they never open. Whether a bonus applies, and how much it is, should be agreed before starting; in the app the speaker bonus is off by default and can be enabled in setup.\nGameplay:\nA küt is at least three cards of the same rank in different suits, such as three 7s. A seri is a run of at least three consecutive cards in the same suit, such as the 4-5-6 of hearts; an ace works in A-2-3 and Q-K-A but not in K-A-2. A çift is two identical cards from the two decks and only counts in pair contracts. A joker stands for any missing card. On your turn you draw one card from the deck or take the top card of the discard pile, play if you can, and end your turn by discarding one card. Nobody may open in the first round after the deal. Opening means laying down the contract\'s groups at exactly the required size, all at once; jokers may not be used in the opening groups, and no further cards may be added on the turn you open. From the next turn on, you may add cards to any group on the table, lay down new sets or runs, and take a joker from the table by replacing it with the real card it stands for. A player who has not opened may not add cards to the table. A player whose turn it is not may take a discarded card by also drawing a penalty card from the deck; this is usually allowed at most four times per hand. Discarding a card that could be added to a group on the table is a playable discard and costs 25 penalty points. A joker may not be discarded unless it is your last card.\nScoring:\nWhen a player discards their last card and goes out, the hand ends and that player scores 0. Everyone else scores the cards left in their hand: cards from 2 to 9 at face value, 10, Jack, Queen and King 10 each, Ace 11, and Joker 25. A player who never opened scores their whole hand. If the player who goes out discards a joker as their last card, everyone else\'s card points are doubled. Playable-discard penalties and any speaker bonus are added on top.\nEnd of the Game:\nEvery contract on the list is played once. The last hand is always Elden Bitiş, going out from the hand: without having opened before, a player discards one card and lays down all the rest at once as valid sets and runs. After the last hand the scores are totalled and the player with the lowest total wins. In case of a tie, first place is shared or the table plays one more hand.'**
  String get guideKutBody;

  /// No description provided for @guideKingBody.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nKing is a card game for four players, each playing for themselves, over 20 deals. In some deals the aim is to avoid taking unwanted cards or tricks (the penalty games); in others it is to take as many tricks as possible (the trump games). The player with the highest total after twenty deals wins.\nSetup and Deal:\nA single 52-card deck is used, with no jokers. Cards rank Ace, King, Queen, Jack, 10, 9, …, 2. Each player is dealt 13 cards; dealing, choosing and play all move counter-clockwise. The most common form is dejenere: in each deal the player whose turn it is looks at their hand, chooses what will be played, and leads the first card. Over the game each player chooses 3 penalty games and 2 trump games, making 12 penalty and 8 trump deals, 20 in total. Each of the six penalty games may be played at most twice in the whole game. At many tables only penalty games may be chosen in the first four deals; this rule can be turned off in setup. The player holding the 2 of diamonds chooses the first deal.\nGameplay:\nA trick is one round of four cards, one from each player; a deal consists of 13 tricks. You must follow suit if you can. The highest card of the suit led wins the trick; in a trump game the highest trump wins it. The winner of a trick leads the next one. In a trump game the chooser names the trump suit; a player who cannot follow suit must play a trump if they hold one. Penalty games have no trump; a player who cannot follow suit must discard a penalty card if they hold one. In Kupa almaz (no hearts) and Rıfkı (no king of hearts), hearts may not be led until a heart has been played, unless a player holds only hearts. Once every penalty card has appeared, the deal ends early and the remaining cards are not played. If a player takes 10 or more tricks in a trump game, they have made King and the match ends at once; that deal\'s points do not count, the previous totals stand, and the King maker alone is counted as out.\nScoring:\nPenalty games score negative points and trump games positive points. In El almaz (no tricks) each trick taken is −50; in Kupa almaz each heart taken is −30; in Erkek almaz each King and Jack taken is −60; in Kız almaz each Queen taken is −100; in Rıfkı taking the King of hearts is −320; in Son iki each of the last two tricks is −180. In a trump game every trick taken is +50. With these values the six penalties played twice total −5200 and the eight trump deals total +5200, so the four players\' scores always add up to zero. Point values can be changed in the setup Points settings; the balance check follows the configured values.\nEnd of the Match:\nAfter twenty deals the match ends and the totals are compared. The player with the highest total wins; a tie shares first place. Players finishing on 0 or more are counted as out, and those on −10 or below as down; in between is neither (the threshold can also be set to below 0 in setup). Making King in a trump deal can end the match before the twenty deals are complete.'**
  String get guideKingBody;

  /// No description provided for @guideOkey101Body.
  ///
  /// In en, this message translates to:
  /// **'Objective:\n101 Okey is played by four players, either individually or in partnerships with players sitting opposite each other. Scores are penalty points: everyone scores at the end of each hand, and the player or team with the lowest total at the end of the match wins. The aim is to open your tiles onto the table and be the first to finish your hand.\nSetup and Deal:\nThe game uses 106 tiles: two each of the numbers 1 to 13 in red, yellow, blue and black, plus two false jokers. The starting player receives 22 tiles and the others 21 each. One tile is turned face up in the middle; this is the indicator. The tile one number higher than the indicator in the same colour is the okey (if the indicator is a 13, the okey is the 1 of that colour), and it can stand for any tile. The false jokers are not wild; each counts as the okey tile itself. The remaining tiles form the face-down stock in the middle.\nGameplay:\nOn your turn you draw a tile from the stock or take the tile discarded by the player on your left, then discard one tile. A player who has not opened yet may take the discard only if they open their hand in that same turn. To open, you lay down in a single turn either runs and sets totalling at least 101 points (at least three consecutive tiles of one colour, or at least three tiles of the same number in different colours) or at least 5 pairs; the two cannot be mixed. After opening, you may add tiles to the melds on the table. A player who opened with pairs cannot open runs, and may add only a limited number of tiles to pairs and melds. An okey lying in a meld can be taken by replacing it with the tile it stands for. A player who has opened and laid off all their tiles finishes the hand by discarding their last tile. Opening and finishing in a single turn before anyone else has opened is called finishing straight out (elden).\nScoring:\nFor a normal finish, the finisher scores −101. Finishing by discarding the okey, finishing as a pairs opener, or finishing straight out doubles the score: the finisher scores −202. Finishing with pairs and the okey, or straight out with the okey, scores −404. An opened player writes the sum of the numbers left in hand, a pairs opener writes twice that sum, and these amounts are multiplied by the finish multiplier (×2 or ×4). A player who never opened writes 202 for a normal finish, and 404 or 808 for multiplied finishes. A player who went for pairs but never opened writes a flat 202 (some tables apply 404 times the multiplier). In a straight-out finish everyone except the finisher writes 404, or 808 if the okey was discarded. Each okey left in an opened player\'s hand is an extra +101 penalty. At a penalty table, discarding a playable tile, discarding the okey, taking back your melds, and having an okey you laid off taken by another player each cost +101. In partnership play the finisher\'s partner scores 0; whether the partner also pays in a straight-out finish depends on the table.\nEnd of Hand and Match:\nA hand ends when a player finishes or the stock runs out. If the stock runs out there is no finisher; opened players write their remaining tiles and players who never opened write 202. The match ends after the agreed number of hands (usually 5, 7 or 11); the player or team with the lowest total wins.'**
  String get guideOkey101Body;

  /// No description provided for @guideOkeyClassicBody.
  ///
  /// In en, this message translates to:
  /// **'Objective:\nClassic Okey (plain Okey) is played by four players, either individually or in partnerships. The aim is to arrange all the tiles in your hand into runs and sets, or into seven pairs, and to finish the hand first. Tiles are not opened onto the table and nothing is laid off; everyone arranges their tiles on their own rack.\nSetup and Deal:\nThe game uses 106 tiles: two each of the numbers 1 to 13 in red, yellow, blue and black, plus two false jokers. The starting player receives 15 tiles and the others 14 each, and the starting player opens the game by discarding one tile without drawing. One tile is turned face up in the middle; this is the indicator. The tile one number higher than the indicator in the same colour is the okey (if the indicator is a 13, the okey is the 1 of that colour), and it can stand for any tile. The false jokers are not wild; each counts as the okey tile itself. The remaining tiles form the face-down stock in the middle.\nGameplay:\nOn your turn you draw a tile from the stock or take the tile discarded by the player on your left, then discard one tile. The valid arrangements are: at least three consecutive tiles of the same colour (a run; 12-13-1 is valid, 13-1-2 is not) and three or four tiles of the same number in different colours (a set). If all 14 tiles in your hand fit into these arrangements, you finish the hand by discarding your 15th tile. The 14 tiles may also be arranged as seven pairs (two tiles of the same colour and number); pairs and melds cannot be mixed. A player holding the twin of the indicator may show it on their first turn.\nScoring:\nEveryone usually starts with 20 points and scores only go down; the player who finishes the hand loses nothing. In a normal finish the other players lose 2 points. Finishing by discarding the okey, or finishing with seven pairs, makes them lose 4 points, and doing both makes them lose 8. A player who shows the indicator loses nothing, while everyone else loses 1 point. In partnership play, the partner of the finisher or of the player who showed the indicator loses nothing; the loss is charged once to the opposing team (the indicator penalty is likewise 1 point per team). At a coloured-Okey table, if the indicator is red or black, all losses in that hand are doubled.\nEnd of Hand and Match:\nIf the stock runs out and nobody finishes the hand, the hand is drawn; no finishing points are scored, but the indicator point still counts. The match ends when a player\'s score falls to zero or below, and the player or team with the highest score wins. If a fixed number of hands is played, the match ends after that many hands and the highest score again wins.'**
  String get guideOkeyClassicBody;

  /// No description provided for @guideBatakBody.
  ///
  /// In en, this message translates to:
  /// **'Objective:\nBatak is a trick-taking game about keeping your contract, played with a 52-card deck. Cards rank from high to low: ace, king, queen, jack, 10, 9, 8, 7, 6, 5, 4, 3, 2. Auction, Teams and Trump Spades are played by four players, Gömmeli by three. The aim is to take at least as many tricks as you bid and to finish the match with the highest total.\nSetup and Deal:\nIn the four-player game everyone is dealt 13 cards. In Auction and Teams Batak, players in turn bid a number higher than the previous bid or pass; a player who passes cannot bid again in that deal. A single bid is at least 5, a Teams bid at least 8 on behalf of the team, and at most 13; if everyone passes, the first speaker must take 4 tricks in the single game, or 7 on behalf of the team in Teams. The winning bidder chooses the trump suit and leads the first trick. In Teams Batak, players sitting opposite each other are partners and the partners\' tricks are added together. In Trump Spades there is no auction, trump is always spades, and everyone states how many tricks, between 1 and 13, they will take. In Gömmeli everyone is dealt 16 cards and 4 cards stay face down in the middle as the buried pile; bids run from 5 to 16, the winning bidder takes the buried cards into their hand, buries 4 cards, and then chooses trump.\nGameplay:\nIf you hold a card of the suit led, you must play that suit; if you can beat the highest card on the table, you must play a higher card. If you have none of the suit led, you must play a trump; if a trump is already on the table and you hold a higher trump, you must overtrump. If you have neither the suit led nor a trump, you may play any card. Trump may not be led until it is broken, that is, until the first trump has been played to a trick; if you hold only trumps, you may lead trump. The trick is won by the highest trump played, or if there is none, by the highest card of the suit led, and the winner leads the next trick. A deal lasts 13 tricks, or 16 in Gömmeli.\nScoring:\nThe scoring profile is chosen before the game starts. In the tricks-as-is profile, a bidder who makes the contract scores the tricks taken, a bidder who fails scores minus the bid, and the others score the tricks they took. In the ten-times profile, a bidder who makes the contract scores 10 × bid plus 1 for each overtrick, a bidder who fails scores −10 × bid, and the others score 1 or 10 points per trick taken, depending on the table. Many tables also play the side bust: a non-bidder who takes no tricks, a player who takes fewer than 2 tricks in Gömmeli, or a team that takes no tricks in total in Teams, goes bust by the bid. In Teams, the team\'s score is written for both partners. In Trump Spades, a player who makes their contract scores 10 × contract plus 1 per overtrick, and a player who takes fewer scores −10 × contract; at many tables, taking 3 or more tricks over the contract also busts.\nEnd of Game and Match:\nA match usually lasts 11 deals; a short match is 7 deals, or a target score is agreed in advance. At the end, the player with the highest total wins, or in Teams the team with the highest score. If first place is tied, one more deal is played.'**
  String get guideBatakBody;

  /// No description provided for @guidePistiBody.
  ///
  /// In en, this message translates to:
  /// **'Objective:\nPişti is a card-collecting game played with a 52-card deck by two players, or by four players in partnerships sitting opposite each other. The aim is to collect the pile on the table to win the valuable cards and piştis, and to finish the match with the highest total. Only the rank of a card matters, not its suit.\nSetup and Deal:\nThe dealer places four cards in the middle, three face down and the top one face up. If the face-up card is a jack, it is put back into the deck and a new card is turned up instead. Then four cards are dealt to each player. When everyone\'s hand is empty, four more cards are dealt from the deck; no new card is placed on the table. A hand is completed in six deals in the single game and three deals in the partnership game. The dealer changes every hand.\nGameplay:\nThe player whose turn it is plays one card from their hand onto the pile. If the card played is the same rank as the top card of the pile, that player takes the whole pile. A jack takes the pile whatever the top card is; a jack played onto an empty table takes nothing and starts a new pile. A card that does not take the pile stays on top and the turn passes to the next player. The three face-down cards in the middle go to the side that first takes the pile. At the end of the hand, the cards left on the table go to the side that last took the pile. In the partnership game, the cards and piştis collected by the partners are counted together.\nScoring:\nTaking a single card on the table with a card of the same rank is a pişti and is worth 10 points. If the single card is a jack and it is taken with a jack, that is a jack pişti and gives 20 points. Taking a single card with a jack does not count as a pişti; only the cards are collected. At the end of the hand, each ace is worth 1, each jack 1, the two of clubs 2, and the ten of diamonds 3 points. The side that collected the most cards scores 3 points; if the cards are equal, 26-26 in the single game, nobody scores these points. So, apart from piştis, a total of 16 points is shared in every hand; piştis are added on top of this total.\nEnd of Game and Match:\nA match is usually played to 101 points; 51 or 151 points can also be chosen. At the end of a hand, the side that has reached the target and has the highest total wins the match. If both sides pass the target in the same hand, the higher total wins; if the totals are equal, one more hand is played.'**
  String get guidePistiBody;

  /// No description provided for @guideTavlaBody.
  ///
  /// In en, this message translates to:
  /// **'Objective:\nBackgammon is played by two players. Each player moves their 15 checkers around the board toward their home board, then bears them off the board. The first player to bear off all their checkers wins the game; in a match, the first player to reach the agreed point target wins the match.\nSetup:\nThe board has 24 points in four quarters of six; the raised strip in the middle is the bar. Each player numbers the points from their own side: points 1-6 form their home board. Place 2 checkers on your 24-point, 5 on your 13-point, 3 on your 8-point and 5 on your 6-point; your opponent sets up the mirror image, moving in the opposite direction. In international play each player rolls one die and the higher roller plays both numbers as the opening move; ties are re-rolled. In traditional Turkish tavla, the higher roller rolls both dice again for the first move.\nGameplay:\nOn your turn, roll two dice. Each die is a separate move; the numbers may be played with the same checker or two different checkers, but with one checker the intermediate point must also be open. A checker may land on an empty point, on your own checkers, or on a single opposing checker. A point with two or more opposing checkers is blocked. Doubles are played four times. Dice must be used if legally possible: play both if you can; if only one can be played, play it; if either can be played but not both, play the higher number. If neither can be played, your turn ends. Landing on a single opposing checker hits it and sends it to the bar. A player with a checker on the bar must re-enter it into the opponent\'s home board, on the point matching a die, before moving any other checker. Bearing off begins once all 15 checkers are in your home board. A die bears off a checker from the matching point; if that point is empty, make a legal move inside the home board, and if no checker sits on a higher point, bear off from your highest occupied point. If a checker is hit while bearing off, it must return home before you can bear off again.\nScoring:\nIf the loser has borne off at least one checker, a normal win scores 1 point. If the loser has borne off none, it is a gammon worth 2 points. If the loser has borne off none and still has a checker on the bar or in the winner\'s home board, it is a backgammon (katmerli mars) worth 3 points. The doubling cube shows the value of the game and starts at 1. Before rolling, the player to move may offer to double. If the opponent passes, they lose the game at the value before the double; if they take, play continues for twice the value and the cube passes to them. Only the cube owner may offer the next double; the cube can reach 2, 4, 8, 16, 32 and 64. Points scored equal the win type multiplied by the cube value. Traditional Turkish tavla has no cube, no backgammon and no Crawford rule; a game is worth at most 2 points. In the app, new games default to traditional; the modern format with the cube can be selected in setup.\nEnd of Game and Match:\nThe game ends when a player bears off their fifteenth checker or the opponent passes a double, and the winner scores the points. A match is usually played to an odd target such as 3, 5, 7 or 11 points; reaching or passing the target wins the match, and excess points do not carry over. Under the Crawford rule, when a player first reaches one point short of the target, the next single game is played without the cube; the cube then returns. If both players are one point short, the cube is dead, because the winner of the game also wins the match.'**
  String get guideTavlaBody;

  /// No description provided for @widgetDescription.
  ///
  /// In en, this message translates to:
  /// **'Latest finished game summary'**
  String get widgetDescription;

  /// No description provided for @widgetNoGame.
  ///
  /// In en, this message translates to:
  /// **'No finished games yet'**
  String get widgetNoGame;

  /// No description provided for @widgetWinnerFormat.
  ///
  /// In en, this message translates to:
  /// **'Winner: {arg1}'**
  String widgetWinnerFormat(String arg1);

  /// No description provided for @widgetPreviewWinner.
  ///
  /// In en, this message translates to:
  /// **'Winner: Ayşe'**
  String get widgetPreviewWinner;

  /// No description provided for @widgetPreviewTotals.
  ///
  /// In en, this message translates to:
  /// **'Ayşe: 120\nMehmet: 85\nFatma: 60\nAli: 40'**
  String get widgetPreviewTotals;

  /// No description provided for @kingRightsChoiceFormat.
  ///
  /// In en, this message translates to:
  /// **'{arg1} — Penalty games left: {arg2}, Trump games left: {arg3}'**
  String kingRightsChoiceFormat(String arg1, int arg2, int arg3);

  /// No description provided for @genericScoreChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Score Chart'**
  String get genericScoreChartTitle;

  /// No description provided for @batakTeamsPartnerHint.
  ///
  /// In en, this message translates to:
  /// **'Partner: {arg1} (trick totals are combined per team)'**
  String batakTeamsPartnerHint(String arg1);

  /// No description provided for @batakKozSozNote.
  ///
  /// In en, this message translates to:
  /// **'Each player sets their own contract; making it scores 10×contract + overtricks, failing scores −10×contract.'**
  String get batakKozSozNote;

  /// No description provided for @penaltyDeleteConfirmFormat.
  ///
  /// In en, this message translates to:
  /// **'The {arg1} penalty ({arg2} points) will be deleted.'**
  String penaltyDeleteConfirmFormat(String arg1, int arg2);

  /// No description provided for @stepperIncreaseFormat.
  ///
  /// In en, this message translates to:
  /// **'Increase {arg1}'**
  String stepperIncreaseFormat(String arg1);

  /// No description provided for @stepperDecreaseFormat.
  ///
  /// In en, this message translates to:
  /// **'Decrease {arg1}'**
  String stepperDecreaseFormat(String arg1);

  /// No description provided for @stepperValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get stepperValueLabel;

  /// No description provided for @kingEarlyFinishNote.
  ///
  /// In en, this message translates to:
  /// **'The game ended early with a King made; totals are running totals and are not expected to balance.'**
  String get kingEarlyFinishNote;

  /// No description provided for @genericFinishConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The game will finish now. Only saved scores will be included; unsaved entries will be discarded.'**
  String get genericFinishConfirmMessage;

  /// No description provided for @genericResultStartOffsetNote.
  ///
  /// In en, this message translates to:
  /// **'Totals include the starting points.'**
  String get genericResultStartOffsetNote;

  /// No description provided for @batakZeroBidFormat.
  ///
  /// In en, this message translates to:
  /// **'Bid Amount (e.g. −{arg1})'**
  String batakZeroBidFormat(int arg1);

  /// No description provided for @statsByGameFormat.
  ///
  /// In en, this message translates to:
  /// **'{arg1}: avg {arg2} · best {arg3} · worst {arg4} ({arg5} games)'**
  String statsByGameFormat(
      String arg1, String arg2, int arg3, int arg4, int arg5);

  /// No description provided for @playersCount.
  ///
  /// In en, this message translates to:
  /// **'{arg1, plural, one{{arg1} Player} other{{arg1} Players}}'**
  String playersCount(int arg1);

  /// No description provided for @kutGamesCount.
  ///
  /// In en, this message translates to:
  /// **'{arg1, plural, one{{arg1} game} other{{arg1} games}}'**
  String kutGamesCount(int arg1);

  /// No description provided for @panelRemainingTiles.
  ///
  /// In en, this message translates to:
  /// **'Remaining tiles'**
  String get panelRemainingTiles;

  /// No description provided for @panelJokersLeft.
  ///
  /// In en, this message translates to:
  /// **'Jokers left'**
  String get panelJokersLeft;

  /// No description provided for @panelNoIndicator.
  ///
  /// In en, this message translates to:
  /// **'No indicator'**
  String get panelNoIndicator;

  /// No description provided for @panelDeadCube.
  ///
  /// In en, this message translates to:
  /// **'Dead cube'**
  String get panelDeadCube;

  /// No description provided for @panelCrawfordGame.
  ///
  /// In en, this message translates to:
  /// **'Crawford game'**
  String get panelCrawfordGame;

  /// No description provided for @kutTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks'**
  String kutTaskCount(int count);

  /// No description provided for @pistiErrorCountOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Counts out of range.'**
  String get pistiErrorCountOutOfRange;

  /// No description provided for @pistiErrorCardsTotal.
  ///
  /// In en, this message translates to:
  /// **'Cards taken must total 52.'**
  String get pistiErrorCardsTotal;

  /// No description provided for @pistiErrorAceJackTotal.
  ///
  /// In en, this message translates to:
  /// **'Aces and jacks exceed 4 in total.'**
  String get pistiErrorAceJackTotal;

  /// No description provided for @pistiErrorSpecialCard.
  ///
  /// In en, this message translates to:
  /// **'2 of clubs and 10 of diamonds must appear once each.'**
  String get pistiErrorSpecialCard;

  /// No description provided for @pistiErrorMostCardsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Most cards cannot be awarded to both sides.'**
  String get pistiErrorMostCardsDuplicate;

  /// No description provided for @pistiErrorValePistiJacks.
  ///
  /// In en, this message translates to:
  /// **'Vale pişti requires at least twice as many jacks.'**
  String get pistiErrorValePistiJacks;

  /// No description provided for @pistiErrorCardsTooFew.
  ///
  /// In en, this message translates to:
  /// **'Cards taken too few for the claimed points.'**
  String get pistiErrorCardsTooFew;

  /// No description provided for @pistiErrorPointsTotal.
  ///
  /// In en, this message translates to:
  /// **'Card points do not match the declared combination.'**
  String get pistiErrorPointsTotal;

  /// No description provided for @kutSpeakerStar.
  ///
  /// In en, this message translates to:
  /// **'★'**
  String get kutSpeakerStar;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'You are using Çetele without an account'**
  String get accountGuestTitle;

  /// No description provided for @accountGuestBody.
  ///
  /// In en, this message translates to:
  /// **'Çetele works fully offline without an account. Sign in with Google and your records will also be kept in the cloud, so you can restore them after reinstalling.'**
  String get accountGuestBody;

  /// No description provided for @accountSignInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get accountSignInGoogle;

  /// No description provided for @accountContinueGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue without an account'**
  String get accountContinueGuest;

  /// No description provided for @accountSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get accountSignedInAs;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get accountSignOutTitle;

  /// No description provided for @accountSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'Game records on this device are not deleted; you can keep using Çetele without an account.'**
  String get accountSignOutBody;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'You will first re-verify with Google. Your cloud data and account are permanently deleted; local records on this device are not deleted.'**
  String get accountDeleteBody;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete account'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get accountDeleted;

  /// No description provided for @accountSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out.'**
  String get accountSignedOut;

  /// No description provided for @accountWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String accountWelcome(String name);

  /// No description provided for @accountErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline; sign-in needs internet.'**
  String get accountErrorOffline;

  /// No description provided for @accountErrorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get accountErrorCancelled;

  /// No description provided for @accountErrorPopup.
  ///
  /// In en, this message translates to:
  /// **'The sign-in window could not open; allow popups and try again.'**
  String get accountErrorPopup;

  /// No description provided for @accountErrorNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not configured in this build yet.'**
  String get accountErrorNotConfigured;

  /// No description provided for @accountErrorRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For security, please sign in again.'**
  String get accountErrorRecentLogin;

  /// No description provided for @accountErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong; please try again.'**
  String get accountErrorUnknown;

  /// No description provided for @accountInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Install on home screen / desktop'**
  String get accountInstallTitle;

  /// No description provided for @accountInstallBody.
  ///
  /// In en, this message translates to:
  /// **'Install Çetele to open it like an app; no account needed.'**
  String get accountInstallBody;

  /// No description provided for @accountInstallButton.
  ///
  /// In en, this message translates to:
  /// **'Install now'**
  String get accountInstallButton;

  /// No description provided for @accountInstallIosSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Tap the Share button in Safari.\n2. Scroll down and tap \"Add to Home Screen\".\n3. Tap \"Add\"; Çetele opens like an app.'**
  String get accountInstallIosSteps;

  /// No description provided for @accountInstallManualSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Tap the install icon in Chrome\'s address bar or the ⋮ menu.\n2. Choose \"Install Çetele\" / \"Install app\".\n3. Çetele opens in its own window with its own icon.'**
  String get accountInstallManualSteps;

  /// No description provided for @accountHomeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your records in the cloud too?'**
  String get accountHomeCardTitle;

  /// No description provided for @accountHomeCardBody.
  ///
  /// In en, this message translates to:
  /// **'Optional Google sign-in; account-free use stays as it is.'**
  String get accountHomeCardBody;

  /// No description provided for @accountHomeCardAction.
  ///
  /// In en, this message translates to:
  /// **'Open account'**
  String get accountHomeCardAction;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsAccountGuest.
  ///
  /// In en, this message translates to:
  /// **'No account (offline)'**
  String get settingsAccountGuest;

  /// No description provided for @genericSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The hand could not be saved. Try again.'**
  String get genericSaveFailed;

  /// No description provided for @kingComplete20.
  ///
  /// In en, this message translates to:
  /// **'All 20 hands are complete.'**
  String get kingComplete20;

  /// No description provided for @accountErrorCode.
  ///
  /// In en, this message translates to:
  /// **'Error code: {arg1}'**
  String accountErrorCode(Object arg1);

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStatusSynced;

  /// No description provided for @syncStatusSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncStatusSyncing;

  /// No description provided for @syncStatusIdle.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncStatusIdle;

  /// No description provided for @syncStatusError.
  ///
  /// In en, this message translates to:
  /// **'Sync error'**
  String get syncStatusError;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'{count} pending changes'**
  String syncPending(String count);

  /// No description provided for @syncLastAt.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {time}'**
  String syncLastAt(String time);

  /// No description provided for @syncNowButton.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNowButton;

  /// No description provided for @syncChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'How should your records combine?'**
  String get syncChoiceTitle;

  /// No description provided for @syncChoiceBody.
  ///
  /// In en, this message translates to:
  /// **'This device has {localPlayers} players and {localSessions} games; your account has {cloudPlayers} players and {cloudSessions} games. No choice silently loses data.'**
  String syncChoiceBody(String localPlayers, String localSessions,
      String cloudPlayers, String cloudSessions);

  /// No description provided for @syncChoiceMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge (recommended)'**
  String get syncChoiceMerge;

  /// No description provided for @syncChoiceMergeBody.
  ///
  /// In en, this message translates to:
  /// **'Records from both sides combine; on conflict the latest wins.'**
  String get syncChoiceMergeBody;

  /// No description provided for @syncChoiceDownload.
  ///
  /// In en, this message translates to:
  /// **'Download from cloud'**
  String get syncChoiceDownload;

  /// No description provided for @syncChoiceDownloadBody.
  ///
  /// In en, this message translates to:
  /// **'Device records are backed up automatically first, then replaced with your account records.'**
  String get syncChoiceDownloadBody;

  /// No description provided for @syncChoiceUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload this device'**
  String get syncChoiceUpload;

  /// No description provided for @syncChoiceUploadBody.
  ///
  /// In en, this message translates to:
  /// **'Account records are replaced with this device\'s. Asks for confirmation.'**
  String get syncChoiceUploadBody;

  /// No description provided for @syncUploadConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace cloud records?'**
  String get syncUploadConfirmTitle;

  /// No description provided for @syncUploadConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your account records will be replaced with this device\'s. This cannot be undone.'**
  String get syncUploadConfirmBody;

  /// No description provided for @syncWelcomeDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Your account records were downloaded to this device.'**
  String get syncWelcomeDownloaded;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileTitle;

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your username'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Friends find you by this name when adding players. Your code stays as a backup to tell apart people with the same name.'**
  String get profileSetupBody;

  /// No description provided for @profileUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get profileUsernameLabel;

  /// No description provided for @profileUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ercanilman'**
  String get profileUsernameHint;

  /// No description provided for @profileUsernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'3–20 characters; use lowercase letters, digits and underscores.'**
  String get profileUsernameInvalid;

  /// No description provided for @profileUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is taken.'**
  String get profileUsernameTaken;

  /// No description provided for @profileUsernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'This username is available.'**
  String get profileUsernameAvailable;

  /// No description provided for @profileChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get profileChecking;

  /// No description provided for @profileClaimButton.
  ///
  /// In en, this message translates to:
  /// **'Save username'**
  String get profileClaimButton;

  /// No description provided for @profileCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get profileCodeLabel;

  /// No description provided for @profileCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get profileCopyCode;

  /// No description provided for @profileCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get profileCodeCopied;

  /// No description provided for @profileSearchableTitle.
  ///
  /// In en, this message translates to:
  /// **'Appear in search'**
  String get profileSearchableTitle;

  /// No description provided for @profileSearchableBody.
  ///
  /// In en, this message translates to:
  /// **'If off, you won\'t appear in username search; you can still be added by code.'**
  String get profileSearchableBody;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Profile could not be loaded; try again.'**
  String get profileLoadError;

  /// No description provided for @playerSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search registered users'**
  String get playerSearchTitle;

  /// No description provided for @playerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type a username (at least 3 letters)'**
  String get playerSearchHint;

  /// No description provided for @playerSearchError.
  ///
  /// In en, this message translates to:
  /// **'Search is unavailable right now. Check your connection and try again.'**
  String get playerSearchError;

  /// No description provided for @playerSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No similar user found.'**
  String get playerSearchEmpty;

  /// No description provided for @playerSearchGuest.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to add registered users.'**
  String get playerSearchGuest;

  /// No description provided for @playerCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'or add by code'**
  String get playerCodeLabel;

  /// No description provided for @playerCodeHint.
  ///
  /// In en, this message translates to:
  /// **'CT-XXXXXX'**
  String get playerCodeHint;

  /// No description provided for @playerCodeAdd.
  ///
  /// In en, this message translates to:
  /// **'Find by code'**
  String get playerCodeAdd;

  /// No description provided for @playerCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Code not found.'**
  String get playerCodeNotFound;

  /// No description provided for @playerLinkConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Add this person as a player?'**
  String get playerLinkConfirmTitle;

  /// No description provided for @playerLinkedBadge.
  ///
  /// In en, this message translates to:
  /// **'Linked account'**
  String get playerLinkedBadge;

  /// No description provided for @playerUnlinkAction.
  ///
  /// In en, this message translates to:
  /// **'Remove account link'**
  String get playerUnlinkAction;

  /// No description provided for @playerAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This account is already in your player list.'**
  String get playerAlreadyLinked;

  /// No description provided for @sharingSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Share scores with linked players'**
  String get sharingSetupTitle;

  /// No description provided for @sharingSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Linked players get tagged; those who accept watch the scores live, read-only, on their own device. Only you enter scores.'**
  String get sharingSetupBody;

  /// No description provided for @sharingSetupGuest.
  ///
  /// In en, this message translates to:
  /// **'Sharing needs Google sign-in; in a guest game scores stay only on this device.'**
  String get sharingSetupGuest;

  /// No description provided for @sharingOn.
  ///
  /// In en, this message translates to:
  /// **'Sharing on'**
  String get sharingOn;

  /// No description provided for @sharingOff.
  ///
  /// In en, this message translates to:
  /// **'Sharing off'**
  String get sharingOff;

  /// No description provided for @sharingPausedGuest.
  ///
  /// In en, this message translates to:
  /// **'Sharing is paused: it resumes when you sign in. Scores stay only on this device for now.'**
  String get sharingPausedGuest;

  /// No description provided for @sharingOwnerNote.
  ///
  /// In en, this message translates to:
  /// **'Tagged players see scores live once they accept; only you enter scores.'**
  String get sharingOwnerNote;

  /// No description provided for @sharingWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Sharing withdrawn; viewers can no longer see the scores.'**
  String get sharingWithdrawn;

  /// No description provided for @tagStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Tag pending'**
  String get tagStatusPending;

  /// No description provided for @tagStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted · watching live'**
  String get tagStatusAccepted;

  /// No description provided for @tagStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined the tag'**
  String get tagStatusRejected;

  /// No description provided for @tagStatusRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed the tag'**
  String get tagStatusRemoved;

  /// No description provided for @tagStatusNone.
  ///
  /// In en, this message translates to:
  /// **'Tag could not be sent'**
  String get tagStatusNone;

  /// No description provided for @tagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsTitle;

  /// No description provided for @tagsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tags yet. When someone tags you in a game it shows up here.'**
  String get tagsEmpty;

  /// No description provided for @tagsPendingSection.
  ///
  /// In en, this message translates to:
  /// **'Pending tags'**
  String get tagsPendingSection;

  /// No description provided for @tagsAcceptedSection.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get tagsAcceptedSection;

  /// No description provided for @tagsFinishedSection.
  ///
  /// In en, this message translates to:
  /// **'Finished games'**
  String get tagsFinishedSection;

  /// No description provided for @tagsPastSection.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get tagsPastSection;

  /// No description provided for @tagInvitedYou.
  ///
  /// In en, this message translates to:
  /// **'{name} tagged you in a game'**
  String tagInvitedYou(String name);

  /// No description provided for @tagAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get tagAccept;

  /// No description provided for @tagReject.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get tagReject;

  /// No description provided for @tagRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove tag'**
  String get tagRemove;

  /// No description provided for @tagRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see this game, and you cannot be tagged in it again.'**
  String get tagRemoveConfirm;

  /// No description provided for @tagHiddenNote.
  ///
  /// In en, this message translates to:
  /// **'Scores and players stay hidden until you accept.'**
  String get tagHiddenNote;

  /// No description provided for @joinedGamesTitle.
  ///
  /// In en, this message translates to:
  /// **'Games I joined'**
  String get joinedGamesTitle;

  /// No description provided for @joinedGamesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tags you accept show up here with live scores.'**
  String get joinedGamesEmpty;

  /// No description provided for @sharedLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get sharedLive;

  /// No description provided for @sharedFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get sharedFinished;

  /// No description provided for @sharedEnded.
  ///
  /// In en, this message translates to:
  /// **'Sharing ended'**
  String get sharedEnded;

  /// No description provided for @sharedEndedBody.
  ///
  /// In en, this message translates to:
  /// **'The game owner withdrew sharing; scores are no longer visible.'**
  String get sharedEndedBody;

  /// No description provided for @sharedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-only · only the owner enters scores'**
  String get sharedReadOnly;

  /// No description provided for @sharedLastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String sharedLastUpdate(String date);

  /// No description provided for @sharedTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get sharedTotals;

  /// No description provided for @sharedRounds.
  ///
  /// In en, this message translates to:
  /// **'Hands'**
  String get sharedRounds;

  /// No description provided for @sharedFinalTable.
  ///
  /// In en, this message translates to:
  /// **'Final scoreboard'**
  String get sharedFinalTable;

  /// No description provided for @sharedRoundLabel.
  ///
  /// In en, this message translates to:
  /// **'Hand {n}'**
  String sharedRoundLabel(int n);

  /// No description provided for @sharedOwnerLabel.
  ///
  /// In en, this message translates to:
  /// **'Game owner: {name}'**
  String sharedOwnerLabel(String name);

  /// No description provided for @sharedLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave game'**
  String get sharedLeave;

  /// No description provided for @profileTaggableTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow being tagged'**
  String get profileTaggableTitle;

  /// No description provided for @profileTaggableBody.
  ///
  /// In en, this message translates to:
  /// **'If off, nobody can tag you in a new game; your existing tags are unaffected.'**
  String get profileTaggableBody;

  /// No description provided for @blockAction.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockAction;

  /// No description provided for @unblockAction.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblockAction;

  /// No description provided for @blockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get blockedTitle;

  /// No description provided for @blockedEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not blocked anyone.'**
  String get blockedEmpty;

  /// No description provided for @blockConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{name} cannot tag you, and you cannot tag them.'**
  String blockConfirmBody(String name);

  /// No description provided for @blockDone.
  ///
  /// In en, this message translates to:
  /// **'Blocked.'**
  String get blockDone;

  /// No description provided for @unblockDone.
  ///
  /// In en, this message translates to:
  /// **'Block removed.'**
  String get unblockDone;

  /// No description provided for @profileChangeUsername.
  ///
  /// In en, this message translates to:
  /// **'Change username'**
  String get profileChangeUsername;

  /// No description provided for @profileChangeUsernameBody.
  ///
  /// In en, this message translates to:
  /// **'Your new name is also updated in games you own and tags. Your old name becomes available to others.'**
  String get profileChangeUsernameBody;

  /// No description provided for @profileChangeUsernameDone.
  ///
  /// In en, this message translates to:
  /// **'Your username was updated.'**
  String get profileChangeUsernameDone;

  /// No description provided for @profileUsernameSame.
  ///
  /// In en, this message translates to:
  /// **'This is already your username.'**
  String get profileUsernameSame;

  /// No description provided for @stepperDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get stepperDecrease;

  /// No description provided for @stepperIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get stepperIncrease;

  /// No description provided for @chartSummary.
  ///
  /// In en, this message translates to:
  /// **'Score chart'**
  String get chartSummary;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
