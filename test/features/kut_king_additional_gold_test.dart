import 'package:cetele/features/king/king_engine.dart';
import 'package:cetele/features/kut/kut_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Küt translated gold cases', () {
    test('sequential order keeps the automatic final round last', () {
      final series = KutEngine.seriesById(1);
      expect(KutEngine.sequentialOrder(series),
          [...series.taskKeys, KutEngine.finalKey]);
      expect(KutEngine.sequentialOrder(series), isNot(contains('arabitis')));
    });
    test('the six series preserve classic lengths and task keys', () {
      expect(KutEngine.series.map((s) => KutEngine.totalRounds(s)),
          [12, 6, 14, 9, 17, 24]);
      expect(KutEngine.seriesById(1).taskKeys.first, 'one_triple_set');
      expect(KutEngine.seriesById(5).taskKeys, contains('six_pairs'));
      expect(KutEngine.seriesById(6).taskKeys, contains('seven_pairs'));
    });
    test('regular task pool has 51 unique selectable tasks', () {
      expect(KutEngine.regularTasks, hasLength(51));
      expect(KutEngine.regularTasks.toSet(), hasLength(51));
      expect(
          KutEngine.regularTasks,
          containsAll(
              ['one_five_run_one_triple_set', 'one_six_run_one_triple_set']));
    });
    test('speaker rotation advances from the chosen seat', () {
      expect(KutEngine.speakerPlayerId([10, 20, 30, 40], 20, 1), 20);
      expect(KutEngine.speakerPlayerId([10, 20, 30, 40], 20, 2), 30);
      expect(KutEngine.speakerPlayerId([10, 20, 30, 40], 20, 5), 20);
    });
    test('new work penalty is 25',
        () => expect(KutEngine.defaultIslerPenaltyPoints, 25));
    test('work penalty retains stored values and legacy fallback', () {
      expect([25, 75, 40, 0].map(KutEngine.resolveIslerPenaltyPoints),
          [25, 75, 40, 0]);
      expect(KutEngine.resolveIslerPenaltyPoints(null), 50);
      expect(KutEngine.resolveIslerPenaltyPoints(-5), 50);
    });
    test('speaker bonus defaults off and to 50 points', () {
      expect(KutEngine.defaultSpeakerBonusPoints, 50);
      expect(KutEngine.resolveSpeakerBonusEnabled(null), isFalse);
      expect(KutEngine.resolveSpeakerBonusEnabled(true), isTrue);
      expect(KutEngine.resolveSpeakerBonusPoints(null), 50);
    });
    test('opened speaker receives no bonus points', () {
      expect(
          KutEngine.speakerBonusPoints(
              enabled: true,
              bonusPoints: 50,
              outcome: KutSpeakerOutcome.opened),
          0);
    });
    test('bonus is zero while disabled or the outcome is unavailable', () {
      expect(
          KutEngine.speakerBonusPoints(
              enabled: false,
              bonusPoints: 50,
              outcome: KutSpeakerOutcome.finished),
          0);
      expect(
          KutEngine.speakerBonusPoints(
              enabled: true, bonusPoints: 50, outcome: null),
          0);
    });
    test('usual player count range is advisory for three to five', () {
      expect([2, 3, 4, 5, 6].map(KutEngine.isUsualPlayerCount),
          [false, true, true, true, false]);
    });
    test('remaining task selection omits completed work', () {
      final series = KutEngine.seriesById(1);
      expect(KutEngine.remainingTasks(series, {series.taskKeys.first}),
          series.taskKeys.skip(1));
    });
  });

  group('King translated gold cases', () {
    test('each seat receives exactly two fixed trump hands', () {
      final takers = KingEngine.buildSequence(4)
          .where((h) => h.section == KingEngine.koz)
          .map((h) => h.takerSeat)
          .toList();
      expect(takers, hasLength(8));
      expect([
        for (var seat = 0; seat < 4; seat++)
          takers.where((s) => s == seat).length
      ], [
        2,
        2,
        2,
        2
      ]);
    });
    test('each default cycle balances to zero', () {
      for (var start = 0; start < 20; start += 10) {
        expect(
            KingEngine.buildSequence(4).skip(start).take(10).fold<int>(
                0,
                (total, hand) =>
                    total + KingEngine.expectedHandTotal(hand.section)),
            0);
      }
    });
    test('count scores and total validation use the section units', () {
      final counts = {1: 5, 2: 4, 3: 3, 4: 1};
      expect(KingEngine.countsTotalIsValid(KingEngine.el, counts), isTrue);
      expect(KingEngine.countsTotalIsValid(KingEngine.el, {...counts, 4: 2}),
          isFalse);
      expect(KingEngine.scoresForCounts(KingEngine.el, counts),
          {1: -250, 2: -200, 3: -150, 4: -50});
    });
    test('Rıfkı and Son İki penalties target selected seats', () {
      expect(KingEngine.scoresForRifki(2, [1, 2, 3, 4]),
          {1: 0, 2: -320, 3: 0, 4: 0});
      expect(KingEngine.scoresForSonIki(1, 1, [1, 2, 3, 4]),
          {1: -360, 2: 0, 3: 0, 4: 0});
      expect(KingEngine.scoresForSonIki(1, 2, [1, 2, 3, 4]),
          {1: -180, 2: -180, 3: 0, 4: 0});
    });
    test('each penalty section can be played at most twice', () {
      final played = [(0, 'el'), (1, 'el'), (2, 'kupa')];
      expect(KingEngine.penaltyPlayCounts(played)['el'], 2);
      expect(KingEngine.penaltyPlayCounts(played)['kupa'], 1);
      expect(KingEngine.penaltyPlayCounts(played)['kiz'], 0);
      expect(
          KingEngine.choiceAvailableSections(3, played, 4)
              .any((s) => s.key == 'el'),
          isFalse);
    });
    test('choice mode keeps the first four hands penalty-only unless disabled',
        () {
      expect(KingEngine.firstFourPenaltyOnly({'kingFirstFourPenalty': 'on'}),
          isTrue);
      expect(KingEngine.firstFourPenaltyOnly({'kingFirstFourPenalty': 'off'}),
          isFalse);
      expect(
          KingEngine.choiceAvailableSections(0, [], 0)
              .any((s) => s.key == 'koz'),
          isFalse);
      expect(
          KingEngine.choiceAvailableSections(0, [], 0, firstFourOnly: false)
              .any((s) => s.key == 'koz'),
          isTrue);
    });
    test('manual King points recalculate the expected match total', () {
      expect(
          KingEngine.expectedMatchTotal({
            'kingElPoints': '-40',
            'kingRifkiPoints': '-300',
            'kingKozPoints': '60'
          }),
          1340);
      expect(KingEngine.sectionWithPoints(KingEngine.kupa, {}).unitPoints, -30);
    });
  });
}
