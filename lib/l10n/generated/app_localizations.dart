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
