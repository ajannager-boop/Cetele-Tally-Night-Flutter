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
  /// **'New game'**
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
  /// **'{date} · {count} rounds'**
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
  /// **'El'**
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
  /// **'Pişti'**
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
  /// **'Ignore'**
  String get kingMadeIgnored;

  /// No description provided for @kingMadeCounted.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get kingMadeCounted;

  /// No description provided for @kingMadeCelebrate.
  ///
  /// In en, this message translates to:
  /// **'Celebrate'**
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
  /// **'Next round'**
  String get kutNextRound;

  /// No description provided for @kutEditScores.
  ///
  /// In en, this message translates to:
  /// **'Edit scores'**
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
  /// **'Available tasks'**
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
  /// **'Round points'**
  String get kutRoundPoints;

  /// No description provided for @kutBreakdownFormat.
  ///
  /// In en, this message translates to:
  /// **'Remaining {remaining} + Penalty {penalty}'**
  String kutBreakdownFormat(int remaining, int penalty);

  /// No description provided for @kutBreakdownBonusFormat.
  ///
  /// In en, this message translates to:
  /// **'Speaker bonus: {points}'**
  String kutBreakdownBonusFormat(String points);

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
  /// **'Game history'**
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
  /// **'Total games'**
  String get statsTotalGames;

  /// No description provided for @statsTotalRounds.
  ///
  /// In en, this message translates to:
  /// **'Total rounds'**
  String get statsTotalRounds;

  /// No description provided for @statsUniquePlayers.
  ///
  /// In en, this message translates to:
  /// **'Unique players'**
  String get statsUniquePlayers;

  /// No description provided for @statsMostPlayed.
  ///
  /// In en, this message translates to:
  /// **'Most played'**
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
  /// **'{count} dice'**
  String toolsDiceCount(Object count);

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
  /// **'Guide'**
  String get guideTitle;

  /// No description provided for @guideKut.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nLowest total score wins.\nPlayers:\nAt least 2 players; 3–5 recommended. Seat order can be rearranged and the first speaker is chosen.\nSeries:\nUse one of 6 preset series or a custom series. Tasks are followed by the final round.\nTasks:\nIn selectable mode tasks are chosen during play; the final round is locked until all tasks are done. In sequential mode the order is fixed.\nScoring:\nEach player enters their round score; digits only, empty is invalid. A player who finishes enters 0.\nWork penalty:\nA player who misses a task gets the configured penalty added per round.\nSpeaker bonus:\nWhen on, the speaker gets the bonus deducted if they finish, added if they fail.\nEnding:\nWhen all tasks and the final round are played the game ends and the lowest total wins; it can also be finished early with \'Finish now\'.'**
  String get guideKut;

  /// No description provided for @guideKing.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nHighest score after 20 rounds wins.\nSections:\nEl, Kupa, Erkek, Kız, Koz, Rıfkı and Son İki are played in order.\nPoints:\nEl, Kupa, Erkek, Kız, Rıfkı and Son İki are minus (penalty) points; Koz is plus points.\nChoice mode:\nThe selector picks the section; penalty and trump rights are limited. No trump in the first 4 rounds.\nKing Alone:\nTaking enough tricks in the trump round makes a King; according to the rule the round is ignored, counted or celebrated.\nEnding:\n20 rounds are played in the fixed order, or the game can be finished early.'**
  String get guideKing;

  /// No description provided for @guideOkey101.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nThe player who finishes gets the least penalty; the others are penalised by remaining tiles.\nPlayers:\n2–4 players in single mode; exactly 4 in teams mode. Teams are formed by seat order.\nFinishing:\nThe finisher gets no penalty; the others are scored by status (opened, not opened, double opened...).\nMultipliers:\nNormal ×1; joker, pairs or hand finish ×2; joker pairs or hand finish ×4.\nDeck runs out:\nDepending on the rule half penalty applies, or everybody scores 0.\nWinner:\nIn single mode the highest penalties lose; in teams mode the lower team total wins.\nPenalty items:\nIdle tile, joker discard, take back and joker taken can be added as separate penalties.'**
  String get guideOkey101;

  /// No description provided for @guideClassicOkey.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nIn race mode the first to drop from the starting score to zero loses; in fixed mode the highest total wins.\nPlayers:\n2–4 players in single mode; exactly 4 in teams mode.\nScoring:\nThe finisher scores 0; the others get the drop points for the hand type.\nDrop base:\nThe profile (1/2, 2/4 or custom) is multiplied by the hand multiplier.\nIndicator:\nWhen on, everyone except the indicator player gets indicator points.\nEnding:\nThe game ends when the fixed hand count is reached or a player reaches zero in race mode.'**
  String get guideClassicOkey;

  /// No description provided for @guideBatak.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nThe highest score wins.\nModes:\nAuction (4), teams (4), trump match (4) and buried (3).\nAuction:\nThe bidder scores by tricks taken; failing the bid gives a penalty.\nTricks:\nTricks taken in a round must total 13 (16 in buried mode).\nSide bust:\nPlayers other than the bidder who take no tricks get a penalty by rule.\nTrump match:\nTaking fewer tricks than the contract or exceeding it gives a penalty; without a contract each trick is ×10 points.\nEnding:\nThe game ends after the set number of rounds or when the target is reached.'**
  String get guideBatak;

  /// No description provided for @guidePisti.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nThe highest score wins (default target 101).\nPlayers:\nExactly 2 in single mode; exactly 4 in teams mode.\nPişti:\nMatching the top card makes a pişti; a jack pişti is worth more.\nPoints:\nPişti 10, jack pişti 20; ace, jack, clubs 2, diamonds 10 and most cards points are added.\nCard count:\nThe side with most cards scores; a tie gives nobody points.\nEnding:\nReaching the target wins; a tie at the target plays one more hand.'**
  String get guidePisti;

  /// No description provided for @guideTavla.
  ///
  /// In en, this message translates to:
  /// **'Goal:\nThe highest score wins (default target 5).\nPlayers:\nExactly 2 players.\nHand types:\nNormal 1, mars 2, katmerli 3 points (adjustable).\nCube:\nWhen the cube is on it can be offered; accepted doubles the stake by the cube value, a pass counts as normal.\nCrawford:\nWhen a player is one point from the target the cube is locked for one round; dead cube is included.\nEnding:\nReaching the target or the round limit wins.'**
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
  /// **'Export backup'**
  String get backupExport;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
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
  /// **'The file exceeds the 10 MB limit.'**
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
  /// **'Import'**
  String get backupImportConfirm;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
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
  /// **'Feedback'**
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
  /// **'Message is required.'**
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
  /// **'Could not send the feedback.'**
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
  /// **'Tally Night · Scorebook v{version}'**
  String homeFooter(String version);

  /// No description provided for @playersRegistered.
  ///
  /// In en, this message translates to:
  /// **'{count} players registered'**
  String playersRegistered(int count);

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
  /// **'Winner: {names}'**
  String shareWinnerFormat(String names);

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
