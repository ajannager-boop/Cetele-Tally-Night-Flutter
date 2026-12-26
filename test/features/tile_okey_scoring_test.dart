import 'package:cetele/features/okey/tile_okey_scoring.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const players = [1, 2, 3, 4];
  group('101 Okey scoring', () {
    test('normal, multiplier and finish categories', () {
      expect(
          TileOkeyScoring.score101(
              finisherId: 1,
              finishType: TileOkeyScoring.finishNormal,
              statusByPlayerId: {
                2: TileOkeyScoring.statusOpen,
                3: TileOkeyScoring.statusPairs
              },
              remainingByPlayerId: {2: 23, 3: 15},
              playerIds: players),
          {1: -101, 2: 23, 3: 30, 4: 202});
      expect(
          TileOkeyScoring.score101(
              finisherId: 1,
              finishType: TileOkeyScoring.finishOkey,
              statusByPlayerId: {2: TileOkeyScoring.statusOpen},
              remainingByPlayerId: {2: 23},
              jokerLeftIds: {2},
              playerIds: players),
          {1: -202, 2: 147, 3: 404, 4: 404});
      expect(
          TileOkeyScoring.score101(
              finisherId: 2,
              finishType: TileOkeyScoring.finishPairsOkey,
              statusByPlayerId: {1: TileOkeyScoring.statusPairs},
              remainingByPlayerId: {1: 10},
              playerIds: players)[1],
          80);
      expect(TileOkeyScoring.multiplier101(TileOkeyScoring.finishEldenOkey), 4);
    });
    test('elden, kafa, pair not open and partner options preserve the rules',
        () {
      final score = TileOkeyScoring.score101(
          finisherId: 1,
          finishType: TileOkeyScoring.finishElden,
          statusByPlayerId: {
            2: TileOkeyScoring.statusOpen,
            3: TileOkeyScoring.statusOpen,
            4: TileOkeyScoring.statusPairsNotOpen
          },
          remainingByPlayerId: {2: 10, 3: 10},
          jokerLeftIds: {2},
          playerIds: players,
          partnerId: 3,
          kafaSoft: true);
      expect(score, {1: -202, 2: 111, 3: 10, 4: 404});
      final partnerZero = TileOkeyScoring.score101(
          finisherId: 1,
          finishType: TileOkeyScoring.finishElden,
          statusByPlayerId: {},
          remainingByPlayerId: {},
          playerIds: players,
          partnerId: 3,
          eldenPartnerZero: true);
      expect(partnerZero[3], 0);
      expect(
          TileOkeyScoring.score101(
              finisherId: 1,
              finishType: TileOkeyScoring.finishOkey,
              statusByPlayerId: {2: TileOkeyScoring.statusPairsNotOpen},
              remainingByPlayerId: {},
              playerIds: players)[2],
          202);
      expect(
          TileOkeyScoring.score101(
              finisherId: 1,
              finishType: TileOkeyScoring.finishOkey,
              statusByPlayerId: {2: TileOkeyScoring.statusPairsNotOpen},
              remainingByPlayerId: {},
              playerIds: players,
              pairsNotOpenFlat: false)[2],
          808);
    });
    test('deck out full, half and cancel plus invalid finisher fallback', () {
      Map<int, int> deck(String rule) => TileOkeyScoring.score101(
          finisherId: null,
          finishType: TileOkeyScoring.finishNormal,
          statusByPlayerId: {1: TileOkeyScoring.statusOpen},
          remainingByPlayerId: {1: 40},
          playerIds: players,
          deckOutRule: rule);
      expect(
          deck(TileOkeyScoring.deckOutFull), {1: 40, 2: 202, 3: 202, 4: 202});
      expect(
          deck(TileOkeyScoring.deckOutHalf), {1: 40, 2: 101, 3: 101, 4: 101});
      expect(deck(TileOkeyScoring.deckOutCancel), {1: 0, 2: 0, 3: 0, 4: 0});
      expect(
          TileOkeyScoring.score101(
              finisherId: 99,
              finishType: TileOkeyScoring.finishNormal,
              statusByPlayerId: {},
              remainingByPlayerId: {},
              playerIds: players)[1],
          202);
    });
    test('manual points, remaining cap and per joker charges clamp', () {
      expect(
          TileOkeyScoring.score101(
              finisherId: 1,
              finishType: TileOkeyScoring.finishNormal,
              statusByPlayerId: {2: TileOkeyScoring.statusOpen},
              remainingByPlayerId: {2: 9000},
              playerIds: players,
              finisherPoints: 900,
              notOpenPoints: 2000,
              jokerLeftPoints: 900,
              jokerCountByPlayerId: {2: 9})[2],
          2000);
      expect(
          TileOkeyScoring.score101(
              finisherId: 1,
              finishType: TileOkeyScoring.finishNormal,
              statusByPlayerId: {},
              remainingByPlayerId: {},
              playerIds: players,
              finisherPoints: 50)[1],
          -50);
    });
  });

  group('Classic Okey scoring', () {
    test('drop profile and finish multipliers', () {
      expect(TileOkeyScoring.classicBasePoints('2/4'), 2);
      expect(TileOkeyScoring.classicBasePoints('1/2'), 1);
      expect(TileOkeyScoring.classicBasePoints('custom:3'), 3);
      expect(TileOkeyScoring.classicBasePoints('custom:'), 2);
      expect(
          TileOkeyScoring.scoreClassic(
              finisherId: 1,
              finishType: TileOkeyScoring.classicPairsOkey,
              indicatorId: null,
              seatPlayerIds: players,
              dropProfile: '2/4',
              teams: false),
          {1: 0, 2: -8, 3: -8, 4: -8});
    });
    test('individual indicator and no finisher', () {
      expect(
          TileOkeyScoring.scoreClassic(
              finisherId: 1,
              finishType: TileOkeyScoring.classicNormal,
              indicatorId: 2,
              seatPlayerIds: players,
              dropProfile: '2/4',
              teams: false),
          {1: -1, 2: -2, 3: -3, 4: -3});
      expect(
          TileOkeyScoring.scoreClassic(
              finisherId: null,
              finishType: TileOkeyScoring.classicNormal,
              indicatorId: 3,
              seatPlayerIds: players,
              dropProfile: '1/2',
              teams: false),
          {1: -1, 2: -1, 3: 0, 4: -1});
    });
    test('team loss is one team amount, with legacy behavior preserved', () {
      expect(
          TileOkeyScoring.scoreClassic(
              finisherId: 1,
              finishType: TileOkeyScoring.classicNormal,
              indicatorId: null,
              seatPlayerIds: players,
              dropProfile: '2/4',
              teams: true),
          {1: 0, 2: -1, 3: 0, 4: -1});
      expect(
          TileOkeyScoring.scoreClassic(
              finisherId: 1,
              finishType: TileOkeyScoring.classicNormal,
              indicatorId: 1,
              seatPlayerIds: players,
              dropProfile: '2/4',
              teams: true),
          {1: 0, 2: -2, 3: 0, 4: -1});
      expect(
          TileOkeyScoring.scoreClassic(
              finisherId: 3,
              finishType: TileOkeyScoring.classicOkey,
              indicatorId: 1,
              seatPlayerIds: players,
              dropProfile: '1/2',
              teams: true,
              legacyTeamScoring: true),
          {1: -2, 2: -3, 3: 0, 4: -3});
    });
  });
}
