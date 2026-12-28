import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/account/account_service.dart';
import '../db/providers.dart';
import '../settings/settings.dart';
import 'sync_engine.dart';
import 'sync_gateway.dart';
import 'sync_models.dart';

const _deviceIdKey = 'sync_device_id';

/// Cihaz kimliği: ilk kullanımda üretilir, kalıcıdır (§3.3 deviceId).
String deviceIdFor(SharedPreferences prefs) {
  final existing = prefs.getString(_deviceIdKey);
  if (existing != null && existing.isNotEmpty) return existing;
  final id = newSyncId();
  prefs.setString(_deviceIdKey, id);
  return id;
}

enum SyncStatus { idle, syncing, synced, error }

class SyncState {
  const SyncState(this.status, {this.pending = 0, this.errorCode});
  final SyncStatus status;
  final int pending;
  final String? errorCode;
}

final syncStateProvider =
    NotifierProvider<SyncStateNotifier, SyncState>(SyncStateNotifier.new);

class SyncStateNotifier extends Notifier<SyncState> {
  @override
  SyncState build() => const SyncState(SyncStatus.idle);
  void set(SyncState value) => state = value;
}

final syncEngineProvider = Provider<SyncEngine>((ref) {
  return SyncEngine(
    ref.watch(appDatabaseProvider),
    FirestoreSyncGateway(),
    deviceId: deviceIdFor(ref.watch(sharedPreferencesProvider)),
  );
});

/// Girişli kullanıcı için senkronu bir kez çalıştırır. Hata sessiz
/// kalmaz: durum provider'ına koduyla yazılır, kuyruk korunur (§3.6).
Future<void> runSync(WidgetRef ref, String uid) async {
  final notifier = ref.read(syncStateProvider.notifier);
  final engine = ref.read(syncEngineProvider);
  notifier.set(const SyncState(SyncStatus.syncing));
  try {
    await engine.syncNow(uid);
    notifier.set(SyncState(SyncStatus.synced, pending: await engine.pendingCount()));
  } catch (e) {
    debugPrint('Çetele senkron hatası: $e');
    notifier.set(SyncState(
      SyncStatus.error,
      pending: await engine.pendingCount(),
      errorCode: '$e',
    ));
  }
}

/// Hesap silmede bulut ağacını gerçekten siler (§2.2 adım 2).
class FirestoreCloudDataDeleter implements CloudDataDeleter {
  FirestoreCloudDataDeleter([SyncGateway? gateway])
      : _gateway = gateway ?? FirestoreSyncGateway();

  final SyncGateway _gateway;

  @override
  Future<void> deleteCloudData(String uid) => _gateway.deleteUserTree(uid);
}
