import 'package:cetele/features/okey/tile_okey_scoring.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const players = [1, 2, 3, 4];
  test('okey101_eldenEveryoneElse404', () {
    expect(
        TileOkeyScoring.score101(
            finisherId: 1,
            finishType: TileOkeyScoring.finishElden,
            statusByPlayerId: {},
            remainingByPlayerId: {},
            playerIds: players),
        {1: -202, 2: 404, 3: 404, 4: 404});
  });
  test('okey101_noFinisherBaseScoring', () {
    expect(
        TileOkeyScoring.score101(
            finisherId: null,
            finishType: TileOkeyScoring.finishNormal,
            statusByPlayerId: {1: TileOkeyScoring.statusOpen},
            remainingByPlayerId: {1: 40},
            playerIds: players),
        {1: 40, 2: 202, 3: 202, 4: 202});
  });
  test('classic_pairsOkAndNoFinisher', () {
    expect(
        TileOkeyScoring.scoreClassic(
            finisherId: 1,
            finishType: TileOkeyScoring.classicPairsOkey,
            indicatorId: null,
            seatPlayerIds: players,
            dropProfile: '2/4',
            teams: false),
        {1: 0, 2: -8, 3: -8, 4: -8});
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
  test('classic_teamsPartnerDoesNotDropAndOpposingTeamDropsOnce', () {
    final score = TileOkeyScoring.scoreClassic(
        finisherId: 1,
        finishType: TileOkeyScoring.classicNormal,
        indicatorId: null,
        seatPlayerIds: players,
        dropProfile: '2/4',
        teams: true);
    expect(score, {1: 0, 2: -1, 3: 0, 4: -1});
    expect(score[2]! + score[4]!, -2);
  });
  test('classic_teamsIndicatorIsOnePerTeam', () {
    expect(
        TileOkeyScoring.scoreClassic(
            finisherId: null,
            finishType: TileOkeyScoring.classicNormal,
            indicatorId: 1,
            seatPlayerIds: players,
            dropProfile: '2/4',
            teams: true),
        {1: 0, 2: -1, 3: 0, 4: 0});
  });
  test('classic_teamsFinisherAndIndicatorSameTeam', () {
    expect(
        TileOkeyScoring.scoreClassic(
            finisherId: 3,
            finishType: TileOkeyScoring.classicOkey,
            indicatorId: 1,
            seatPlayerIds: players,
            dropProfile: '1/2',
            teams: true),
        {1: 0, 2: -2, 3: 0, 4: -1});
  });
  test('classic_legacyTeamScoringKeepsOldBehaviour', () {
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
  test('classic_dropProfileFallbackIsTwoFour', () {
    expect(TileOkeyScoring.classicBasePoints(''), 2);
    expect(TileOkeyScoring.classicBasePoints('custom:'), 2);
    expect(TileOkeyScoring.classicBasePoints('custom:3'), 3);
  });
  test('classic_manualIndicatorPoints', () {
    expect(
        TileOkeyScoring.scoreClassic(
            finisherId: null,
            finishType: TileOkeyScoring.classicNormal,
            indicatorId: 1,
            seatPlayerIds: players,
            dropProfile: '2/4',
            teams: false,
            indicatorPoints: 3),
        {1: 0, 2: -3, 3: -3, 4: -3});
  });
  test('okey101_twoJokersLeftChargePerJoker', () {
    expect(
        TileOkeyScoring.score101(
            finisherId: 1,
            finishType: TileOkeyScoring.finishNormal,
            statusByPlayerId: {2: TileOkeyScoring.statusOpen},
            remainingByPlayerId: {2: 10},
            playerIds: players,
            jokerCountByPlayerId: {2: 2})[2],
        212);
  });
  test('okey101_pairsNotOpenFlatByDefaultMultipliedAsHouseRule', () {
    final status = {2: TileOkeyScoring.statusPairsNotOpen};
    expect(
        TileOkeyScoring.score101(
            finisherId: 1,
            finishType: TileOkeyScoring.finishOkey,
            statusByPlayerId: status,
            remainingByPlayerId: {},
            playerIds: players)[2],
        202);
    expect(
        TileOkeyScoring.score101(
            finisherId: 1,
            finishType: TileOkeyScoring.finishOkey,
            statusByPlayerId: status,
            remainingByPlayerId: {},
            playerIds: players,
            pairsNotOpenFlat: false)[2],
        808);
  });
  test('okey101_eldenPartnerZeroOption', () {
    expect(
        TileOkeyScoring.score101(
            finisherId: 1,
            finishType: TileOkeyScoring.finishElden,
            statusByPlayerId: {},
            remainingByPlayerId: {},
            playerIds: players,
            partnerId: 3,
            eldenPartnerZero: true)[3],
        0);
  });
}
