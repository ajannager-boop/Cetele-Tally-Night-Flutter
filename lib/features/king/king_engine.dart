/// Pure scoring and turn-order rules for the 20-hand King game.
enum KingKind { counts, selectOne, selectTwo }

enum KingStatus { out, between, batan }

class KingSection {
  const KingSection(this.key, this.kind, this.expectedTotal, this.unitPoints);
  final String key;
  final KingKind kind;
  final int expectedTotal;
  final int unitPoints;
  KingSection copyWith({int? unitPoints}) =>
      KingSection(key, kind, expectedTotal, unitPoints ?? this.unitPoints);
}

class KingRoundDef {
  const KingRoundDef(this.roundIndex, this.section, this.takerSeat);
  final int roundIndex;
  final KingSection section;
  final int takerSeat;
}

class KingEngine {
  KingEngine._();
  static const el = KingSection('el', KingKind.counts, 13, -50);
  static const kupa = KingSection('kupa', KingKind.counts, 13, -30);
  static const erkek = KingSection('erkek', KingKind.counts, 8, -60);
  static const kiz = KingSection('kiz', KingKind.counts, 4, -100);
  static const rifki = KingSection('rifki', KingKind.selectOne, 1, -320);
  static const sonIki = KingSection('soniki', KingKind.selectTwo, 2, -180);
  static const koz = KingSection('koz', KingKind.counts, 13, 50);
  static const allSections = [el, kupa, erkek, kiz, rifki, sonIki, koz];
  static const penaltySections = [el, kupa, erkek, kiz, rifki, sonIki];
  static const modeFixed = 'fixed';
  static const modeChoice = 'choice';
  static const batanBelowZero = 'belowZero';
  static const batanMinusTen = 'minus10';
  static const maxPenaltyPlays = 2;

  static KingSection sectionByKey(String key) =>
      allSections.where((s) => s.key == key).firstOrNull ?? el;
  static String pointsConfigKey(String key) => switch (key) {
        'el' => 'kingElPoints',
        'kupa' => 'kingKupaPoints',
        'erkek' => 'kingErkekPoints',
        'kiz' => 'kingKizPoints',
        'rifki' => 'kingRifkiPoints',
        'soniki' => 'kingSonIkiPoints',
        _ => 'kingKozPoints',
      };
  static (int, int) pointsRangeFor(String key) => switch (key) {
        'el' || 'kupa' || 'erkek' => (-500, 0),
        'kiz' || 'soniki' => (-1000, 0),
        'rifki' => (-2000, 0),
        _ => (0, 500),
      };
  static KingSection sectionWithPoints(
      KingSection section, Map<String, String> config) {
    final value = int.tryParse(config[pointsConfigKey(section.key)] ?? '');
    if (value == null) return section;
    final range = pointsRangeFor(section.key);
    return section.copyWith(
        unitPoints: value.clamp(range.$1, range.$2).toInt());
  }

  static int expectedHandTotal(KingSection section) => switch (section.kind) {
        KingKind.counts => section.expectedTotal * section.unitPoints,
        KingKind.selectOne => section.unitPoints,
        KingKind.selectTwo => 2 * section.unitPoints,
      };
  static int expectedMatchTotal(Map<String, String> config) =>
      2 *
          penaltySections.fold<int>(
              0,
              (sum, s) =>
                  sum + expectedHandTotal(sectionWithPoints(s, config))) +
      8 * expectedHandTotal(sectionWithPoints(koz, config));

  static List<KingRoundDef> buildSequence(int playerCount) {
    if (playerCount <= 0) return const [];
    final result = <KingRoundDef>[];
    var seat = 0;
    var kozTaker = 0;
    for (var cycle = 0; cycle < 2; cycle++) {
      void addPenalty(KingSection section) {
        result.add(
            KingRoundDef(result.length + 1, section, seat++ % playerCount));
      }

      void addKoz() {
        result.add(
            KingRoundDef(result.length + 1, koz, kozTaker++ % playerCount));
      }

      addPenalty(el);
      addPenalty(kupa);
      addPenalty(erkek);
      addPenalty(kiz);
      addKoz();
      addPenalty(rifki);
      addPenalty(sonIki);
      addKoz();
      addKoz();
      addKoz();
    }
    return result;
  }

  static Map<int, int> scoresForCounts(
      KingSection section, Map<int, int> counts) {
    final range = pointsRangeFor(section.key);
    final points = section.unitPoints.clamp(range.$1, range.$2).toInt();
    return counts
        .map((id, count) => MapEntry(id, count.clamp(0, 13).toInt() * points));
  }

  static bool countsTotalIsValid(KingSection section, Map<int, int> counts) =>
      counts.values.fold(0, (a, b) => a + b) == section.expectedTotal;
  static Map<int, int> scoresForRifki(int selectedPlayerId, List<int> ids,
          [int unitPoints = -320]) =>
      {
        for (final id in ids)
          id: id == selectedPlayerId ? unitPoints.clamp(-2000, 0).toInt() : 0
      };
  static Map<int, int> scoresForSonIki(
          int twelfthId, int thirteenthId, List<int> ids,
          [int unitPoints = -180]) =>
      {
        for (final id in ids)
          id: (id == twelfthId ? unitPoints.clamp(-1000, 0).toInt() : 0) +
              (id == thirteenthId ? unitPoints.clamp(-1000, 0).toInt() : 0)
      };
  static bool kingMadeReached(
          KingSection section, Map<int, int> counts, int threshold) =>
      section.key == koz.key && counts.values.any((v) => v >= threshold);

  static int selectorSeatForHand(int handIndexZeroBased, int playerCount) =>
      playerCount <= 0 ? 0 : handIndexZeroBased.clamp(0, 10000) % playerCount;
  static Map<int, (int, int)> choiceRightsRemaining(
      List<(int, String)> played, int playerCount) {
    if (playerCount <= 0) return const {};
    final rights = {
      for (var seat = 0; seat < playerCount; seat++) seat: (3, 2)
    };
    for (final (seat, key) in played) {
      final (penalty, trump) = rights[seat] ?? (3, 2);
      rights[seat] = key == koz.key
          ? (penalty, (trump - 1).clamp(0, 2).toInt())
          : ((penalty - 1).clamp(0, 3).toInt(), trump);
    }
    return rights;
  }

  static Map<String, int> penaltyPlayCounts(List<(int, String)> played) => {
        for (final section in penaltySections)
          section.key: played.where((p) => p.$2 == section.key).length
      };
  static bool firstFourPenaltyOnly(Map<String, String> config) =>
      config['kingFirstFourPenalty'] != 'off';
  static List<KingSection> choiceAvailableSections(
      int selectorSeat, List<(int, String)> played, int handIndexZeroBased,
      {bool firstFourOnly = true}) {
    // Yasal seçimler: kendi ceza hakkı (3) ve koz hakkı (2), aynı ceza
    // tekrarı yok, her ceza en çok 2 kez. Ayrıca seçim, kalan ellerin
    // kurallara uygun tamamlanabilmesini bozmamalı (yoksa ileride
    // kilitlenme/fallback kaçınılmaz olur).
    final legal =
        _legalSections(selectorSeat, played, handIndexZeroBased, firstFourOnly);
    final feasible = legal
        .where((section) => _canComplete(
            [...played, (selectorSeat, section.key)],
            handIndexZeroBased + 1,
            firstFourOnly))
        .toList();
    if (feasible.isNotEmpty) return feasible;
    if (legal.isNotEmpty) return legal;
    // Yalnız tutarsız eski oturum: en az oynanmış cezaya düş.
    final ownPenalties = played
        .where((p) => p.$1 == selectorSeat && p.$2 != koz.key)
        .map((p) => p.$2)
        .toSet();
    final counts = penaltyPlayCounts(played);
    final fallback = penaltySections
        .where((s) => !ownPenalties.contains(s.key))
        .toList()
      ..sort((a, b) => (counts[a.key] ?? 0).compareTo(counts[b.key] ?? 0));
    return fallback.isEmpty ? penaltySections : fallback;
  }

  static List<KingSection> _legalSections(int selectorSeat,
      List<(int, String)> played, int handIndexZeroBased, bool firstFourOnly) {
    final ownPenalties = played
        .where((p) => p.$1 == selectorSeat && p.$2 != koz.key)
        .map((p) => p.$2)
        .toSet();
    final counts = penaltyPlayCounts(played);
    final penalties = ownPenalties.length >= 3
        ? const <KingSection>[]
        : penaltySections
            .where((s) =>
                !ownPenalties.contains(s.key) &&
                (counts[s.key] ?? 0) < maxPenaltyPlays)
            .toList();
    final kozLeft =
        played.where((p) => p.$1 == selectorSeat && p.$2 == koz.key).length < 2;
    final kozAllowed = kozLeft && (!firstFourOnly || handIndexZeroBased >= 4);
    return [...penalties, if (kozAllowed) koz];
  }

  /// Kalan eller (20'ye kadar) haklar aşılmadan tamamlanabiliyor mu?
  /// Seçici koltuk her el bir ilerler (King 4 oyuncu).
  static bool _canComplete(
      List<(int, String)> played, int nextHand, bool firstFourOnly) {
    if (nextHand >= 20) return true;
    final memo = <String, bool>{};
    bool dfs(List<(int, String)> state, int hand) {
      if (hand >= 20) return true;
      final key = '$hand|${state.map((p) => '${p.$1}:${p.$2}').join(',')}';
      final cached = memo[key];
      if (cached != null) return cached;
      final seat = hand % 4;
      var ok = false;
      for (final section in _legalSections(seat, state, hand, firstFourOnly)) {
        if (dfs([...state, (seat, section.key)], hand + 1)) {
          ok = true;
          break;
        }
      }
      return memo[key] = ok;
    }

    return dfs(played, nextHand);
  }

  static KingStatus statusFor(int total, String? rule) => total >= 0
      ? KingStatus.out
      : (rule == batanMinusTen && total > -10
          ? KingStatus.between
          : KingStatus.batan);
}
