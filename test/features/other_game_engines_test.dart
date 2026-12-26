import 'package:cetele/features/batak/batak_engine.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/features/king/king_engine.dart';
import 'package:cetele/features/kut/kut_engine.dart';
import 'package:cetele/features/okey/tile_okey_scoring.dart';
import 'package:cetele/features/pisti/pisti_engine.dart';
import 'package:cetele/features/tavla/tavla_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const hands = {1: 8, 2: 3, 3: 2, 4: 0};
  group('Batak golden rules', () {
    test(
        'profileElKadar_bidderMade',
        () => expect(
            BatakEngine.scoreHand(
                mode: BatakEngine.modeAuction,
                profile: BatakEngine.profileElKadar,
                bidderId: 1,
                bidPoints: 70,
                tricksByPlayerId: hands,
                zeroPenaltyEnabled: false),
            hands));
    test('profileElKadar_bidderFailed', () {
      final s = BatakEngine.scoreHand(
          mode: BatakEngine.modeAuction,
          profile: BatakEngine.profileElKadar,
          bidderId: 1,
          bidPoints: 90,
          tricksByPlayerId: hands,
          zeroPenaltyEnabled: false);
      expect(s[1], -9);
      expect(s[2], 3);
    });
    test('profile10x_madeAndFailed', () {
      final made = BatakEngine.scoreHand(
          mode: BatakEngine.modeAuction,
          profile: BatakEngine.profile10x,
          bidderId: 1,
          bidPoints: 70,
          tricksByPlayerId: hands,
          zeroPenaltyEnabled: false);
      expect(made[1], 71);
      expect(made[2], 30);
      final failed = BatakEngine.scoreHand(
          mode: BatakEngine.modeAuction,
          profile: BatakEngine.profile10x,
          bidderId: 1,
          bidPoints: 90,
          tricksByPlayerId: hands,
          zeroPenaltyEnabled: false);
      expect(failed[1], -90);
    });
    test('zeroPenalty_appliesToNonBidderWithZeroTricks', () {
      expect(
          BatakEngine.scoreHand(
              mode: BatakEngine.modeAuction,
              profile: BatakEngine.profileElKadar,
              bidderId: 1,
              bidPoints: 70,
              tricksByPlayerId: hands,
              zeroPenaltyEnabled: true)[4],
          -10);
      expect(
          BatakEngine.scoreHand(
              mode: BatakEngine.modeAuction,
              profile: BatakEngine.profile10x,
              bidderId: 1,
              bidPoints: 70,
              tricksByPlayerId: hands,
              zeroPenaltyEnabled: true)[4],
          -100);
    });
    test(
        'kozMaca_noAuction_allTimes10',
        () => expect(
            BatakEngine.scoreHand(
                mode: BatakEngine.modeKozMaca,
                profile: BatakEngine.profileElKadar,
                bidderId: null,
                bidPoints: 0,
                tricksByPlayerId: hands,
                zeroPenaltyEnabled: false),
            {1: 80, 2: 30, 3: 20, 4: 0}));
    test(
        'teams_bidIsJudgedOnCombinedTeamTricks',
        () => expect(
            BatakEngine.scoreTeamsHand(
                profile: BatakEngine.profileElKadar,
                bidderId: 1,
                bidPoints: 70,
                tricksByPlayerId: {1: 5, 2: 2, 3: 4, 4: 2},
                seatOrder: [1, 2, 3, 4],
                zeroPenaltyEnabled: false),
            {1: 9, 2: 2, 3: 9, 4: 2}));
    test(
        'teams_failedBidPenalizesWholeTeam',
        () => expect(
            BatakEngine.scoreTeamsHand(
                profile: BatakEngine.profileElKadar,
                bidderId: 1,
                bidPoints: 100,
                tricksByPlayerId: {1: 5, 2: 2, 3: 3, 4: 3},
                seatOrder: [1, 2, 3, 4],
                zeroPenaltyEnabled: false)[1],
            -10));
    test('teams_zeroPenaltyIsTeamBased', () {
      final s = BatakEngine.scoreTeamsHand(
          profile: BatakEngine.profileElKadar,
          bidderId: 1,
          bidPoints: 80,
          tricksByPlayerId: {1: 6, 2: 3, 3: 4, 4: 0},
          seatOrder: [1, 2, 3, 4],
          zeroPenaltyEnabled: true);
      expect(s[4], 0);
      final shutout = BatakEngine.scoreTeamsHand(
          profile: BatakEngine.profileElKadar,
          bidderId: 1,
          bidPoints: 80,
          tricksByPlayerId: {1: 9, 2: 0, 3: 4, 4: 0},
          seatOrder: [1, 2, 3, 4],
          zeroPenaltyEnabled: true);
      expect(shutout[2], -10);
      expect(shutout[4], -10);
    });
    test(
        'zeroPenaltyZeroBidModeUsesBidAmount',
        () => expect(
            BatakEngine.scoreHand(
                mode: BatakEngine.modeAuction,
                profile: BatakEngine.profileElKadar,
                bidderId: 1,
                bidPoints: 70,
                tricksByPlayerId: hands,
                zeroPenaltyEnabled: true,
                zeroMode: BatakEngine.zeroBid)[4],
            -7));
    test('gommeliZeroNeedsTwoTricks', () {
      final s = BatakEngine.scoreHand(
          mode: BatakEngine.modeGommeli,
          profile: BatakEngine.profileElKadar,
          bidderId: 1,
          bidPoints: 70,
          tricksByPlayerId: {1: 6, 2: 6, 3: 4},
          zeroPenaltyEnabled: true);
      expect(s, {1: -7, 2: 6, 3: 4});
    });
    test(
        'kozMacaContractScoring',
        () => expect(
            BatakEngine.scoreKozMacaSozlu(
                {1: 9, 2: 5, 3: 2}, {1: 7, 2: 8, 3: 6}),
            {1: 72, 2: -80, 3: -60}));
    test('handTotals_gommeliExpects16', () {
      expect(BatakEngine.expectedHandTotal(BatakEngine.modeGommeli), 16);
      expect(BatakEngine.expectedHandTotal(BatakEngine.modeAuction), 13);
      expect(
          BatakEngine.handTotalIsValid(BatakEngine.modeAuction, hands), isTrue);
      expect(BatakEngine.handTotalIsValid(BatakEngine.modeGommeli, hands),
          isFalse);
    });
    test(
        'teams_defenderTeamTotalWrittenToBothPartners',
        () => expect(
            BatakEngine.scoreTeamsHand(
                profile: BatakEngine.profileElKadar,
                bidderId: 1,
                bidPoints: 70,
                tricksByPlayerId: {1: 5, 2: 3, 3: 4, 4: 1},
                seatOrder: [1, 2, 3, 4],
                zeroPenaltyEnabled: false,
                defenderTeamTotal: true),
            {1: 9, 2: 4, 3: 9, 4: 4}));
    test('bidOptions_teamsIncludesForced70', () {
      expect(BatakEngine.bidOptions(BatakEngine.modeTeams).first, 70);
      expect(BatakEngine.bidOptions(BatakEngine.modeTeams).last, 130);
      expect(BatakEngine.bidOptions(BatakEngine.modeAuction).first, 40);
      expect(BatakEngine.bidOptions(BatakEngine.modeGommeli).last, 160);
    });
    test(
        'kozMacaContract_zeroIsNotAllowed',
        () => expect(
            BatakEngine.scoreKozMacaSozlu(
                {1: 0, 2: 1, 3: 13, 4: 2}, {1: 0, 2: 0, 3: 14, 4: 1}),
            {1: -10, 2: 10, 3: 130, 4: 11}));
    test(
        'profile10x_othersPerTrickVariant',
        () => expect(
            BatakEngine.scoreHand(
                mode: BatakEngine.modeAuction,
                profile: BatakEngine.profile10x,
                bidderId: 1,
                bidPoints: 70,
                tricksByPlayerId: hands,
                zeroPenaltyEnabled: false,
                othersPerTrick: 1),
            {1: 71, 2: 3, 3: 2, 4: 0}));
    test('zeroFixedPoints_customValueOverridesScale', () {
      expect(
          BatakEngine.scoreHand(
              mode: BatakEngine.modeAuction,
              profile: BatakEngine.profile10x,
              bidderId: 1,
              bidPoints: 70,
              tricksByPlayerId: hands,
              zeroPenaltyEnabled: true,
              zeroFixedPoints: 25)[4],
          -25);
    });
  });

  group('Pişti golden rules', () {
    test('emptySide_scoresZero',
        () => expect(PistiEngine.scoreSide(const PistiSideInput()), 0));
    test(
        'fullScore_combinesAllComponents',
        () => expect(
            PistiEngine.scoreSide(const PistiSideInput(
                pistiCount: 2,
                valePistiCount: 1,
                aceCount: 3,
                jackCount: 1,
                hasSinek2: true,
                hasKaro10: true,
                mostCards: true)),
            52));
    test(
        'mostCardsAutoResolvedFromCardsTaken',
        () => expect(
            PistiEngine.scoreHand(
                const PistiSideInput(pistiCount: 1, cardsTaken: 20),
                const PistiSideInput(pistiCount: 1, cardsTaken: 18)),
            (13, 10)));
    test(
        'mostCardsTieGivesNobodyPoints',
        () => expect(
            PistiEngine.scoreHand(
                const PistiSideInput(pistiCount: 1, cardsTaken: 17),
                const PistiSideInput(pistiCount: 1, cardsTaken: 17)),
            (10, 10)));
    test('aceAndJackCountsClamped', () {
      expect(PistiEngine.scoreSide(const PistiSideInput(aceCount: 9)), 4);
      expect(PistiEngine.scoreSide(const PistiSideInput(jackCount: -2)), 0);
    });
    test('customPoints_fromConfigAndScoring', () {
      final p = PistiEngine.pointsFromConfig(
          {'pistiPoints': '5', 'pistiMostCardsPoints': '4'});
      expect(p.pisti, 5);
      expect(p.valePisti, 20);
      expect(
          PistiEngine.scoreSide(
              const PistiSideInput(pistiCount: 1, mostCards: true), p),
          9);
      expect(p.cardPointsTotal(), 17);
      expect(p.cardPointsTotal(mostCardsAwarded: false), 13);
    });
    const validA = PistiSideInput(
        pistiCount: 1,
        aceCount: 3,
        jackCount: 2,
        hasSinek2: true,
        mostCards: true,
        cardsTaken: 30);
    const validB = PistiSideInput(
        aceCount: 1, jackCount: 2, hasKaro10: true, cardsTaken: 22);
    test('validate_validHandWithPisti_passes',
        () => expect(PistiEngine.validate(validA, validB), isEmpty));
    test('validate_pointsTotalCheckedEvenWithPisti', () {
      final errors = PistiEngine.validate(validA,
          const PistiSideInput(aceCount: 1, jackCount: 2, cardsTaken: 22));
      expect(
          errors,
          containsAll([
            PistiValidationError.pointsTotal,
            PistiValidationError.specialCard
          ]));
    });
    test('validate_cardsTotalMustBe52', () {
      expect(
          PistiEngine.validate(
              validA,
              const PistiSideInput(
                  aceCount: 1, jackCount: 2, hasKaro10: true, cardsTaken: 20)),
          contains(PistiValidationError.cardsTotal));
      expect(
          PistiEngine.validate(validA,
              const PistiSideInput(aceCount: 1, jackCount: 2, hasKaro10: true)),
          contains(PistiValidationError.cardsTotal));
    });
    test('validate_aceJackTotalsAndSpecialDuplicates', () {
      expect(PistiEngine.validate(const PistiSideInput(aceCount: 4), validB),
          contains(PistiValidationError.aceJackTotal));
      expect(
          PistiEngine.validate(
              validA,
              const PistiSideInput(
                  aceCount: 1,
                  jackCount: 2,
                  hasSinek2: true,
                  hasKaro10: true,
                  cardsTaken: 22)),
          contains(PistiValidationError.specialCard));
      expect(PistiEngine.validate(validA, validB.withMostCards(true)),
          contains(PistiValidationError.mostCardsDuplicate));
    });
    test('validate_countLimitsAndValePistiJacks', () {
      expect(PistiEngine.validate(const PistiSideInput(pistiCount: 27), validB),
          contains(PistiValidationError.countOutOfRange));
      expect(
          PistiEngine.validate(
              validA
                  .withMostCards(false)
                  .copyWith(valePistiCount: 1, jackCount: 1),
              validB),
          contains(PistiValidationError.valePistiJacks));
    });
    test('validate_cardsTooFewForMarkedCards', () {
      const a = PistiSideInput(
          aceCount: 3, jackCount: 2, hasSinek2: true, cardsTaken: 4);
      const b = PistiSideInput(
          aceCount: 1,
          jackCount: 2,
          hasKaro10: true,
          mostCards: true,
          cardsTaken: 48);
      expect(PistiEngine.validate(a, b),
          contains(PistiValidationError.cardsTooFew));
    });
    test(
        'validate_tieCardsTotal13_passes',
        () => expect(
            PistiEngine.validate(
                const PistiSideInput(
                    aceCount: 2, jackCount: 2, hasSinek2: true, cardsTaken: 26),
                const PistiSideInput(
                    aceCount: 2,
                    jackCount: 2,
                    hasKaro10: true,
                    cardsTaken: 26)),
            isEmpty));
    test(
        'validate_noMostCardsNoCards_isBlockedByTotal',
        () => expect(
            PistiEngine.validate(
                validA.withMostCards(false),
                const PistiSideInput(
                    aceCount: 1, jackCount: 2, hasKaro10: true)),
            contains(PistiValidationError.pointsTotal)));
  });

  group('Tavla golden rules', () {
    test('points_normalMarsKatmerli', () {
      expect(TavlaEngine.pointsFor(TavlaEngine.typeNormal, 1), 1);
      expect(TavlaEngine.pointsFor(TavlaEngine.typeMars, 1), 2);
      expect(TavlaEngine.pointsFor(TavlaEngine.typeKatmerli, 1), 3);
    });
    test('points_cubeMultiplies', () {
      expect(TavlaEngine.pointsFor(TavlaEngine.typeMars, 4), 8);
      expect(TavlaEngine.pointsFor(TavlaEngine.typeKatmerli, 32), 96);
    });
    test('points_dropIsNormalGameAtPreviousCube', () {
      expect(TavlaEngine.pointsFor(TavlaEngine.typeDrop, 2), 2);
      expect(TavlaEngine.pointsFor(TavlaEngine.typeDrop, 8), 8);
    });
    test('points_unknownTypeAndCubeRejected', () {
      expect(() => TavlaEngine.pointsFor('unknown', 1), throwsArgumentError);
      expect(() => TavlaEngine.pointsFor(TavlaEngine.typeNormal, 0),
          throwsArgumentError);
      expect(() => TavlaEngine.pointsFor(TavlaEngine.typeMars, 3),
          throwsArgumentError);
    });
    test('customPoints_fromConfigAndScoring', () {
      final p = TavlaEngine.pointsFromConfig({'tavlaMarsPoints': '3'});
      expect(p.normal, 1);
      expect(p.mars, 3);
      expect(p.katmerli, 3);
      expect(TavlaEngine.pointsFor(TavlaEngine.typeMars, 2, p), 6);
    });
    test('presets_traditionalAndModern', () {
      expect(TavlaEngine.rulesForPreset(TavlaEngine.presetTraditional),
          TavlaEngine.traditional);
      expect(TavlaEngine.rulesForPreset(TavlaEngine.presetModern),
          TavlaEngine.modern);
      expect(TavlaEngine.presetForRules(TavlaEngine.traditional),
          TavlaEngine.presetTraditional);
      expect(
          TavlaEngine.presetForRules(
              const TavlaRules(cube: true, katmerli: false, crawford: false)),
          TavlaEngine.presetCustom);
    });
    test('rulesFromConfig_legacySessionKeepsOldDefaults', () {
      final old = TavlaEngine.rulesFromConfig({});
      expect((old.cube, old.katmerli, old.crawford), (true, true, true));
      final disabled = TavlaEngine.rulesFromConfig(
          {'cube': 'off', 'katmerli': 'off', 'crawford': 'off'});
      expect((disabled.cube, disabled.katmerli, disabled.crawford),
          (false, false, false));
    });
  });

  group('Engine bounds', () {
    test('Küt rotation handles extreme and invalid round indices', () {
      expect(KutEngine.speakerPlayerId([10, 20, 30], 10, 0), 10);
      expect(KutEngine.speakerPlayerId([10, 20, 30], 10, -5), 10);
      expect(KutEngine.speakerPlayerId([], 10, 3), 0);
      expect(KutEngine.speakerPlayerId([10, 20, 30], 99, 2), 20);
    });
    test('Küt config point limits clamp', () {
      expect(KutEngine.resolveIslerPenaltyPoints(999999), 1000);
      expect(KutEngine.resolveSpeakerBonusPoints(999999), 1000);
      expect(
          KutEngine.speakerBonusPoints(
              enabled: true,
              bonusPoints: 999999,
              outcome: KutSpeakerOutcome.finished),
          -1000);
    });
    test('King sequence accepts bad player counts safely', () {
      expect(KingEngine.buildSequence(0), isEmpty);
      expect(KingEngine.buildSequence(-3), isEmpty);
      expect(KingEngine.buildSequence(4), hasLength(20));
    });
    test('King count inputs clamp', () {
      expect(KingEngine.scoresForCounts(KingEngine.el, {1: -2, 2: 99, 3: 5}),
          {1: 0, 2: -650, 3: -250});
    });
    test('King configured unit points clamp to section ranges', () {
      expect(
          KingEngine.sectionWithPoints(KingEngine.el, {'kingElPoints': '99999'})
              .unitPoints,
          0);
      expect(
          KingEngine.sectionWithPoints(
              KingEngine.el, {'kingElPoints': '-99999'}).unitPoints,
          -500);
      expect(
          KingEngine.sectionWithPoints(
              KingEngine.koz, {'kingKozPoints': '99999'}).unitPoints,
          500);
      expect(
          KingEngine.sectionWithPoints(KingEngine.koz, {'kingKozPoints': '-5'})
              .unitPoints,
          0);
    });
    test('team Batak with wrong player count returns zero scores', () {
      expect(
          BatakEngine.scoreTeamsHand(
              profile: BatakEngine.profileElKadar,
              bidderId: 1,
              bidPoints: 90,
              tricksByPlayerId: {1: 5, 2: 4, 3: 4},
              seatOrder: [1, 2, 3],
              zeroPenaltyEnabled: true),
          {1: 0, 2: 0, 3: 0});
      expect(
          BatakEngine.scoreTeamsHand(
                  profile: BatakEngine.profileElKadar,
                  bidderId: 1,
                  bidPoints: 90,
                  tricksByPlayerId: {for (var i = 1; i <= 5; i++) i: 2},
                  seatOrder: [1, 2, 3, 4, 5],
                  zeroPenaltyEnabled: true)
              .values,
          everyElement(0));
    });
    test('negative Batak fixed penalty cannot become a reward', () {
      final score = BatakEngine.scoreHand(
          mode: BatakEngine.modeAuction,
          profile: BatakEngine.profileElKadar,
          bidderId: 1,
          bidPoints: 70,
          tricksByPlayerId: {1: 7, 2: 6, 3: 0, 4: 0},
          zeroPenaltyEnabled: true,
          zeroFixedPoints: -100);
      expect(score[3], 0);
      expect(score[4], 0);
    });
    test('Batak manual values clamp', () {
      expect(
          BatakEngine.scoreHand(
              mode: BatakEngine.modeAuction,
              profile: BatakEngine.profileElKadar,
              bidderId: 1,
              bidPoints: 999999,
              tricksByPlayerId: {1: 7, 2: 3, 3: 3, 4: 0},
              zeroPenaltyEnabled: false,
              othersPerTrick: 999999)[2],
          150);
    });
    test('Pişti configured points clamp', () {
      final p = PistiEngine.pointsFromConfig(
          {'pistiPoints': '99999', 'pistiAcePoints': '-5'});
      expect((p.pisti, p.ace), (100, 0));
    });
    test('Tavla point config and score clamp', () {
      final p = TavlaEngine.pointsFromConfig(
          {'tavlaNormalPoints': '99999', 'tavlaMarsPoints': '-1'});
      expect((p.normal, p.mars), (20, 0));
      expect(
          TavlaEngine.pointsFor(
              TavlaEngine.typeNormal, 64, const TavlaPoints(normal: 99999)),
          1280);
    });
    test('Classic Okey custom profile clamps', () {
      expect(TileOkeyScoring.classicBasePoints('custom:99999'), 20);
      expect(TileOkeyScoring.classicBasePoints('custom:-5'), 1);
      expect(TileOkeyScoring.classicBasePoints('custom:abc'), 2);
    });
    test('Klassik Okey ignores unknown finish and indicator ids', () {
      expect(
          TileOkeyScoring.scoreClassic(
                  finisherId: 99,
                  finishType: TileOkeyScoring.classicNormal,
                  indicatorId: 98,
                  seatPlayerIds: [1, 2, 3, 4],
                  dropProfile: '2/4',
                  teams: true)
              .values,
          everyElement(0));
      final single = TileOkeyScoring.scoreClassic(
          finisherId: 1,
          finishType: TileOkeyScoring.classicNormal,
          indicatorId: 99,
          seatPlayerIds: [1, 2, 3, 4],
          dropProfile: '2/4',
          teams: false);
      expect((single[1], single[2]), (0, -2));
    });
    test('101 unknown finisher and overflows clamp', () {
      expect(
          TileOkeyScoring.score101(
              finisherId: 99,
              finishType: TileOkeyScoring.finishNormal,
              statusByPlayerId: {
                1: TileOkeyScoring.statusOpen,
                2: TileOkeyScoring.statusNotOpen
              },
              remainingByPlayerId: {1: 999999},
              playerIds: [1, 2],
              finisherPoints: 999999,
              notOpenPoints: 999999),
          {1: 1000, 2: 1000});
    });
    test('GameDefinitions config values clamp', () {
      expect(
          GameDefinitions.decodePresetList('A|999999999,B|-999999999')
              .map((p) => p.points),
          [1000000, -1000000]);
      expect(
          GameDefinitions.penaltyPresets(
                  GameType.okey101, {'penaltyPoints': '99999'})
              .every((p) => p.points == 1000),
          isTrue);
      expect(
          GameDefinitions.expectedRounds(GameType.okey101, {'hands': '99999'}),
          1000);
    });
  });
}
