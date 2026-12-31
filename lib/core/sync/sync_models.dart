import 'dart:convert';
import 'dart:math';

/// Senkronlanabilir kayıt türleri (şartname v2 §3.3).
abstract final class SyncEntity {
  static const player = 'player';
  static const session = 'session';
  static const round = 'round';
  static const customGame = 'customGame';
  static const customSeries = 'customSeries';

  /// K2 paylaşım aynası (§5.3): üst düzey `sharedSessions/{id}` belgesi;
  /// `data` belgenin düz alanlarıdır (sarmalayıcı yok).
  static const sharedSession = 'sharedSession';

  /// K2 paylaşılan el: `sharedSessions/{id}/rounds/{roundSyncId}`.
  static const sharedRound = 'sharedRound';

  /// K2 etiketi: `tags/{sessionSyncId}_{taggedUid}` (deterministik id,
  /// aynı oyunda tekrar etiket kuralla engellenir).
  static const tag = 'tag';
}

/// Bulut aynasındaki tek kayıt. Drift ana kaynak, Firestore aynadır (§3.1).
class SyncRecord {
  const SyncRecord({
    required this.syncId,
    required this.entityType,
    required this.data,
    required this.updatedAt,
    required this.deviceId,
    this.deleted = false,
  });

  final String syncId;
  final String entityType;

  /// Kayıt alanları (JSON uyumlu). Round kayıtlarında `sessionSyncId` taşır.
  final Map<String, Object?> data;

  /// Milisaniye epoch; çakışmada büyük olan kazanır (§3.4).
  final int updatedAt;
  final String deviceId;

  /// Tombstone: silme bu bayrakla taşınır, 90 gün saklanır (§3.4).
  final bool deleted;

  Map<String, Object?> toJson() => {
        'syncId': syncId,
        'entityType': entityType,
        'data': data,
        'updatedAt': updatedAt,
        'deviceId': deviceId,
        'deleted': deleted,
        'schemaVersion': 1,
      };

  factory SyncRecord.fromJson(Map<String, Object?> json) {
    final syncId = json['syncId'];
    final entityType = json['entityType'];
    final data = json['data'];
    final updatedAt = json['updatedAt'];
    if (syncId is! String ||
        syncId.isEmpty ||
        syncId.length > 64 ||
        entityType is! String ||
        entityType.isEmpty ||
        entityType.length > 32 ||
        data is! Map ||
        updatedAt is! num ||
        !updatedAt.isFinite) {
      throw const FormatException('Bozuk senkron kaydı');
    }
    // Saat kayması: gelecekten gelen damga LWW'yi sonsuza kilitlemesin;
    // en fazla 5 dk ileriye izin verilir (sunucu saati kararı ayrı).
    final ceiling = DateTime.now().millisecondsSinceEpoch + 5 * 60 * 1000;
    return SyncRecord(
      syncId: syncId,
      entityType: entityType,
      data: Map<String, Object?>.from(data),
      updatedAt: updatedAt.toInt().clamp(0, ceiling),
      deviceId: json['deviceId'] is String
          ? (json['deviceId'] as String)
              .substring(0, (json['deviceId'] as String).length.clamp(0, 64))
          : '',
      deleted: json['deleted'] is bool ? json['deleted'] as bool : false,
    );
  }

  String encode() => jsonEncode(toJson());

  factory SyncRecord.decode(String source) =>
      SyncRecord.fromJson(Map<String, Object?>.from(jsonDecode(source) as Map));

  SyncRecord copyWith(
          {int? updatedAt, bool? deleted, Map<String, dynamic>? data}) =>
      SyncRecord(
        syncId: syncId,
        entityType: entityType,
        data: data ?? this.data,
        updatedAt: updatedAt ?? this.updatedAt,
        deviceId: deviceId,
        deleted: deleted ?? this.deleted,
      );
}

/// Son-yazan-kazanır (§3.4): [incoming] yereldeki [localUpdatedAt]'ten
/// yeniyse uygulanır. Eşitse uygulanmaz (deterministik, döngü yok).
bool shouldApplyRemote(
        {required int localUpdatedAt, required SyncRecord incoming}) =>
    incoming.updatedAt > localUpdatedAt;

/// UUID v4 (istemci üretimi, §3.2).
String newSyncId([Random? random]) {
  final rng = random ?? Random.secure();
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int start, int end) => bytes
      .sublist(start, end)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}

/// Tombstone temizleme yaşı (§3.4): 90 gün. Final skor tablosu istisnadır,
/// süresiz saklanır; o alan oturum belgesinde yaşar, tombstone değildir.
const tombstoneRetention = Duration(days: 90);

bool isTombstoneExpired(SyncRecord record, DateTime now) =>
    record.deleted &&
    now.millisecondsSinceEpoch - record.updatedAt >
        tombstoneRetention.inMilliseconds;

/// İlk giriş birleştirme durumu (şartname v2 §3.5).
enum FirstSyncSituation { bothEmpty, localOnly, cloudOnly, bothFull }

/// Kullanıcının ikisi de doluyken seçebileceği yollar (§3.5).
enum FirstSyncChoice { merge, downloadReplace, uploadReplace }

class FirstSyncAssessment {
  const FirstSyncAssessment({
    required this.situation,
    required this.localPlayers,
    required this.localSessions,
    required this.cloudPlayers,
    required this.cloudSessions,
  });

  final FirstSyncSituation situation;
  final int localPlayers;
  final int localSessions;
  final int cloudPlayers;
  final int cloudSessions;
}
