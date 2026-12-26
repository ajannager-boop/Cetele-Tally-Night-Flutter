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
}
