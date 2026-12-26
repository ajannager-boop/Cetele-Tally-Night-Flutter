/// Pure rules and stable task keys for Küt / Amerikano.
enum KutMode { selectable, sequential }

enum KutSpeakerOutcome { finished, opened, notOpened }

class KutSeries {
  const KutSeries(this.id, this.taskKeys);
  final int id;
  final List<String> taskKeys;
}

class KutEngine {
  KutEngine._();

  static const finalKey = 'final_round';
  static const islerPenaltyTypeKey = 'isler_atma';
  static const speakerBonusTypeKey = 'speaker_bonus';
  static const defaultIslerPenaltyPoints = 25;
  static const legacyIslerPenaltyPoints = 50;
  static const defaultSpeakerBonusPoints = 50;
  static const maxScore = 1000000;
  static const maxConfigPoints = 1000;
  static const usualPlayerCountRange = (3, 5);

  static const regularTasks = <String>[
    'one_triple_set',
    'one_triple_run',
    'one_triple_set_one_triple_run',
    'two_triple_sets',
    'two_triple_runs',
    'two_triple_sets_one_triple_run',
    'two_triple_runs_one_triple_set',
    'two_triple_runs_two_triple_sets',
    'three_triple_sets',
    'three_triple_runs',
    'three_triple_sets_one_triple_run',
    'three_triple_runs_one_triple_set',
    'four_triple_sets',
    'four_triple_runs',
    'one_four_set',
    'one_four_run',
    'one_four_set_one_four_run',
    'one_four_set_one_triple_run',
    'one_four_run_one_triple_set',
    'two_four_sets',
    'two_four_runs',
    'two_four_sets_one_four_run',
    'two_four_runs_one_four_set',
    'three_four_sets',
    'three_four_runs',
    'one_five_run',
    'two_five_runs',
    'one_six_run',
    'two_six_runs',
    'one_seven_run',
    'one_eight_run',
    'one_five_run_one_four_set',
    'one_six_run_one_four_set',
    'one_seven_run_one_triple_set',
    'one_eight_run_one_triple_set',
    'three_pairs',
    'four_pairs',
    'five_pairs',
    'six_pairs',
    'seven_pairs',
    'three_pairs_one_triple_set',
    'three_pairs_one_triple_run',
    'three_pairs_one_four_set',
    'three_pairs_one_four_run',
    'three_pairs_one_five_run',
    'four_pairs_one_triple_set',
    'four_pairs_one_triple_run',
    'four_pairs_one_four_set',
    'four_pairs_one_four_run',
    'one_five_run_one_triple_set',
    'one_six_run_one_triple_set',
  ];

  static const series = <KutSeries>[
    KutSeries(1, [
      'one_triple_set',
      'one_triple_run',
      'two_triple_sets',
      'two_triple_runs',
      'one_triple_set_one_triple_run',
      'one_four_set',
      'one_four_run',
      'two_four_sets',
      'two_four_runs',
      'one_four_set_one_four_run',
      'one_five_run'
    ]),
    KutSeries(2, [
      'one_triple_set',
      'one_triple_run',
      'two_triple_sets',
      'two_triple_runs',
      'one_triple_set_one_triple_run'
    ]),
    KutSeries(3, [
      'one_triple_set',
      'one_triple_run',
      'two_triple_sets',
      'two_triple_runs',
      'one_triple_set_one_triple_run',
      'one_four_set',
      'one_four_run',
      'two_four_sets',
      'two_four_runs',
      'one_four_set_one_four_run',
      'one_five_run',
      'two_five_runs',
      'one_five_run_one_four_set'
    ]),
    KutSeries(4, [
      'one_triple_set',
      'one_triple_run',
      'two_triple_sets',
      'two_triple_runs',
      'one_triple_set_one_triple_run',
      'three_triple_sets',
      'three_triple_runs',
      'two_triple_runs_two_triple_sets'
    ]),
    KutSeries(5, [
      'one_triple_set',
      'one_triple_run',
      'two_triple_sets',
      'two_triple_runs',
      'one_triple_set_one_triple_run',
      'three_triple_sets',
      'three_triple_runs',
      'two_triple_runs_two_triple_sets',
      'one_four_set',
      'one_four_run',
      'one_four_set_one_four_run',
      'two_four_sets',
      'two_four_runs',
      'one_five_run',
      'one_six_run',
      'six_pairs'
    ]),
    KutSeries(6, [
      'one_triple_set',
      'one_triple_run',
      'two_triple_sets',
      'two_triple_runs',
      'one_triple_set_one_triple_run',
      'one_four_set',
      'one_four_run',
      'two_four_sets',
      'two_four_runs',
      'one_four_set_one_four_run',
      'three_triple_sets',
      'three_triple_runs',
      'two_triple_runs_two_triple_sets',
      'one_five_run',
      'two_five_runs',
      'one_five_run_one_four_set',
      'one_six_run',
      'one_seven_run',
      'three_four_sets',
      'six_pairs',
      'seven_pairs',
      'three_pairs_one_triple_set',
      'four_pairs_one_four_run'
    ]),
  ];

  static KutSeries seriesById(int id) =>
      series.where((s) => s.id == id).firstOrNull ?? series.first;
  static int totalRounds(KutSeries value) => value.taskKeys.length + 1;
  static List<String> sequentialOrder(KutSeries value) =>
      [...value.taskKeys, finalKey];
  static List<String> remainingTasks(KutSeries value, Set<String> completed) =>
      value.taskKeys.where((k) => !completed.contains(k)).toList();
  static bool isUsualPlayerCount(int count) => count >= 3 && count <= 5;

  static int speakerPlayerId(
      List<int> seats, int firstSpeakerId, int roundIndex) {
    if (seats.isEmpty) return 0;
    final first = seats.indexOf(firstSpeakerId).clamp(0, seats.length - 1);
    final offset = (roundIndex < 1 ? 0 : roundIndex - 1) % seats.length;
    return seats[(first + offset) % seats.length];
  }

  static int speakerBonusPoints(
      {required bool enabled,
      required int bonusPoints,
      required KutSpeakerOutcome? outcome}) {
    if (!enabled || bonusPoints <= 0) return 0;
    final value = bonusPoints.clamp(0, maxConfigPoints);
    return switch (outcome) {
      KutSpeakerOutcome.finished => -value,
      KutSpeakerOutcome.notOpened => value,
      _ => 0
    };
  }

  static int resolveIslerPenaltyPoints(int? stored) =>
      stored != null && stored >= 0
          ? stored.clamp(0, maxConfigPoints)
          : legacyIslerPenaltyPoints;
  static bool resolveSpeakerBonusEnabled(bool? stored) => stored ?? false;
  static int resolveSpeakerBonusPoints(int? stored) =>
      stored != null && stored >= 0
          ? stored.clamp(0, maxConfigPoints)
          : defaultSpeakerBonusPoints;
}
