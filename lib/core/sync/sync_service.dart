import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/account/account_service.dart';
import '../backup/backup_manager.dart';
import '../db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import '../db/providers.dart';
import '../settings/settings.dart';
import 'sync_engine.dart';
import 'sync_gateway.dart';
import 'sync_models.dart';

const _deviceIdKey = 'sync_device_id';

/// Yerel veri kümesinin sahibi hesap. Farklı hesap girişinde yerel
/// kayıtlar sessizce yeni hesabın bulutuna yüklenmez; seçim sorulur.
const localDataOwnerKey = 'sync_local_data_owner_uid';

/// Hata metninden kısa, sabit kod çıkarır (ham exception sızmaz).
String shortSyncErrorCode(Object e) {
  final text = '$e';
  final match = RegExp(r'\[([a-z-]+)/([a-z-]+)\]').firstMatch(text);
  if (match != null) return match.group(2)!;
  for (final code in [
    'permission-denied',
    'unavailable',
    'deadline-exceeded',
    'unauthenticated',
    'network-request-failed',
  ]) {
    if (text.contains(code)) return code;
  }
  if (text.contains('TimeoutException')) return 'timeout';
  return 'unknown';
}

/// Cihaz kimliği: ilk kullanımda üretilir, kalıcıdır (§3.3 deviceId).
String deviceIdFor(SharedPreferences prefs) {
  final existing = prefs.getString(_deviceIdKey);
  // Kural deviceId <= 64; bozuk/uzun kayıt bütün senkronu reddettirir.
  if (existing != null && existing.isNotEmpty && existing.length <= 64) {
    return existing;
  }
  final id = newSyncId();
  prefs.setString(_deviceIdKey, id);
  return id;
}

enum SyncStatus { idle, syncing, synced, error, needsChoice }

class SyncState {
  const SyncState(
    this.status, {
    this.pending = 0,
    this.errorCode,
    this.lastSyncedAt,
    this.assessment,
  });
  final SyncStatus status;
  final int pending;
  final String? errorCode;

  /// Son başarılı senkron (epoch ms).
  final int? lastSyncedAt;

  /// İkisi de doluyken kullanıcı seçimini bekleyen durum (§3.5).
  final FirstSyncAssessment? assessment;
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

String _resolvedKey(String uid) => 'sync_first_resolved_$uid';
String _lastKey(String uid) => 'sync_last_at_$uid';

/// "Bulutu indir" öncesi otomatik yedeğin saklandığı anahtar (§3.5).
String preReplaceBackupKey(String uid) => 'sync_pre_replace_backup_$uid';

/// Girişli kullanıcı için senkronu çalıştırır. İlk girişte §3.5 üç durum:
/// yerel dolu/bulut boş → yükle; yerel boş/bulut dolu → indir; ikisi dolu
/// → kullanıcı seçimi beklenir, sessiz üstüne yazma yok.
bool _syncRunning = false;
bool _syncBlocked = false;

/// Hesap silme sürerken senkron başlamaz; süren senkronun bitmesi
/// beklenir ki silinen ağaca yazı gitmesin.
Future<void> withSyncBlocked(Future<void> Function() action) async {
  _syncBlocked = true;
  try {
    while (_syncRunning) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await action();
  } finally {
    _syncBlocked = false;
  }
}

bool get syncBlocked => _syncBlocked;

Future<void> runSync(WidgetRef ref, String uid) async {
  if (_syncRunning || _syncBlocked) return;
  _syncRunning = true;
  try {
    await _runSync(ref, uid);
  } finally {
    _syncRunning = false;
  }
}

Future<void> _runSync(WidgetRef ref, String uid) async {
  final notifier = ref.read(syncStateProvider.notifier);
  final engine = ref.read(syncEngineProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  final last = prefs.getInt(_lastKey(uid));
  notifier.set(SyncState(SyncStatus.syncing, lastSyncedAt: last));
  try {
    final localOwner = prefs.getString(localDataOwnerKey);
    final foreignLocal = localOwner != null && localOwner != uid;
    if (prefs.getBool(_resolvedKey(uid)) != true || foreignLocal) {
      final assessment = await engine.assessFirstSync(uid);
      final localFull =
          assessment.localPlayers > 0 || assessment.localSessions > 0;
      if (assessment.situation == FirstSyncSituation.bothFull ||
          (foreignLocal && localFull)) {
        notifier.set(SyncState(
          SyncStatus.needsChoice,
          pending: await engine.pendingCount(ownerUid: uid),
          lastSyncedAt: last,
          assessment: assessment,
        ));
        return;
      }
      // bothEmpty / localOnly / cloudOnly: syncNow üçünü de doğru yapar
      // (yükle, indir veya boş senkron).
    }
    await engine.syncNow(uid);
    await prefs.setBool(_resolvedKey(uid), true);
    await prefs.setString(localDataOwnerKey, uid);
    final now = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt(_lastKey(uid), now);
    notifier.set(SyncState(
      SyncStatus.synced,
      pending: await engine.pendingCount(ownerUid: uid),
      lastSyncedAt: now,
    ));
  } catch (e) {
    debugPrint('Çetele senkron hatası: $e');
    notifier.set(SyncState(
      SyncStatus.error,
      pending: await engine.pendingCount(ownerUid: uid),
      errorCode: shortSyncErrorCode(e),
      lastSyncedAt: last,
    ));
  }
}

/// Kullanıcının ilk giriş seçimini uygular (§3.5). Hiçbir yol sessiz
/// veri kaybı yapmaz: indirmede önce otomatik yedek saklanır.
Future<void> resolveFirstSync(
    WidgetRef ref, String uid, FirstSyncChoice choice) async {
  if (_syncRunning || _syncBlocked) return;
  _syncRunning = true;
  try {
    await _resolveFirstSync(ref, uid, choice);
  } finally {
    _syncRunning = false;
  }
}

Future<void> _resolveFirstSync(
    WidgetRef ref, String uid, FirstSyncChoice choice) async {
  final notifier = ref.read(syncStateProvider.notifier);
  final engine = ref.read(syncEngineProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  final last = prefs.getInt(_lastKey(uid));
  notifier.set(SyncState(SyncStatus.syncing, lastSyncedAt: last));
  try {
    switch (choice) {
      case FirstSyncChoice.merge:
        await engine.syncNow(uid);
      case FirstSyncChoice.downloadReplace:
        final backup =
            await BackupManager.exportJson(ref.read(appDatabaseProvider));
        await prefs.setString(preReplaceBackupKey(uid), backup);
        await engine.replaceLocalWithCloud(uid);
      case FirstSyncChoice.uploadReplace:
        await engine.replaceCloudWithLocal(uid);
    }
    await prefs.setBool(_resolvedKey(uid), true);
    await prefs.setString(localDataOwnerKey, uid);
    final now = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt(_lastKey(uid), now);
    notifier.set(SyncState(
      SyncStatus.synced,
      pending: await engine.pendingCount(ownerUid: uid),
      lastSyncedAt: now,
    ));
  } catch (e) {
    debugPrint('Çetele ilk senkron hatası: $e');
    notifier.set(SyncState(
      SyncStatus.error,
      pending: await engine.pendingCount(ownerUid: uid),
      errorCode: shortSyncErrorCode(e),
      lastSyncedAt: last,
    ));
  }
}

/// Yedek import sonrası senkron kimliği sıfırlanır: import syncMap'i
/// sildiğinden eski kayıtlar yeni kimlik alır; resolved bayrağı kalırsa
/// sessiz merge her şeyi çiftler. Bayrak kalkınca ilk senkron seçimi
/// (birleştir/indir/yükle) yeniden sorulur.
Future<void> resetSyncIdentityAfterImport(SharedPreferences prefs) async {
  for (final key in prefs.getKeys().toList()) {
    if (key.startsWith('sync_first_resolved_') ||
        key.startsWith('shared_mirror_sent_') ||
        key.startsWith('shared_mirror_dirty_') ||
        key.startsWith('shared_round_ids_') ||
        key.startsWith('shared_summary_')) {
      await prefs.remove(key);
    }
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

/// Hesap silme sonrası yerel temizlik: bu hesabın kuyruğu ve sahipsiz
/// eski kayıtlar, senkron/paylaşım prefs işaretleri, kendisine bağlı
/// oyuncu bağlantısı ve sahip olduğu paylaşım bayrakları temizlenir.
/// Başkasına bağlı oyuncular ve yerel oyunlar kalır.
Future<void> cleanupAfterAccountDeletion({
  required AppDatabase db,
  required SharedPreferences prefs,
  required String uid,
}) async {
  await db.transaction(() async {
    await (db.delete(db.syncOutbox)..where((o) => o.ownerUid.equals(uid))).go();
    await (db.delete(db.syncOutbox)..where((o) => o.ownerUid.isNull())).go();
    await (db.update(db.players)..where((pl) => pl.linkedUid.equals(uid)))
        .write(const PlayersCompanion(
      linkedUid: Value(null),
      linkedUsername: Value(null),
      linkedCode: Value(null),
    ));
    await (db.update(db.gameSessions)
          ..where((g) => g.sharedOwnerUid.equals(uid)))
        .write(const GameSessionsCompanion(
      sharingEnabled: Value(false),
      sharedOwnerUid: Value(null),
    ));
  });
  for (final key in prefs.getKeys().toList()) {
    if (key == _resolvedKey(uid) ||
        key == _lastKey(uid) ||
        key == preReplaceBackupKey(uid) ||
        key.startsWith('shared_mirror_sent_') ||
        key.startsWith('shared_mirror_dirty_') ||
        key.startsWith('shared_round_ids_') ||
        key.startsWith('shared_summary_')) {
      await prefs.remove(key);
    }
  }
}
