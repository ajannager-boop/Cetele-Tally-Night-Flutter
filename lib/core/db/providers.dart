import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  (ref) => SessionRepository(ref.watch(appDatabaseProvider)),
);

/// Oturum snapshot'ını (her oyuncu kaydı + scorer durumu) sağlar.
/// Testlerde hata/bulunamadı senaryolarını desteklemek için family provider.
final sessionSnapshotProvider = FutureProvider.family<SessionSnapshot?, int>((ref, sessionId) async {
  return ref.watch(sessionRepositoryProvider).loadSnapshot(sessionId);
});

final customDefinitionRepositoryProvider = Provider<CustomDefinitionRepository>(
  (ref) => CustomDefinitionRepository(ref.watch(appDatabaseProvider)),
);
