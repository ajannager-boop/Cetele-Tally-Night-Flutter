/// Pure scoring rules for auction, team and Koz Maça Batak.
class BatakEngine {
  BatakEngine._();
  static const profileElKadar = 'el_kadar';
  static const profile10x = 'x10';
  static const modeAuction = 'ihale';
  static const modeTeams = 'esli';
  static const modeKozMaca = 'koz_maca';
  static const modeGommeli = 'gommeli';
  static const zeroOff = 'off';
  static const zeroFixed = 'fixed';
  static const zeroBid = 'bid';
  static const maxOthersPerTrick = 50;
  static const maxZeroFixedPoints = 500;
  static const maxBidPoints = 160;
  static const maxTricks = 16;

  static int expectedHandTotal(String mode) => mode == modeGommeli ? 16 : 13;
  static bool handTotalIsValid(String mode, Map<int, int> tricks) =>
      tricks.values.every((v) => v >= 0 && v <= maxTricks) &&
      tricks.values.fold(0, (a, b) => a + b) == expectedHandTotal(mode);
  static List<int> bidOptions(String mode) => mode == modeGommeli
      ? [for (var i = 50; i <= 160; i += 10) i]
      : mode == modeTeams
          ? [for (var i = 70; i <= 130; i += 10) i]
          : [for (var i = 40; i <= 130; i += 10) i];

  static int _zeroPenalty(String mode, int scale, int bidTricks, int tricks,
      String gameMode, int? fixedPoints) {
    if (mode == zeroOff) return 0;
    final minimum = gameMode == modeGommeli ? 2 : 1;
    if (tricks >= minimum) return 0;
    final fixed =
        (fixedPoints ?? 10 * scale).clamp(0, maxZeroFixedPoints).toInt();
    return mode == zeroBid ? -bidTricks * scale : -fixed;
  }

  static Map<int, int> scoreHand({
    required String mode,
    required String profile,
    required int? bidderId,
    required int bidPoints,
    required Map<int, int> tricksByPlayerId,
    required bool zeroPenaltyEnabled,
    String zeroMode = zeroFixed,
    int? othersPerTrick,
    int? zeroFixedPoints,
  }) {
    final scale = profile == profile10x ? 10 : 1;
    final effectiveZero = zeroPenaltyEnabled ? zeroMode : zeroOff;
    final others = othersPerTrick?.clamp(0, maxOthersPerTrick).toInt() ?? scale;
    final tricks = tricksByPlayerId
        .map((id, value) => MapEntry(id, value.clamp(0, maxTricks).toInt()));
    if (mode == modeKozMaca ||
        bidderId == null ||
        !tricks.containsKey(bidderId)) {
      return tricks.map((id, count) => MapEntry(id, count * 10));
    }
    final bid = bidPoints.clamp(0, maxBidPoints).toInt() ~/ 10;
    final bidderTricks = tricks[bidderId]!;
    return tricks.map((id, count) {
      final made = bidderTricks >= bid;
      final base = id == bidderId
          ? (made
              ? (profile == profile10x
                  ? bid * 10 + bidderTricks - bid
                  : bidderTricks)
              : -bid * scale)
          : count * others;
      final penalty = id != bidderId
          ? _zeroPenalty(
              effectiveZero, scale, bid, count, mode, zeroFixedPoints)
          : 0;
      return MapEntry(id, base + penalty);
    });
  }

  static Map<int, int> scoreTeamsHand({
    required String profile,
    required int bidderId,
    required int bidPoints,
    required Map<int, int> tricksByPlayerId,
    required List<int> seatOrder,
    required bool zeroPenaltyEnabled,
    String zeroMode = zeroFixed,
    bool defenderTeamTotal = false,
    int? othersPerTrick,
    int? zeroFixedPoints,
  }) {
    final scale = profile == profile10x ? 10 : 1;
    final others = othersPerTrick?.clamp(0, maxOthersPerTrick).toInt() ?? scale;
    final tricks = tricksByPlayerId
        .map((id, value) => MapEntry(id, value.clamp(0, maxTricks).toInt()));
    if (seatOrder.length != 4) return tricks.map((id, _) => MapEntry(id, 0));
    final bidderSeat = seatOrder.indexOf(bidderId);
    final team =
        bidderSeat < 0 ? <int>{} : {bidderId, seatOrder[(bidderSeat + 2) % 4]};
    final bid = bidPoints.clamp(0, maxBidPoints).toInt() ~/ 10;
    final teamTricks = team.fold<int>(0, (sum, id) => sum + (tricks[id] ?? 0));
    final made = teamTricks >= bid;
    final bidScore = made
        ? (profile == profile10x ? bid * 10 + teamTricks - bid : teamTricks)
        : -bid * scale;
    final defenders = seatOrder.where((id) => !team.contains(id)).toList();
    final defenderTricks =
        defenders.fold<int>(0, (sum, id) => sum + (tricks[id] ?? 0));
    final defense = defenderTeamTotal ? defenderTricks * others : null;
    return tricks.map((id, count) {
      final base = team.contains(id) ? bidScore : defense ?? count * others;
      final zero = zeroPenaltyEnabled &&
              !team.contains(id) &&
              defenderTricks == 0
          ? _zeroPenalty(zeroMode, scale, bid, 0, modeTeams, zeroFixedPoints)
          : 0;
      return MapEntry(id, base + zero);
    });
  }

  static Map<int, int> scoreKozMacaSozlu(
          Map<int, int> tricks, Map<int, int> contracts,
          {bool overPenalty = false}) =>
      tricks.map((id, raw) {
        final count = raw.clamp(0, 13).toInt();
        final contract = (contracts[id] ?? 1).clamp(1, 13).toInt();
        final score = overPenalty && count >= contract + 3
            ? -contract * 10
            : count >= contract
                ? contract * 10 + count - contract
                : -contract * 10;
        return MapEntry(id, score);
      });
}
