import 'game_type.dart';

class PenaltyPreset {
  const PenaltyPreset({
    required this.typeKey,
    required this.label,
    required this.points,
  });

  final String typeKey;
  final String label;
  final int points;

  @override
  bool operator ==(Object other) =>
      other is PenaltyPreset &&
      other.typeKey == typeKey &&
      other.label == label &&
      other.points == points;

  @override
  int get hashCode => Object.hash(typeKey, label, points);
}

abstract final class GameDefinitions {
  static const keyFirstSpeaker = 'firstSpeaker';
  static const keyKingMadeWinner = 'kingMadeWinnerId';

  static const _batakModeAuction = 'ihale';
  static const _batakModeTeams = 'esli';
  static const _batakModeGommeli = 'gommeli';

  static Map<String, String> defaultsFor(GameType type) {
    final values = switch (type) {
      GameType.king => const {
          'threshold': '10',
          'kingMode': 'choice',
          'kingMadeRule': 'ignored',
          'kingFirstFourPenalty': 'on',
          'kingBatanRule': 'minus10',
          'kingElPoints': '-50',
          'kingKupaPoints': '-30',
          'kingErkekPoints': '-60',
          'kingKizPoints': '-100',
          'kingRifkiPoints': '-320',
          'kingSonIkiPoints': '-180',
          'kingKozPoints': '50',
        },
      GameType.okey101 => const {
          'hands': '5',
          'mode': 'single',
          'lossRule': 'last1',
          'penaltyPoints': '101',
          'kafa': 'off',
          'pairsNotOpenRule': 'flat',
          'eldenPartner': 'penalty',
          'deckOutRule': 'full',
          'finisherPoints': '101',
          'notOpenPoints': '202',
          'jokerLeftPoints': '101',
        },
      GameType.okeyClassic => const {
          'endMode': 'race',
          'endValue': '20',
          'startPoints': '20',
          'dropProfile': '2/4',
          'dropBase': '2',
          'mode': 'single',
          'indicator': 'on',
          'teamScoring': 'team',
          'indicatorPoints': '1',
        },
      GameType.batak => const {
          'mode': _batakModeAuction,
          'profile': 'el_kadar',
          'zeroPenalty': 'on',
          'zeroMode': 'bid',
          'kozSoz': 'on',
          'kozOver': 'on',
          'endMode': 'hands',
          'endValue': '11',
          'teamDefenderScoring': 'team',
        },
      GameType.pisti => const {
          'mode': 'single',
          'endMode': 'target',
          'endValue': '101',
          'pistiPoints': '10',
          'pistiValePoints': '20',
          'pistiAcePoints': '1',
          'pistiJackPoints': '1',
          'pistiSinek2Points': '2',
          'pistiKaro10Points': '3',
          'pistiMostCardsPoints': '3',
        },
      GameType.tavla => const {
          'endMode': 'target',
          'endValue': '5',
          'tavlaPreset': 'traditional',
          'cube': 'off',
          'katmerli': 'off',
          'crawford': 'off',
          'tavlaNormalPoints': '1',
          'tavlaMarsPoints': '2',
          'tavlaKatmerliPoints': '3',
        },
      GameType.kut || GameType.custom => const <String, String>{},
    };
    return Map.unmodifiable(values);
  }

  static int minPlayers(GameType type, Map<String, String> config) =>
      switch (type) {
        GameType.king => 4,
        GameType.batak => config['mode'] == _batakModeGommeli ? 3 : 4,
        GameType.pisti => config['mode'] == 'teams' ? 4 : 2,
        GameType.tavla => 2,
        GameType.custom => _readInt(config['minP'], 2).clamp(1, 20),
        GameType.kut => 2,
        _ => 2,
      };

  static int maxPlayers(GameType type, Map<String, String> config) =>
      switch (type) {
        GameType.king => 4,
        GameType.batak => config['mode'] == _batakModeGommeli ? 3 : 4,
        GameType.pisti => config['mode'] == 'teams' ? 4 : 2,
        GameType.tavla => 2,
        GameType.custom => _readInt(config['maxP'], 8).clamp(1, 20),
        GameType.kut => 8,
        _ => 4,
      };

  static bool playerCountValid(
    GameType type,
    Map<String, String> config,
    int count,
  ) {
    if (count < minPlayers(type, config) || count > maxPlayers(type, config)) {
      return false;
    }
    return switch (type) {
      GameType.king => count == 4,
      GameType.batak => count == (config['mode'] == _batakModeGommeli ? 3 : 4),
      GameType.pisti => count == (config['mode'] == 'teams' ? 4 : 2),
      GameType.tavla => count == 2,
      GameType.okey101 ||
      GameType.okeyClassic =>
        config['mode'] == 'teams' ? count == 4 : count >= 2 && count <= 4,
      _ => true,
    };
  }

  static List<int> setupValidPlayerCounts(
    GameType type,
    Map<String, String> config,
  ) =>
      switch (type) {
        GameType.king => const [4],
        GameType.batak => const [3, 4],
        GameType.pisti => const [2, 4],
        GameType.tavla => const [2],
        GameType.okey101 || GameType.okeyClassic => const [2, 3, 4],
        _ => _integerRange(minPlayers(type, config), maxPlayers(type, config)),
      };

  static Map<String, String> configForPlayerCount(
    GameType type,
    Map<String, String> config,
    int count,
  ) {
    final mode = config['mode'];
    return switch (type) {
      GameType.batak when count == 3 && mode != _batakModeGommeli => {
          ...config,
          'mode': _batakModeGommeli
        },
      GameType.batak when count == 4 && mode == _batakModeGommeli => {
          ...config,
          'mode': _batakModeAuction
        },
      GameType.pisti when count == 4 && mode != 'teams' => {
          ...config,
          'mode': 'teams'
        },
      GameType.pisti when count == 2 && mode == 'teams' => {
          ...config,
          'mode': 'single'
        },
      GameType.okey101 ||
      GameType.okeyClassic when count != 4 && mode == 'teams' =>
        {...config, 'mode': 'single'},
      _ => config,
    };
  }

  static bool isTeams(GameType type, Map<String, String> config) =>
      switch (type) {
        GameType.batak => config['mode'] == _batakModeTeams,
        GameType.okey101 ||
        GameType.okeyClassic ||
        GameType.pisti =>
          config['mode'] == 'teams',
        _ => false,
      };

  static bool winnerHighest(GameType type, Map<String, String> config) =>
      switch (type) {
        GameType.king ||
        GameType.batak ||
        GameType.pisti ||
        GameType.tavla ||
        GameType.okeyClassic =>
          true,
        GameType.custom => _strictBool(config['winnerHigh']) ?? true,
        _ => false,
      };

  static int expectedRounds(GameType type, Map<String, String> config) {
    final rounds = switch (type) {
      GameType.king => 20,
      GameType.okey101 => _readInt(config['hands'], 5),
      GameType.okeyClassic =>
        config['endMode'] == 'fixed' ? _readInt(config['endValue'], 13) : 0,
      GameType.batak =>
        config['endMode'] == 'hands' ? _readInt(config['endValue'], 15) : 0,
      GameType.pisti =>
        config['endMode'] == 'hands' ? _readInt(config['endValue'], 1) : 0,
      GameType.tavla =>
        config['endMode'] == 'hands' ? _readInt(config['endValue'], 10) : 0,
      GameType.custom =>
        config['endMode'] == 'hands' ? _readInt(config['endValue'], 10) : 0,
      GameType.kut => 0,
    };
    return rounds.clamp(0, 1000);
  }

  static int targetPoints(GameType type, Map<String, String> config) {
    if (type != GameType.batak &&
        type != GameType.pisti &&
        type != GameType.tavla &&
        type != GameType.custom) {
      return 0;
    }
    if (config['endMode'] != 'target') return 0;
    return _readInt(config['endValue'], 0).clamp(0, 1000000);
  }

  static bool targetReached(
    GameType type,
    Map<String, String> config,
    Map<int, int> totals, {
    List<int> seatPlayerIds = const [],
  }) {
    final target = targetPoints(type, config);
    if (target <= 0 || totals.isEmpty) return false;
    // Android: hedef kontrolü görünen toplamlara bakar (başlangıç
    // ofseti dahil), ham toplamlara değil. Eşli Pişti/Batak'ta iki eş de
    // taraf skorunun tamamını yazdığından takım toplamı iki kat sayar;
    // hedef bireysel toplamla (taraf skoruyla) ölçülür.
    final displayed = displayedTotals(type, config, totals);
    final values = displayed.values;
    final highest = values.reduce((a, b) => a > b ? a : b);
    return winnerHighest(type, config) ? highest >= target : highest > target;
  }

  static bool isTiedAtTarget(
    GameType type,
    Map<String, String> config,
    List<int> seatPlayerIds,
    Map<int, int> totals,
  ) {
    final target = targetPoints(type, config);
    if (target <= 0 || seatPlayerIds.isEmpty) return false;
    final displayed = displayedTotals(type, config, totals);
    // Hedefte beraberlik de bireysel birimde: eşli oyunda iki takımın
    // taraf skorları eşitse (eş toplamları zaten eşit) beraberliktir.
    final values = isTeams(type, config) && seatPlayerIds.length == 4
        ? teamScores(type, config, seatPlayerIds, displayed).values.toList()
        : seatPlayerIds.map((id) => displayed[id] ?? 0).toList();
    if (values.isEmpty) return false;
    if (winnerHighest(type, config)) {
      final best = values.reduce((a, b) => a > b ? a : b);
      return best >= target &&
          values.where((value) => value == best).length > 1;
    }
    final highest = values.reduce((a, b) => a > b ? a : b);
    final lowest = values.reduce((a, b) => a < b ? a : b);
    return highest > target &&
        values.where((value) => value == lowest).length > 1;
  }

  /// Display-only starting offset (never written into stored totals):
  /// Özel `start` and Klasik yarış `startPoints`. Missing keys fall back to 0
  /// (legacy behaviour, §4.4/§4.8).
  static int startOffset(GameType? type, Map<String, String> config) =>
      switch (type) {
        GameType.custom =>
          _readInt(config['start'], 0).clamp(-1000000, 1000000),
        GameType.okeyClassic when config['endMode'] == 'race' =>
          _readInt(config['startPoints'], 0).clamp(0, 1000000),
        _ => 0,
      };

  /// Totals with the display offset applied (history detail/statistics).
  static Map<int, int> displayedTotals(
    GameType? type,
    Map<String, String> config,
    Map<int, int> totals,
  ) {
    final offset = startOffset(type, config);
    if (offset == 0) return totals;
    return {
      for (final entry in totals.entries) entry.key: entry.value + offset,
    };
  }

  static List<PenaltyPreset> penaltyPresets(
    GameType type,
    Map<String, String> config,
  ) {
    if (type == GameType.okey101) {
      final points = _readInt(config['penaltyPoints'], 101).clamp(0, 1000);
      return [
        for (final key in const [
          'islek_tas',
          'okey_atma',
          'geri_toplama',
          'okey_alinmasi',
        ])
          PenaltyPreset(typeKey: key, label: key, points: points),
      ];
    }
    if (type == GameType.custom) return decodePresetList(config['penalties']);
    if (type == GameType.kut) {
      // Anahtar yoksa/negatifse eski davranış 50 (yeni varsayılan 25
      // kurulumda açıkça yazılır).
      final stored = int.tryParse(config['islerPenalty'] ?? '');
      final points =
          (stored != null && stored >= 0 ? stored : 50).clamp(0, 1000);
      return [
        PenaltyPreset(
          typeKey: 'isler_atma',
          label: 'isler_atma',
          points: points,
        ),
      ];
    }
    return const [];
  }

  static List<PenaltyPreset> quickScoreButtons(Map<String, String> config) =>
      decodePresetList(config['quick']);

  static String encodePresetList(List<PenaltyPreset> presets) => presets
      .map((preset) => '${sanitizeLabel(preset.label)}|${preset.points}')
      .join(',');

  static List<PenaltyPreset> decodePresetList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final presets = <PenaltyPreset>[];
    for (final part in raw.split(',')) {
      final divider = part.lastIndexOf('|');
      if (divider <= 0) continue;
      final points = int.tryParse(part.substring(divider + 1));
      if (points == null) continue;
      presets.add(PenaltyPreset(
        typeKey: 'custom_preset',
        label: part.substring(0, divider),
        points: points.clamp(-1000000, 1000000),
      ));
    }
    return presets;
  }

  static String sanitizeLabel(String value) => value
      .replaceAll(';', ' ')
      .replaceAll('=', ' ')
      .replaceAll(',', ' ')
      .replaceAll('|', ' ')
      .trim();

  static Set<int> winners(
    GameType type,
    Map<String, String> config,
    List<int> seatPlayerIds,
    Map<int, int> totals,
  ) {
    if (seatPlayerIds.isEmpty) return const {};
    if (type == GameType.king) {
      final kingMaker = int.tryParse(config[keyKingMadeWinner] ?? '');
      if (kingMaker != null && seatPlayerIds.contains(kingMaker)) {
        return {kingMaker};
      }
    }
    if (type == GameType.okey101 && !isTeams(type, config)) {
      final descending = [...seatPlayerIds]
        ..sort((a, b) => (totals[b] ?? 0).compareTo(totals[a] ?? 0));
      // 2 oyuncuda last2 herkes kaybeder demek olurdu: kilitli,
      // etkin kural last1'dir.
      final loserCount =
          (config['lossRule'] == 'last2' && seatPlayerIds.length > 2 ? 2 : 1)
              .clamp(1, seatPlayerIds.length);
      final threshold = totals[descending[loserCount - 1]] ?? 0;
      return {
        for (final id in seatPlayerIds)
          if ((totals[id] ?? 0) < threshold) id,
      };
    }
    if (isTeams(type, config) && seatPlayerIds.length == 4) {
      final groups = teamTotals(seatPlayerIds, totals);
      final best = winnerHighest(type, config)
          ? groups.values.reduce((a, b) => a > b ? a : b)
          : groups.values.reduce((a, b) => a < b ? a : b);
      final winningTeams = {
        for (final entry in groups.entries)
          if (entry.value == best) entry.key,
      };
      return {
        for (var index = 0; index < seatPlayerIds.length; index++)
          if (winningTeams.contains(teamOf(index))) seatPlayerIds[index],
      };
    }
    final values = seatPlayerIds.map((id) => totals[id] ?? 0);
    final best = winnerHighest(type, config)
        ? values.reduce((a, b) => a > b ? a : b)
        : values.reduce((a, b) => a < b ? a : b);
    return {
      for (final id in seatPlayerIds)
        if ((totals[id] ?? 0) == best) id,
    };
  }

  static List<int> ranking(
    GameType type,
    Map<String, String> config,
    List<int> seatPlayerIds,
    Map<int, int> totals,
  ) {
    // Eşitlikte koltuk sırası korunur (ters çevirme eşitleri bozardı).
    final descending = winnerHighest(type, config);
    final indexed = seatPlayerIds.indexed.toList()
      ..sort((a, b) {
        final compare = descending
            ? (totals[b.$2] ?? 0).compareTo(totals[a.$2] ?? 0)
            : (totals[a.$2] ?? 0).compareTo(totals[b.$2] ?? 0);
        return compare == 0 ? a.$1.compareTo(b.$1) : compare;
      });
    return indexed.map((entry) => entry.$2).toList();
  }

  static int teamOf(int seatIndex) => seatIndex % 2;

  static Map<int, int> teamTotals(
          List<int> seatPlayerIds, Map<int, int> totals) =>
      {
        0: seatPlayerIds.indexed
            .where((entry) => teamOf(entry.$1) == 0)
            .fold(0, (sum, entry) => sum + (totals[entry.$2] ?? 0)),
        1: seatPlayerIds.indexed
            .where((entry) => teamOf(entry.$1) == 1)
            .fold(0, (sum, entry) => sum + (totals[entry.$2] ?? 0)),
      };

  /// Gösterim/lider için takım skoru, hedef birimiyle aynı ölçekte.
  /// Pişti eşlide ve Batak eşlide (takım savunma hesabında) iki eş de
  /// taraf skorunun tamamını yazar: takım skoru eş toplamıdır, toplamı
  /// değil. 101 eşlide ve Klasik takım hesabında toplam doğrudur.
  static Map<int, int> teamScores(GameType type, Map<String, String> config,
      List<int> seatPlayerIds, Map<int, int> totals) {
    if (seatPlayerIds.length != 4) return teamTotals(seatPlayerIds, totals);
    final sideScore = type == GameType.pisti ||
        (type == GameType.batak && config['teamDefenderScoring'] == 'team');
    if (!sideScore) return teamTotals(seatPlayerIds, totals);
    return {
      0: totals[seatPlayerIds[0]] ?? 0,
      1: totals[seatPlayerIds[1]] ?? 0,
    };
  }

  /// Sonuç beraberliği: 101 tekli oyunda kazanan kümesi kaybeden
  /// dışındakilerdir; çok kazanan beraberlik değildir. Beraberlik,
  /// kazanan kümesi boşsa veya en iyi değer paylaşılıyorsa vardır.
  static bool isTie(GameType type, Map<String, String> config,
      List<int> seatPlayerIds, Map<int, int> totals) {
    if (seatPlayerIds.isEmpty) return false;
    final winnerSet = winners(type, config, seatPlayerIds, totals);
    if (winnerSet.isEmpty) return true;
    if (isTeams(type, config) && seatPlayerIds.length == 4) {
      return winnerSet.length == seatPlayerIds.length;
    }
    if (type == GameType.okey101) {
      // Kaybeden sınırında eşitlik winners'ı boşaltır (yukarıda);
      // dolu küme normal bitiştir.
      return false;
    }
    return winnerSet.length > 1;
  }

  static int _readInt(String? value, int fallback) =>
      int.tryParse(value ?? '') ?? fallback;

  static bool? _strictBool(String? value) => switch (value) {
        'true' => true,
        'false' => false,
        _ => null,
      };

  static List<int> _integerRange(int min, int max) => min > max
      ? const []
      : [for (var value = min; value <= max; value++) value];
}
