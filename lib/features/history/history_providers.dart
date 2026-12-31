import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';

/// Bitmiş bir oyun + hesaplanmış kazananlar (geçmiş listesi için).
/// Tam snapshot yerine [FinishedSessionSummary] taşır: liste/istatistik
/// tüm ellerin yüklenmesini gerektirmez.
class FinishedSessionEntry {
  const FinishedSessionEntry(this.summary);

  final FinishedSessionSummary summary;

  GameSession get session => summary.session;
  Map<String, String> get config => summary.config;
  List<PlayerRecord> get playersSeatOrder => summary.playersSeatOrder;
  int get roundCount => summary.roundCount;

  GameType? get type => GameType.fromStorageKey(session.gameType);

  Map<int, int> get displayedTotals =>
      GameDefinitions.displayedTotals(type, config, summary.totalsByPlayerId);

  Set<int> get winnerIds {
    final t = type;
    if (t == null) return const {};
    return GameDefinitions.winners(
      t,
      config,
      [for (final player in playersSeatOrder) player.id],
      displayedTotals,
    );
  }
}

final finishedSessionsProvider =
    StreamProvider.autoDispose<List<FinishedSessionEntry>>((ref) async* {
  final repo = ref.watch(sessionRepositoryProvider);
  Future<List<FinishedSessionEntry>> load() async => [
        for (final summary in await repo.loadFinishedSummaries())
          FinishedSessionEntry(summary),
      ];

  yield await load();
  await for (final _ in repo.watchSessionDataChanges()) {
    yield await load();
  }
});

final historyAuditLogsProvider =
    FutureProvider.autoDispose.family<List<AuditLog>, int>((ref, sessionId) {
  return ref.watch(sessionRepositoryProvider).auditLogsForSession(sessionId);
});
