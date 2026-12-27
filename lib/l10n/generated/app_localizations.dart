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
  /// **'Remaining points: {points}'**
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
