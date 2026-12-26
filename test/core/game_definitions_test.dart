import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';

void main() {
  test('King requires four players', () {
    expect(
        GameDefinitions.playerCountValid(GameType.king, const {}, 4), isTrue);
    expect(
        GameDefinitions.playerCountValid(GameType.king, const {}, 3), isFalse);
    expect(GameDefinitions.minPlayers(GameType.king, const {}), 4);
    expect(GameDefinitions.maxPlayers(GameType.king, const {}), 4);
  });

  test('Batak count validity follows its modes', () {
    expect(
        GameDefinitions.playerCountValid(GameType.batak, {'mode': 'esli'}, 4),
        isTrue);
    expect(
        GameDefinitions.playerCountValid(GameType.batak, {'mode': 'esli'}, 3),
        isFalse);
    expect(
        GameDefinitions.playerCountValid(
            GameType.batak, {'mode': 'koz_maca'}, 4),
        isTrue);
    expect(
        GameDefinitions.playerCountValid(
            GameType.batak, {'mode': 'koz_maca'}, 3),
        isFalse);
    expect(
        GameDefinitions.playerCountValid(GameType.batak, {'mode': 'ihale'}, 3),
        isFalse);
    expect(
        GameDefinitions.playerCountValid(GameType.batak, {'mode': 'ihale'}, 4),
        isTrue);
    expect(
        GameDefinitions.playerCountValid(
            GameType.batak, {'mode': 'gommeli'}, 3),
        isTrue);
    expect(
        GameDefinitions.playerCountValid(
            GameType.batak, {'mode': 'gommeli'}, 4),
        isFalse);
    expect(GameDefinitions.minPlayers(GameType.batak, {'mode': 'koz_maca'}), 4);
    expect(GameDefinitions.maxPlayers(GameType.batak, {'mode': 'gommeli'}), 3);
  });

  test('custom player range reads config and clamps to one through twenty', () {
    const config = {'minP': '2', 'maxP': '6'};
    expect(
        GameDefinitions.playerCountValid(GameType.custom, config, 2), isTrue);
    expect(
        GameDefinitions.playerCountValid(GameType.custom, config, 6), isTrue);
    expect(
        GameDefinitions.playerCountValid(GameType.custom, config, 7), isFalse);
    expect(GameDefinitions.minPlayers(GameType.custom, {'minP': '-4'}), 1);
    expect(GameDefinitions.maxPlayers(GameType.custom, {'maxP': '200'}), 20);
  });

  test('setup step accepts counts that can map to a valid mode', () {
    expect(
        GameDefinitions.setupValidPlayerCounts(GameType.king, const {}), [4]);
    expect(GameDefinitions.setupValidPlayerCounts(GameType.batak, const {}),
        [3, 4]);
    expect(GameDefinitions.setupValidPlayerCounts(GameType.pisti, const {}),
        [2, 4]);
    expect(
        GameDefinitions.setupValidPlayerCounts(GameType.tavla, const {}), [2]);
    expect(GameDefinitions.setupValidPlayerCounts(GameType.okey101, const {}),
        [2, 3, 4]);
    expect(
      GameDefinitions.setupValidPlayerCounts(
        GameType.custom,
        const {'minP': '2', 'maxP': '6'},
      ),
      [2, 3, 4, 5, 6],
    );
  });

  test(
      'setup aligns modes to the selected player count and preserves valid choices',
      () {
    expect(
      GameDefinitions.configForPlayerCount(
        GameType.batak,
        const {'mode': 'ihale'},
        3,
      )['mode'],
      'gommeli',
    );
    expect(
      GameDefinitions.configForPlayerCount(
        GameType.batak,
        const {'mode': 'gommeli'},
        4,
      )['mode'],
      'ihale',
    );
    expect(
      GameDefinitions.configForPlayerCount(
        GameType.batak,
        const {'mode': 'koz_maca'},
        4,
      )['mode'],
      'koz_maca',
    );
    expect(
      GameDefinitions.configForPlayerCount(
        GameType.pisti,
        const {'mode': 'single'},
        4,
      )['mode'],
      'teams',
    );
    expect(
      GameDefinitions.configForPlayerCount(
        GameType.pisti,
        const {'mode': 'teams'},
        2,
      )['mode'],
      'single',
    );
    expect(
      GameDefinitions.configForPlayerCount(
        GameType.okey101,
        const {'mode': 'teams'},
        3,
      )['mode'],
      'single',
    );
    expect(
      GameDefinitions.configForPlayerCount(
        GameType.okey101,
        const {'mode': 'teams'},
        4,
      )['mode'],
      'teams',
    );
    for (final type in [
      GameType.batak,
      GameType.pisti,
      GameType.okey101,
      GameType.okeyClassic,
    ]) {
      for (final count
          in GameDefinitions.setupValidPlayerCounts(type, const {})) {
        final aligned = GameDefinitions.configForPlayerCount(
          type,
          const {'mode': 'teams'},
          count,
        );
        expect(GameDefinitions.playerCountValid(type, aligned, count), isTrue);
      }
    }
  });

  test('winner direction uses the legacy rules for every type', () {
    for (final type in [
      GameType.king,
      GameType.batak,
      GameType.pisti,
      GameType.tavla,
      GameType.okeyClassic,
    ]) {
      expect(GameDefinitions.winnerHighest(type, const {}), isTrue,
          reason: '$type');
    }
    expect(GameDefinitions.winnerHighest(GameType.okey101, const {}), isFalse);
    expect(GameDefinitions.winnerHighest(GameType.custom, const {}), isTrue);
    expect(
      GameDefinitions.winnerHighest(
          GameType.custom, const {'winnerHigh': 'false'}),
      isFalse,
    );
    expect(
      GameDefinitions.winnerHighest(
          GameType.custom, const {'winnerHigh': 'FALSE'}),
      isTrue,
    );
  });

  test('expected rounds use legacy defaults and clamp to range', () {
    expect(GameDefinitions.expectedRounds(GameType.king, const {}), 20);
    expect(GameDefinitions.expectedRounds(GameType.okey101, const {}), 5);
    expect(GameDefinitions.expectedRounds(GameType.okeyClassic, const {}), 0);
    expect(
      GameDefinitions.expectedRounds(
        GameType.okeyClassic,
        const {'endMode': 'fixed'},
      ),
      13,
    );
    expect(
      GameDefinitions.expectedRounds(
        GameType.batak,
        const {'endMode': 'hands'},
      ),
      15,
    );
    expect(
      GameDefinitions.expectedRounds(
        GameType.pisti,
        const {'endMode': 'hands'},
      ),
      1,
    );
    expect(
      GameDefinitions.expectedRounds(
        GameType.tavla,
        const {'endMode': 'hands'},
      ),
      10,
    );
    expect(
      GameDefinitions.expectedRounds(
        GameType.custom,
        const {'endMode': 'hands', 'endValue': '4000'},
      ),
      1000,
    );
    expect(
      GameDefinitions.expectedRounds(
        GameType.custom,
        const {'endMode': 'hands', 'endValue': '-4'},
      ),
      0,
    );
  });

  test('target points only apply to target games and are clamped', () {
    expect(
      GameDefinitions.targetPoints(
        GameType.pisti,
        const {'endMode': 'target', 'endValue': '101'},
      ),
      101,
    );
    expect(
      GameDefinitions.targetPoints(
        GameType.tavla,
        const {'endMode': 'target', 'endValue': '2000000'},
      ),
      1000000,
    );
    expect(
      GameDefinitions.targetPoints(
        GameType.tavla,
        const {'endMode': 'free', 'endValue': '10'},
      ),
      0,
    );
    expect(
        GameDefinitions.targetPoints(
            GameType.king, const {'endMode': 'target'}),
        0);
  });

  test('high and low target rules differ at the threshold', () {
    const high = {'endMode': 'target', 'endValue': '101'};
    expect(GameDefinitions.targetReached(GameType.pisti, high, const {1: 101}),
        isTrue);
    expect(GameDefinitions.targetReached(GameType.pisti, high, const {1: 100}),
        isFalse);
    const low = {
      'winnerHigh': 'false',
      'endMode': 'target',
      'endValue': '101',
    };
    expect(
        GameDefinitions.targetReached(
            GameType.custom, low, const {1: 101, 2: 40}),
        isFalse);
    expect(
        GameDefinitions.targetReached(
            GameType.custom, low, const {1: 102, 2: 40}),
        isTrue);
    expect(
        GameDefinitions.targetReached(GameType.custom, low, const {}), isFalse);
  });

  test('target ties extend the round in the direction that can still win', () {
    const high = {'endMode': 'target', 'endValue': '101'};
    expect(
      GameDefinitions.isTiedAtTarget(
        GameType.pisti,
        high,
        const [1, 2, 3],
        const {1: 120, 2: 120, 3: 50},
      ),
      isTrue,
    );
    expect(
      GameDefinitions.isTiedAtTarget(
        GameType.pisti,
        high,
        const [1, 2, 3],
        const {1: 120, 2: 110, 3: 50},
      ),
      isFalse,
    );
    const low = {'winnerHigh': 'false', 'endMode': 'target', 'endValue': '101'};
    expect(
      GameDefinitions.isTiedAtTarget(
        GameType.custom,
        low,
        const [1, 2, 3],
        const {1: 150, 2: 40, 3: 40},
      ),
      isTrue,
    );
    expect(
      GameDefinitions.isTiedAtTarget(
        GameType.custom,
        low,
        const [1, 2, 3],
        const {1: 90, 2: 40, 3: 40},
      ),
      isFalse,
    );
  });

  test('team target ties use seat-parity team totals', () {
    const config = {'mode': 'esli', 'endMode': 'target', 'endValue': '101'};
    const seats = [1, 2, 3, 4];
    expect(
      GameDefinitions.isTiedAtTarget(
        GameType.batak,
        config,
        seats,
        const {1: 60, 2: 55, 3: 50, 4: 55},
      ),
      isTrue,
    );
    expect(
      GameDefinitions.isTiedAtTarget(
        GameType.batak,
        config,
        seats,
        const {1: 60, 2: 55, 3: 51, 4: 55},
      ),
      isFalse,
    );
  });

  test('101 loss rules, tied loser boundaries, and all-equal rounds', () {
    const seats = [1, 2, 3, 4];
    const totals = {1: 100, 2: 250, 3: 80, 4: 120};
    expect(
      GameDefinitions.winners(
        GameType.okey101,
        const {'mode': 'single', 'lossRule': 'last1'},
        seats,
        totals,
      ),
      {1, 3, 4},
    );
    expect(
      GameDefinitions.winners(
        GameType.okey101,
        const {'mode': 'single', 'lossRule': 'last2'},
        seats,
        totals,
      ),
      {1, 3},
    );
    expect(
      GameDefinitions.winners(
        GameType.okey101,
        const {'mode': 'single', 'lossRule': 'last1'},
        seats,
        const {1: 250, 2: 250, 3: 80, 4: 100},
      ),
      {3, 4},
    );
    expect(
      GameDefinitions.winners(
        GameType.okey101,
        const {'mode': 'single', 'lossRule': 'last2'},
        seats,
        const {1: 250, 2: 120, 3: 120, 4: 80},
      ),
      {4},
    );
    expect(
      GameDefinitions.winners(
        GameType.okey101,
        const {'mode': 'single', 'lossRule': 'last1'},
        const [1, 2],
        const {1: 202, 2: 202},
      ),
      isEmpty,
    );
  });

  test('team winners use seat parity and both teams win a tie', () {
    expect(GameDefinitions.teamOf(0), 0);
    expect(GameDefinitions.teamOf(1), 1);
    expect(GameDefinitions.teamOf(2), 0);
    expect(
      GameDefinitions.teamTotals(
        const [1, 2, 3, 4],
        const {1: 50, 2: 10, 3: 60, 4: 20},
      ),
      {0: 110, 1: 30},
    );
    expect(
      GameDefinitions.winners(
        GameType.batak,
        const {'mode': 'esli'},
        const [1, 2, 3, 4],
        const {1: 50, 2: 10, 3: 60, 4: 20},
      ),
      {1, 3},
    );
    expect(
      GameDefinitions.winners(
        GameType.batak,
        const {'mode': 'esli'},
        const [1, 2, 3, 4],
        const {1: 50, 2: 55, 3: 60, 4: 55},
      ),
      {1, 2, 3, 4},
    );
    expect(
      GameDefinitions.winners(
        GameType.okey101,
        const {'mode': 'teams'},
        const [1, 2, 3, 4],
        const {1: 100, 2: 90, 3: 50, 4: 60},
      ),
      {1, 2, 3, 4},
    );
  });

  test('King and general winners honor ties and King Made overrides', () {
    expect(
      GameDefinitions.winners(
        GameType.king,
        const {},
        const [1, 2, 3, 4],
        const {1: -100, 2: -100, 3: 60, 4: 60},
      ),
      {3, 4},
    );
    final totals = {1: -400, 2: -2170, 3: 100, 4: 300};
    for (final rule in ['ignored', 'counted']) {
      expect(
        GameDefinitions.winners(
          GameType.king,
          {'kingMadeRule': rule, GameDefinitions.keyKingMadeWinner: '2'},
          const [1, 2, 3, 4],
          totals,
        ),
        {2},
      );
    }
    expect(
      GameDefinitions.winners(
        GameType.king,
        const {'kingMadeRule': 'celebrate'},
        const [1, 2, 3, 4],
        totals,
      ),
      {4},
    );
    expect(
      GameDefinitions.winners(
        GameType.king,
        const {GameDefinitions.keyKingMadeWinner: '99'},
        const [1, 2, 3, 4],
        totals,
      ),
      {4},
    );
  });

  test(
      'ranking sorts by winner direction and preserves reversed high-score ties',
      () {
    expect(
      GameDefinitions.ranking(
        GameType.king,
        const {},
        const [1, 2, 3, 4],
        const {1: -100, 2: -100, 3: 60, 4: 60},
      ),
      [4, 3, 2, 1],
    );
    expect(
      GameDefinitions.ranking(
        GameType.okey101,
        const {},
        const [1, 2, 3],
        const {1: 80, 2: 250, 3: 120},
      ),
      [1, 3, 2],
    );
  });

  test('101 penalty presets use configured points and clamp', () {
    expect(
      GameDefinitions.penaltyPresets(GameType.okey101, const {})
          .map((p) => p.points),
      [101, 101, 101, 101],
    );
    expect(
      GameDefinitions.penaltyPresets(
        GameType.okey101,
        const {'penaltyPoints': '1200'},
      ).map((p) => p.points),
      [1000, 1000, 1000, 1000],
    );
    expect(GameDefinitions.penaltyPresets(GameType.pisti, const {}), isEmpty);
  });

  test('custom presets encode, sanitize, decode, and clamp points', () {
    const presets = [
      PenaltyPreset(typeKey: 'custom_preset', label: 'Bonus', points: 50),
      PenaltyPreset(typeKey: 'custom_preset', label: 'Ceza', points: -10),
    ];
    final encoded = GameDefinitions.encodePresetList(presets);
    expect(encoded, 'Bonus|50,Ceza|-10');
    expect(
      GameDefinitions.decodePresetList(encoded),
      presets,
    );
    expect(GameDefinitions.sanitizeLabel('  A;B=C,D|E  '), 'A B C D E');
    final parsed = GameDefinitions.decodePresetList(
      'x|1000000000,empty,|4,bad|x,last|3|9',
    );
    expect(parsed, [
      const PenaltyPreset(
          typeKey: 'custom_preset', label: 'x', points: 1000000),
      const PenaltyPreset(typeKey: 'custom_preset', label: 'last|3', points: 9),
    ]);
    expect(
        GameDefinitions.quickScoreButtons(const {'quick': 'Good|20'})
            .single
            .points,
        20);
  });

  test('101 defaults retain modern config and score presets', () {
    final defaults = GameDefinitions.defaultsFor(GameType.okey101);
    expect(defaults['hands'], '5');
    expect(defaults['mode'], 'single');
    expect(defaults['lossRule'], 'last1');
    expect(defaults['penaltyPoints'], '101');
    expect(defaults['kafa'], 'off');
    expect(defaults['pairsNotOpenRule'], 'flat');
    expect(defaults['eldenPartner'], 'penalty');
    expect(defaults['deckOutRule'], 'full');
    expect(defaults['finisherPoints'], '101');
    expect(defaults['notOpenPoints'], '202');
    expect(defaults['jokerLeftPoints'], '101');
    final presets = GameDefinitions.penaltyPresets(GameType.okey101, defaults);
    expect(presets.map((preset) => preset.typeKey), [
      'islek_tas',
      'okey_atma',
      'geri_toplama',
      'okey_alinmasi',
    ]);
  });

  test('King defaults retain the current choices and score values', () {
    final defaults = GameDefinitions.defaultsFor(GameType.king);
    expect(defaults['threshold'], '10');
    expect(defaults['kingMode'], 'choice');
    expect(defaults['kingMadeRule'], 'ignored');
    expect(defaults['kingFirstFourPenalty'], 'on');
    expect(defaults['kingBatanRule'], 'minus10');
    expect(defaults['kingElPoints'], '-50');
    expect(defaults['kingRifkiPoints'], '-320');
    expect(defaults['kingKozPoints'], '50');
  });

  test('Classic Okey defaults to the current race config', () {
    final defaults = GameDefinitions.defaultsFor(GameType.okeyClassic);
    expect(defaults['endMode'], 'race');
    expect(defaults['endValue'], '20');
    expect(defaults['startPoints'], '20');
    expect(defaults['dropProfile'], '2/4');
    expect(defaults['dropBase'], '2');
    expect(defaults['teamScoring'], 'team');
    expect(defaults['indicatorPoints'], '1');
    expect(GameDefinitions.expectedRounds(GameType.okeyClassic, defaults), 0);
  });

  test('Batak defaults preserve mode, zero rules, and match length', () {
    final defaults = GameDefinitions.defaultsFor(GameType.batak);
    expect(defaults['mode'], 'ihale');
    expect(defaults['zeroMode'], 'bid');
    expect(defaults['kozSoz'], 'on');
    expect(defaults['kozOver'], 'on');
    expect(defaults['endMode'], 'hands');
    expect(defaults['endValue'], '11');
    expect(defaults['teamDefenderScoring'], 'team');
    expect(GameDefinitions.expectedRounds(GameType.batak, defaults), 11);
  });

  test('Tavla defaults traditional play and can target one point', () {
    final defaults = GameDefinitions.defaultsFor(GameType.tavla);
    expect(defaults['tavlaPreset'], 'traditional');
    expect(defaults['cube'], 'off');
    expect(defaults['katmerli'], 'off');
    expect(defaults['crawford'], 'off');
    expect(defaults['tavlaNormalPoints'], '1');
    expect(defaults['tavlaMarsPoints'], '2');
    expect(defaults['tavlaKatmerliPoints'], '3');
    expect(
      GameDefinitions.targetPoints(
          GameType.tavla, {...defaults, 'endValue': '1'}),
      1,
    );
    expect(
      GameDefinitions.targetPoints(
          GameType.tavla, {...defaults, 'endMode': 'free'}),
      0,
    );
  });

  test('Pişti defaults preserve all configured point values', () {
    final defaults = GameDefinitions.defaultsFor(GameType.pisti);
    expect(defaults['mode'], 'single');
    expect(defaults['endMode'], 'target');
    expect(defaults['endValue'], '101');
    expect(defaults['pistiPoints'], '10');
    expect(defaults['pistiValePoints'], '20');
    expect(defaults['pistiAcePoints'], '1');
    expect(defaults['pistiJackPoints'], '1');
    expect(defaults['pistiSinek2Points'], '2');
    expect(defaults['pistiKaro10Points'], '3');
    expect(defaults['pistiMostCardsPoints'], '3');
  });

  test('Küt and Custom have no invented defaults', () {
    expect(GameDefinitions.defaultsFor(GameType.kut), isEmpty);
    expect(GameDefinitions.defaultsFor(GameType.custom), isEmpty);
  });
}
