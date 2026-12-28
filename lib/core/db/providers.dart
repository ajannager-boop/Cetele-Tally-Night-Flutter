import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/sharing/sharing_service.dart';
import '../settings/player_repository.dart';
import 'custom_definition_repository.dart';
import 'session_repository.dart';
import 'app_database.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final playerRepositoryProvider = Provider<PlayerRepository>(
  (ref) => PlayerRepository(ref.watch(appDatabaseProvider).playerDao),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(
    ref.watch(appDatabaseProvider),
    // K2: her oturum değişikliği paylaşım aynasını tazeler (§5.1).
    onSessionChanged: (sessionId,
        {deleted = false, sharingEnabled = false, sharedOwnerUid}) {
      try {
        ref.read(sharingServiceProvider).handleSessionChanged(
              sessionId,
              deleted: deleted,
              sharingEnabled: sharingEnabled,
              sharedOwnerUid: sharedOwnerUid,
            );
      } catch (_) {
        // Paylaşım katmanı hazır değilse oyun akışı etkilenmez.
      }
    },
  ),
);

/// Oturum snapshot'ını (her oyuncu kaydı + scorer durumu) sağlar.
/// Testlerde hata/bulunamadı senaryolarını desteklemek için family provider.
final sessionSnapshotProvider =
    FutureProvider.family<SessionSnapshot?, int>((ref, sessionId) async {
  return ref.watch(sessionRepositoryProvider).loadSnapshot(sessionId);
});

final customDefinitionRepositoryProvider = Provider<CustomDefinitionRepository>(
  (ref) => CustomDefinitionRepository(ref.watch(appDatabaseProvider)),
);
