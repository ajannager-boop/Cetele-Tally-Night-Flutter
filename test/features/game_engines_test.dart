import 'package:flutter_test/flutter_test.dart';
import 'package:cetele/features/king/king_engine.dart';
import 'package:cetele/features/kut/kut_engine.dart';

void main() {
  group('Küt engine', () {
    test('six known series include the automatic final round', () {
      expect(KutEngine.series, hasLength(6));
      expect(KutEngine.totalRounds(KutEngine.seriesById(1)), 12);
      expect(KutEngine.seriesById(99).id, 1);
      expect(KutEngine.sequentialOrder(KutEngine.seriesById(1)).last,
          KutEngine.finalKey);
      expect(KutEngine.regularTasks, hasLength(51));
    });
    test('speaker rotation and legacy penalty defaults match saved games', () {
      expect(KutEngine.speakerPlayerId([10, 20, 30, 40], 20, 5), 20);
      expect(KutEngine.resolveIslerPenaltyPoints(null), 50);
      expect(KutEngine.resolveIslerPenaltyPoints(-1), 50);
      expect(KutEngine.resolveIslerPenaltyPoints(1400), 1000);
    });
    test('speaker bonus sign follows outcome', () {
      expect(
          KutEngine.speakerBonusPoints(
              enabled: true,
              bonusPoints: 50,
              outcome: KutSpeakerOutcome.finished),
          -50);
      expect(
          KutEngine.speakerBonusPoints(
              enabled: true,
              bonusPoints: 50,
              outcome: KutSpeakerOutcome.notOpened),
          50);
      expect(
          KutEngine.speakerBonusPoints(
              enabled: true,
              bonusPoints: 50,
              outcome: KutSpeakerOutcome.opened),
          0);
    });
  });

  group('King engine', () {
    test('fixed schedule has 20 hands and balanced cycles', () {
      final sequence = KingEngine.buildSequence(4);
      expect(sequence, hasLength(20));
      expect(sequence.take(4).map((e) => e.section),
          [KingEngine.el, KingEngine.kupa, KingEngine.erkek, KingEngine.kiz]);
      expect(
          sequence.take(10).fold<int>(0,
              (sum, hand) => sum + KingEngine.expectedHandTotal(hand.section)),
          0);
      expect(
          sequence
              .where((e) => e.section == KingEngine.koz)
              .map((e) => e.takerSeat)
              .toSet(),
          {0, 1, 2, 3});
      expect(KingEngine.buildSequence(0), isEmpty);
    });
    test('scores sections, validates counts and detects King', () {
      final counts = {1: 5, 2: 4, 3: 3, 4: 1};
      expect(KingEngine.countsTotalIsValid(KingEngine.el, counts), isTrue);
      expect(KingEngine.scoresForCounts(KingEngine.el, counts),
          {1: -250, 2: -200, 3: -150, 4: -50});
      expect(KingEngine.scoresForSonIki(1, 1, [1, 2], -100), {1: -200, 2: 0});
      expect(KingEngine.kingMadeReached(KingEngine.koz, {1: 10}, 10), isTrue);
      expect(KingEngine.expectedMatchTotal({}), 0);
    });
    test('choice mode respects first four and falls back without locking', () {
      expect(KingEngine.firstFourPenaltyOnly({}), isTrue);
      expect(
          KingEngine.choiceAvailableSections(0, [], 0)
              .any((s) => s.key == 'koz'),
          isFalse);
      expect(
          KingEngine.choiceAvailableSections(0, [], 0, firstFourOnly: false)
              .any((s) => s.key == 'koz'),
          isTrue);
      final played = [(0, 'el'), (1, 'el'), (2, 'kupa')];
      expect(KingEngine.penaltyPlayCounts(played)['el'], 2);
      expect(
          KingEngine.choiceAvailableSections(3, played, 4)
              .any((s) => s.key == 'el'),
          isFalse);
    });
    test('legacy status boundaries remain supported', () {
      expect(KingEngine.statusFor(-1, null), KingStatus.batan);
      expect(KingEngine.statusFor(-9, KingEngine.batanMinusTen),
          KingStatus.between);
      expect(KingEngine.statusFor(-10, KingEngine.batanMinusTen),
          KingStatus.batan);
      expect(KingEngine.statusFor(0, KingEngine.batanMinusTen), KingStatus.out);
    });
  });
}
