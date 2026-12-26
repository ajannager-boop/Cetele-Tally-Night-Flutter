enum GameType {
  kut,
  king,
  okey101,
  okeyClassic,
  batak,
  pisti,
  tavla,
  custom;

  String get storageKey => switch (this) {
        GameType.kut => 'KUT',
        GameType.king => 'KING',
        GameType.okey101 => 'OKEY_101',
        GameType.okeyClassic => 'OKEY_CLASSIC',
        GameType.batak => 'BATAK',
        GameType.pisti => 'PISTI',
        GameType.tavla => 'TAVLA',
        GameType.custom => 'CUSTOM',
      };

  static GameType? fromStorageKey(String value) => switch (value) {
        'KUT' => GameType.kut,
        'KING' => GameType.king,
        'OKEY_101' => GameType.okey101,
        'OKEY_CLASSIC' => GameType.okeyClassic,
        'BATAK' => GameType.batak,
        'PISTI' => GameType.pisti,
        'TAVLA' => GameType.tavla,
        'CUSTOM' => GameType.custom,
        _ => null,
      };
}
