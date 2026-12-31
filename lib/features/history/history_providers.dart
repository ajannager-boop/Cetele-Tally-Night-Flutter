import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';

/// Bitmiş bir oyun + hesaplanmış kazananlar (geçmiş listesi için).
class FinishedSessionEntry {
  const FinishedSessionEntry({required this.session, required this.snapshot});

  final GameSession session;
  final SessionSnapshot snapshot;

  GameType? get type => GameType.fromStorageKey(session.gameType);

  Map<int, int> get displayedTotals => GameDefinitions.displayedTotals(
      type, snapshot.config, snapshot.totalsByPlayerId);

  Set<int> get winnerIds {
    final t = type;
    if (t == null) return const {};
    return GameDefinitions.winners(
      t,
      snapshot.config,
      [for (final player in snapshot.playersSeatOrder) player.id],
      displayedTotals,
    );
  }
}

final finishedSessionsProvider =
    StreamProvider<List<FinishedSessionEntry>>((ref) async* {
  final repo = ref.watch(sessionRepositoryProvider);
  Future<List<FinishedSessionEntry>> load() async {
    final sessions = await repo.loadFinishedSessions();
    final entries = <FinishedSessionEntry>[];
    for (final session in sessions) {
      final snapshot = await repo.loadSnapshot(session.id);
      if (snapshot == null) continue;
      entries.add(FinishedSessionEntry(session: session, snapshot: snapshot));
    }
    return entries;
  }

  yield await load();
  await for (final _ in repo.watchSessionDataChanges()) {
    yield await load();
  }
});

final historyAuditLogsProvider =
    FutureProvider.family<List<AuditLog>, int>((ref, sessionId) {
  return ref.watch(sessionRepositoryProvider).auditLogsForSession(sessionId);
});
