import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/stats_best_worst.dart';

void main() {
  test('highest-score games use max as best and min as worst', () {
    expect(
        bestWorst([-2170, -400, 100, 300], winnerHighest: true), (300, -2170));
  });

  test('lowest-score games use min as best and max as worst', () {
    expect(bestWorst([80, 250, 120], winnerHighest: false), (80, 250));
  });

  test('empty totals return a zero pair for either direction', () {
    expect(bestWorst([], winnerHighest: true), (0, 0));
    expect(bestWorst([], winnerHighest: false), (0, 0));
  });

  test('statistics direction matches GameDefinitions', () {
    final totals = [-100, 50];
    for (final type in [
      GameType.king,
      GameType.batak,
      GameType.pisti,
      GameType.tavla,
      GameType.okeyClassic,
    ]) {
      expect(
        bestWorst(totals,
            winnerHighest: GameDefinitions.winnerHighest(type, const {})),
        (50, -100),
        reason: '$type',
      );
    }
    expect(
      bestWorst(
        totals,
        winnerHighest:
            GameDefinitions.winnerHighest(GameType.okey101, const {}),
      ),
      (-100, 50),
    );
  });
}
