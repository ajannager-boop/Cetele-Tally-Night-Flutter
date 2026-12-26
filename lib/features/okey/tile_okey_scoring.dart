/// Pure scoring rules shared by 101 Okey and Classic Okey.
class TileOkeyScoring {
  TileOkeyScoring._();

  static const statusOpen = 'open';
  static const statusPairs = 'pairs';
  static const statusNotOpen = 'notopen';
  static const statusPairsNotOpen = 'pairsnotopen';
  static const finishNormal = 'normal';
  static const finishOkey = 'okey';
  static const finishPairs = 'pairs';
  static const finishPairsOkey = 'pairs_okey';
  static const finishElden = 'elden';
  static const finishEldenOkey = 'elden_okey';
  static const deckOutFull = 'full';
  static const deckOutHalf = 'half';
  static const deckOutCancel = 'cancel';
  static const notOpenPenalty = 202;
  static const finisherPoints = 101;
  static const jokerLeftPenalty = 101;
  static const indicatorPenalty = 1;
  static const maxFinisherPoints = 500;
  static const maxNotOpenPoints = 1000;
  static const maxJokerLeftPoints = 500;
  static const maxIndicatorPoints = 20;
  static const maxClassicBase = 20;
  static const maxRemaining = 1000;

  static int multiplier101(String type) => switch (type) {
        finishOkey || finishPairs || finishElden => 2,
        finishPairsOkey || finishEldenOkey => 4,
        _ => 1,
      };

  static Map<int, int> score101({
    required int? finisherId,
    required String finishType,
    required Map<int, String> statusByPlayerId,
    required Map<int, int> remainingByPlayerId,
    Set<int> jokerLeftIds = const {},
    required List<int> playerIds,
    int? partnerId,
    bool kafaSoft = false,
    Map<int, int> jokerCountByPlayerId = const {},
    int finisherPoints = 101,
    int notOpenPoints = 202,
    int jokerLeftPoints = 101,
    bool pairsNotOpenFlat = true,
    bool eldenPartnerZero = false,
    String deckOutRule = deckOutFull,
  }) {
    final finishPoints = finisherPoints.clamp(0, maxFinisherPoints).toInt();
    final notOpen = notOpenPoints.clamp(0, maxNotOpenPoints).toInt();
    final jokerPoints = jokerLeftPoints.clamp(0, maxJokerLeftPoints).toInt();
    final safeFinisher = finisherId != null && playerIds.contains(finisherId)
        ? finisherId
        : null;
    final safePartner = partnerId != null &&
            playerIds.contains(partnerId) &&
            partnerId != safeFinisher
        ? partnerId
        : null;
    if (safeFinisher == null && deckOutRule == deckOutCancel) {
      return {for (final id in playerIds) id: 0};
    }
    final multiplier = safeFinisher == null ? 1 : multiplier101(finishType);
    final elden = finishType == finishElden || finishType == finishEldenOkey;
    final partnerOpened = safePartner != null &&
        {statusOpen, statusPairs}.contains(statusByPlayerId[safePartner]);
    final kafaApplies =
        elden && kafaSoft && partnerOpened && safeFinisher != null;

    int jokerPenalty(int id, String status) {
      if (status != statusOpen && status != statusPairs) return 0;
      final count =
          (jokerCountByPlayerId[id] ?? (jokerLeftIds.contains(id) ? 1 : 0))
              .clamp(0, 2)
              .toInt();
      return count * jokerPoints;
    }

    return {
      for (final id in playerIds)
        id: _score101Player(
          id: id,
          finisherId: safeFinisher,
          partnerId: safePartner,
          status: statusByPlayerId[id] ?? statusNotOpen,
          remaining: remainingByPlayerId[id] ?? 0,
          multiplier: multiplier,
          elden: elden,
          kafaApplies: kafaApplies,
          pairsNotOpenFlat: pairsNotOpenFlat,
          eldenPartnerZero: eldenPartnerZero,
          deckOutRule: deckOutRule,
          finisherPoints: finishPoints,
          notOpenPoints: notOpen,
          jokerPenalty: jokerPenalty(id, statusByPlayerId[id] ?? statusNotOpen),
        ),
    };
  }

  static int _score101Player({
    required int id,
    required int? finisherId,
    required int? partnerId,
    required String status,
    required int remaining,
    required int multiplier,
    required bool elden,
    required bool kafaApplies,
    required bool pairsNotOpenFlat,
    required bool eldenPartnerZero,
    required String deckOutRule,
    required int finisherPoints,
    required int notOpenPoints,
    required int jokerPenalty,
  }) {
    if (id == finisherId) return -finisherPoints * multiplier;
    if (id == partnerId && finisherId != null && (!elden || eldenPartnerZero)) {
      return 0;
    }
    if (elden && finisherId != null) {
      if (kafaApplies) {
        final base = switch (status) {
          statusOpen => remaining.clamp(0, maxRemaining).toInt(),
          statusPairs => remaining.clamp(0, maxRemaining).toInt() * 2,
          _ => notOpenPoints * 2,
        };
        return base + jokerPenalty;
      }
      return notOpenPoints * multiplier + jokerPenalty;
    }
    final base = switch (status) {
      statusOpen => remaining.clamp(0, maxRemaining).toInt() * multiplier,
      statusPairs => remaining.clamp(0, maxRemaining).toInt() * 2 * multiplier,
      statusPairsNotOpen =>
        pairsNotOpenFlat ? notOpenPoints : notOpenPoints * 2 * multiplier,
      _ => finisherId == null && deckOutRule == deckOutHalf
          ? notOpenPoints ~/ 2
          : notOpenPoints * multiplier,
    };
    return base + jokerPenalty;
  }

  static const classicNormal = 'normal';
  static const classicOkey = 'okey';
  static const classicPairs = 'pairs';
  static const classicPairsOkey = 'pairs_okey';

  static int classicBasePoints(String profile) {
    if (profile.startsWith('custom')) {
      return (int.tryParse(profile.replaceFirst(RegExp(r'^custom:?'), '')) ?? 2)
          .clamp(1, maxClassicBase)
          .toInt();
    }
    if (profile.startsWith('2')) return 2;
    if (profile.startsWith('1')) return 1;
    return 2;
  }

  static int multiplierClassic(String type) => switch (type) {
        classicOkey || classicPairs => 2,
        classicPairsOkey => 4,
        _ => 1,
      };

  static Map<int, int> scoreClassic({
    required int? finisherId,
    required String finishType,
    required int? indicatorId,
    required List<int> seatPlayerIds,
    required String dropProfile,
    required bool teams,
    int indicatorPoints = indicatorPenalty,
    bool legacyTeamScoring = false,
  }) {
    final safeIndicatorPoints =
        indicatorPoints.clamp(0, maxIndicatorPoints).toInt();
    final safeFinisher =
        finisherId != null && seatPlayerIds.contains(finisherId)
            ? finisherId
            : null;
    final safeIndicator =
        indicatorId != null && seatPlayerIds.contains(indicatorId)
            ? indicatorId
            : null;
    final drop = classicBasePoints(dropProfile) * multiplierClassic(finishType);
    final scores = {for (final id in seatPlayerIds) id: 0};
    int teamOf(int id) => seatPlayerIds.indexOf(id) % 2;

    void chargeTeam(int team, int amount) {
      final members = seatPlayerIds.where((id) => teamOf(id) == team).toList();
      if (members.isEmpty || amount == 0) return;
      final share = amount ~/ members.length;
      var remainder = amount - share * members.length;
      for (final member in members) {
        final extra = remainder > 0 ? 1 : 0;
        if (remainder > 0) remainder--;
        scores[member] = scores[member]! - share - extra;
      }
    }

    if (teams && !legacyTeamScoring && seatPlayerIds.length == 4) {
      if (safeFinisher != null) {
        chargeTeam(1 - teamOf(safeFinisher), drop);
      }
      if (safeIndicator != null) {
        chargeTeam(1 - teamOf(safeIndicator), safeIndicatorPoints);
      }
      return scores;
    }
    for (final id in seatPlayerIds) {
      var score = 0;
      if (safeFinisher != null && id != safeFinisher) score -= drop;
      if (safeIndicator != null && id != safeIndicator) {
        if (!teams || teamOf(id) != teamOf(safeIndicator)) {
          score -= safeIndicatorPoints;
        }
      }
      scores[id] = score;
    }
    return scores;
  }
}
