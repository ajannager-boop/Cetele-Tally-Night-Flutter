/// K2 paylaşım/etiketleme modelleri (şartname v2 §5).
///
/// Gizlilik sınırı: [GameTag] kabul öncesi yalnız oyun tipi, sahip
/// adı/avatarı ve tarih taşır; skor/katılımcı/el bilgisi etikette
/// yoktur, `sharedSessions` aynası kabulle açılır (kurallar denetler).
library;

import '../../core/text_normalize.dart';

/// Firestore'a null alan yazılmaz (kural tip kilidi); okurken bozuk
/// tipli alan varsayılana düşer, belge akışı kilitlemez.
Map<String, Object?> omitNulls(Map<String, Object?> map) => {
      for (final e in map.entries)
        if (e.value != null) e.key: e.value,
    };

String? _str(Object? v) => v is String ? v : null;
int _int(Object? v, [int fallback = 0]) =>
    v is num && v.isFinite ? v.toInt().clamp(-100000000, 100000000) : fallback;

/// Zaman damgası (epoch ms). Skor toplamları için olan [_int] sınırı
/// (10^8) damgayı 2 Ocak 1970'e kırpıyordu; damga ayrı çözülür:
/// saniye cinsinden gelen değer ms'ye çevrilir, ISO metni ve
/// Firestore Timestamp haritası da kabul edilir, üst sınır 2100.
int? _timestampOrNull(Object? v) {
  double? raw;
  var seconds = false;
  if (v is num && v.isFinite) {
    raw = v.toDouble();
  } else if (v is String) {
    raw = num.tryParse(v.trim())?.toDouble();
    if (raw == null) {
      final parsed = DateTime.tryParse(v.trim());
      if (parsed != null) raw = parsed.millisecondsSinceEpoch.toDouble();
    }
  } else if (v is Map) {
    final sec = v['_seconds'] ?? v['seconds'];
    if (sec is num && sec.isFinite) {
      raw = sec.toDouble();
      seconds = true;
    }
  }
  if (raw == null) return null;
  // 10^11 altı pozitif değer ms olsaydı 1973 öncesi olurdu; bu
  // uygulamanın damgaları saniye cinsinden yazılmış demektir.
  var ms = seconds || (raw > 0 && raw < 100000000000) ? raw * 1000 : raw;
  if (ms < 0) ms = 0;
  return ms.toInt().clamp(0, 4102444800000);
}

int _timestamp(Object? v, [int fallback = 0]) =>
    _timestampOrNull(v) ?? fallback;
bool _bool(Object? v, [bool fallback = false]) => v is bool ? v : fallback;
List<Map<String, Object?>> _mapList(Object? v) => [
      if (v is List)
        for (final raw in v)
          if (raw is Map) Map<String, Object?>.from(raw),
    ];

enum TagStatus {
  pending,
  accepted,
  rejected,
  removed;

  String get wire => name;

  static TagStatus fromWire(Object? value) => switch (value) {
        'accepted' => TagStatus.accepted,
        'rejected' => TagStatus.rejected,
        'removed' => TagStatus.removed,
        _ => TagStatus.pending,
      };

  /// Kabul/red yalnız bekleyen etikette; kabul sonrası kaldırma
  /// (ayrılma) mümkündür. Reddedilen/kaldırılan etiket terminaldir:
  /// aynı oyunda tekrar etiketleme yoktur (§5.3).
  bool canTransitionTo(TagStatus next) => switch (this) {
        TagStatus.pending =>
          next == TagStatus.accepted || next == TagStatus.rejected,
        TagStatus.accepted => next == TagStatus.removed,
        TagStatus.rejected || TagStatus.removed => false,
      };
}

/// Deterministik etiket kimliği: aynı oyunda aynı kişiye ikinci etiket
/// belge çakışması + create-only kuralıyla engellenir.
String tagIdFor(String sessionSyncId, String taggedUid) =>
    '${sessionSyncId}_$taggedUid';

String blockIdFor(String blockerUid, String blockedUid) =>
    '${blockerUid}_$blockedUid';

/// Aynı kişiye günde en fazla yeni etiket (§5.3 kötüye kullanım).
const dailyTagLimit = 5;

class GameTag {
  const GameTag({
    required this.id,
    required this.sessionId,
    required this.ownerUid,
    required this.taggedUid,
    required this.gameType,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.ownerName,
    this.ownerPhotoUrl,
    this.ownerUsername,
    this.gameName,
  });

  final String id;
  final String sessionId;
  final String ownerUid;
  final String taggedUid;
  final String gameType;
  final TagStatus status;
  final int createdAt;
  final int updatedAt;
  final String? ownerName;
  final String? ownerPhotoUrl;
  final String? ownerUsername;

  /// Özel oyun adı; standart oyunlarda null (UI oyun tipinden yerelleştirir).
  final String? gameName;

  /// Etiketler listesinde görünür mü? Reddedilen/kaldırılan etiket
  /// listeden düşer; belge silinmez ki aynı oyunda tekrar etiketleme
  /// terminal kuralı (§5.3) ve sahip tarafı durum görünümü korunsun.
  bool get isVisibleInTagList =>
      status == TagStatus.pending || status == TagStatus.accepted;

  Map<String, Object?> toJson() => omitNulls({
        'sessionId': sessionId,
        'ownerUid': ownerUid,
        'taggedUid': taggedUid,
        'gameType': gameType,
        // Kural sınırları (gameName/ownerName <= 80, ownerUsername
        // <= 20, fotoğraf <= 2048): uzun özel oyun/Google adı etiketi
        // permission-denied ile düşürmesin (12. tur).
        'gameName': clampText(gameName, 80),
        'ownerName': clampText(ownerName, 80),
        'ownerPhotoUrl': clampPhotoUrl(ownerPhotoUrl),
        'ownerUsername': clampText(ownerUsername, 20),
        'status': status.wire,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'schemaVersion': 1,
      });

  factory GameTag.fromJson(String id, Map<String, Object?> json) => GameTag(
        id: id,
        sessionId: _str(json['sessionId']) ?? '',
        ownerUid: _str(json['ownerUid']) ?? '',
        taggedUid: _str(json['taggedUid']) ?? '',
        gameType: _str(json['gameType']) ?? '',
        gameName: _str(json['gameName']),
        ownerName: _str(json['ownerName']),
        ownerPhotoUrl: _str(json['ownerPhotoUrl']),
        ownerUsername: _str(json['ownerUsername']),
        status: TagStatus.fromWire(json['status']),
        createdAt: _timestamp(json['createdAt']),
        updatedAt: _timestamp(json['updatedAt']),
      );

  GameTag copyWith({TagStatus? status, int? updatedAt}) => GameTag(
        id: id,
        sessionId: sessionId,
        ownerUid: ownerUid,
        taggedUid: taggedUid,
        gameType: gameType,
        gameName: gameName,
        ownerName: ownerName,
        ownerPhotoUrl: ownerPhotoUrl,
        ownerUsername: ownerUsername,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

class SharedParticipant {
  const SharedParticipant({
    required this.name,
    required this.colorIndex,
    required this.seatOrder,
    required this.total,
    this.username,
    this.uid,
    this.teamIndex,
  });

  final String name;
  final String? username;
  final String? uid;
  final int colorIndex;
  final int seatOrder;
  final int? teamIndex;
  final int total;

  Map<String, Object?> toJson() => omitNulls({
        'name': name,
        'username': username,
        'uid': uid,
        'colorIndex': colorIndex,
        'seatOrder': seatOrder,
        'teamIndex': teamIndex,
        'total': total,
      });

  factory SharedParticipant.fromJson(Map<String, Object?> json) =>
      SharedParticipant(
        name: _str(json['name']) ?? '',
        username: _str(json['username']),
        uid: _str(json['uid']),
        colorIndex: _int(json['colorIndex']),
        seatOrder: _int(json['seatOrder']),
        teamIndex: json['teamIndex'] is num ? _int(json['teamIndex']) : null,
        total: _int(json['total']),
      );
}

class FinalScoreEntry {
  const FinalScoreEntry({
    required this.name,
    required this.total,
    required this.rank,
    this.username,
    this.uid,
    this.winner = false,
  });

  final String name;
  final String? username;
  final String? uid;
  final int total;
  final int rank;
  final bool winner;

  Map<String, Object?> toJson() => omitNulls({
        'name': name,
        'username': username,
        'uid': uid,
        'total': total,
        'rank': rank,
        'winner': winner,
      });

  factory FinalScoreEntry.fromJson(Map<String, Object?> json) =>
      FinalScoreEntry(
        name: _str(json['name']) ?? '',
        username: _str(json['username']),
        uid: _str(json['uid']),
        total: _int(json['total']),
        rank: _int(json['rank']),
        winner: _bool(json['winner']),
      );
}

/// Sıralı katılımcılardan final skor tablosu (§5.3): eşit toplam aynı
/// sırayı paylaşır; tablo süresiz saklanır.
List<FinalScoreEntry> buildFinalScoreboard(
  List<SharedParticipant> ranked, {
  Set<String> winnerNames = const {},
  Set<int> winnerSeatOrders = const {},
  Set<String> winnerUids = const {},
}) {
  final entries = <FinalScoreEntry>[];
  for (var i = 0; i < ranked.length; i++) {
    final participant = ranked[i];
    final rank = i > 0 && ranked[i - 1].total == participant.total
        ? entries[i - 1].rank
        : i + 1;
    entries.add(FinalScoreEntry(
      name: participant.name,
      username: participant.username,
      uid: participant.uid,
      total: participant.total,
      rank: rank,
      winner: winnerSeatOrders.contains(participant.seatOrder) ||
          (participant.uid != null && winnerUids.contains(participant.uid)) ||
          (winnerSeatOrders.isEmpty &&
              winnerUids.isEmpty &&
              winnerNames.contains(participant.name)),
    ));
  }
  return entries;
}

class SharedSessionView {
  const SharedSessionView({
    required this.id,
    required this.ownerUid,
    required this.gameType,
    required this.status,
    required this.participants,
    required this.roundCount,
    required this.createdAt,
    required this.updatedAt,
    this.ownerName,
    this.ownerPhotoUrl,
    this.ownerUsername,
    this.gameName,
    this.finishedAt,
    this.deleted = false,
    this.finalScoreboard,
  });

  final String id;
  final String ownerUid;
  final String? ownerName;
  final String? ownerPhotoUrl;
  final String? ownerUsername;
  final String gameType;
  final String? gameName;

  /// ACTIVE / FINISHED (yerel oturum durumuyla aynı sözlük).
  final String status;
  final List<SharedParticipant> participants;
  final int roundCount;
  final int createdAt;
  final int updatedAt;
  final int? finishedAt;

  /// Paylaşım geri alındı: ayna tombstone, skorlar belgeden silinmiştir.
  final bool deleted;
  final List<FinalScoreEntry>? finalScoreboard;

  bool get isFinished => status == 'FINISHED';

  /// Ana ekrandaki "Katıldığım oyunlar" yalnız devam eden oyunları
  /// gösterir; durumu henüz bilinmeyen/bitmiş/geri alınmış oyunlar
  /// orada yer almaz.
  bool get isActiveJoinedGame => !deleted && !isFinished;

  /// Biten oyun Etiketler ekranında final tablosuyla süresiz kalır.
  bool get isFinishedJoinedGame => !deleted && isFinished;

  factory SharedSessionView.fromJson(String id, Map<String, Object?> json) {
    final board = json['finalScoreboard'];
    return SharedSessionView(
      id: id,
      ownerUid: _str(json['ownerUid']) ?? '',
      ownerName: _str(json['ownerName']),
      ownerPhotoUrl: _str(json['ownerPhotoUrl']),
      ownerUsername: _str(json['ownerUsername']),
      gameType: _str(json['gameType']) ?? '',
      gameName: _str(json['gameName']),
      status: _str(json['status']) ?? 'ACTIVE',
      participants: [
        for (final raw in _mapList(json['participants']))
          SharedParticipant.fromJson(raw),
      ],
      roundCount: _int(json['roundCount']),
      createdAt: _timestamp(json['createdAt']),
      updatedAt: _timestamp(json['updatedAt']),
      finishedAt: _timestampOrNull(json['finishedAt']),
      deleted: _bool(json['deleted']),
      finalScoreboard: board is Map
          ? [
              for (final raw in _mapList(board['ranking']))
                FinalScoreEntry.fromJson(raw),
            ]
          : null,
    );
  }
}

class SharedRoundView {
  const SharedRoundView({
    required this.id,
    required this.roundIndex,
    required this.scores,
    required this.penalties,
    required this.createdAt,
  });

  final String id;
  final int roundIndex;
  final List<({String name, int points})> scores;
  final List<({String name, String label, int points})> penalties;
  final int createdAt;

  factory SharedRoundView.fromJson(String id, Map<String, Object?> json) =>
      SharedRoundView(
        id: id,
        roundIndex: _int(json['roundIndex']),
        scores: [
          for (final raw in _mapList(json['scores']))
            (name: _str(raw['name']) ?? '', points: _int(raw['points'])),
        ],
        penalties: [
          for (final raw in _mapList(json['penalties']))
            (
              name: _str(raw['name']) ?? '',
              label: _str(raw['label']) ?? '',
              points: _int(raw['points']),
            ),
        ],
        createdAt: _timestamp(json['createdAt']),
      );
}

class BlockRecord {
  const BlockRecord({
    required this.blockerUid,
    required this.blockedUid,
    required this.createdAt,
    this.blockedName,
    this.blockedUsername,
  });

  final String blockerUid;
  final String blockedUid;
  final int createdAt;
  final String? blockedName;
  final String? blockedUsername;

  Map<String, Object?> toJson() => omitNulls({
        'blockerUid': blockerUid,
        'blockedUid': blockedUid,
        // Oyuncu tam adı yedekte 80+80 olabilir; kural blockedName
        // <= 80, blockedUsername <= 20 (12. tur).
        'blockedName': clampText(blockedName, 80),
        'blockedUsername': clampText(blockedUsername, 20),
        'createdAt': createdAt,
        'schemaVersion': 1,
      });

  factory BlockRecord.fromJson(Map<String, Object?> json) => BlockRecord(
        blockerUid: _str(json['blockerUid']) ?? '',
        blockedUid: _str(json['blockedUid']) ?? '',
        blockedName: _str(json['blockedName']),
        blockedUsername: _str(json['blockedUsername']),
        createdAt: _timestamp(json['createdAt']),
      );
}

/// Etiket oluşturma kararı (§5.3 kötüye kullanım sınırları).
enum TagBlockReason {
  none,
  self,
  alreadyTagged,
  blockedByTarget,
  blockedTarget,
  taggingClosed,
  dailyLimit,
}

TagBlockReason evaluateTag({
  required String ownerUid,
  required String taggedUid,
  required bool alreadyTagged,
  required bool blockedByTarget,
  required bool blockedTarget,
  required bool targetTaggable,
  required int tagsSentTodayToTarget,
}) {
  if (ownerUid == taggedUid) return TagBlockReason.self;
  if (alreadyTagged) return TagBlockReason.alreadyTagged;
  if (blockedByTarget) return TagBlockReason.blockedByTarget;
  if (blockedTarget) return TagBlockReason.blockedTarget;
  if (!targetTaggable) return TagBlockReason.taggingClosed;
  if (tagsSentTodayToTarget >= dailyTagLimit) {
    return TagBlockReason.dailyLimit;
  }
  return TagBlockReason.none;
}

/// Bugün (yerel gün) aynı kişiye gönderilen etiket sayısı.
int countTagsToday(List<GameTag> tags, DateTime now) {
  final start = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
  return tags.where((t) => t.createdAt >= start).length;
}
