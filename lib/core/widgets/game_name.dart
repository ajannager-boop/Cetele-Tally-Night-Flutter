import '../../l10n/generated/app_localizations.dart';
import '../model/game_type.dart';

/// Oyun türünün yerelleştirilmiş adı (geçmiş/istatistik/rehber ortak).
String gameNameOf(AppLocalizations l, GameType? type) => switch (type) {
      GameType.kut => l.gameNameKut,
      GameType.king => l.gameNameKing,
      GameType.okey101 => l.gameNameOkey101,
      GameType.okeyClassic => l.gameNameClassicOkey,
      GameType.batak => l.gameNameBatak,
      GameType.pisti => l.gameNamePisti,
      GameType.tavla => l.gameNameTavla,
      GameType.custom => l.gameNameCustom,
      null => '',
    };
