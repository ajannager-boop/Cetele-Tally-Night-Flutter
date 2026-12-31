/// K2 paylaşım/etiketleme modelleri (şartname v2 §5).
///
/// Gizlilik sınırı: [GameTag] kabul öncesi yalnız oyun tipi, sahip
/// adı/avatarı ve tarih taşır; skor/katılımcı/el bilgisi etikette
/// yoktur, `sharedSessions` aynası kabulle açılır (kurallar denetler).
library;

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

  Map<String, Object?> toJson() => {
        'sessionId': sessionId,
        'ownerUid': ownerUid,
        'taggedUid': taggedUid,
        'gameType': gameType,
        'gameName': gameName,
        'ownerName': ownerName,
        'ownerPhotoUrl': ownerPhotoUrl,
        'ownerUsername': ownerUsername,
        'status': status.wire,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'schemaVersion': 1,
      };

  factory GameTag.fromJson(String id, Map<String, Object?> json) => GameTag(
        id: id,
        sessionId: json['sessionId'] as String? ?? '',
        ownerUid: json['ownerUid'] as String? ?? '',
        taggedUid: json['taggedUid'] as String? ?? '',
        gameType: json['gameType'] as String? ?? '',
        gameName: json['gameName'] as String?,
        ownerName: json['ownerName'] as String?,
        ownerPhotoUrl: json['ownerPhotoUrl'] as String?,
        ownerUsername: json['ownerUsername'] as String?,
        status: TagStatus.fromWire(json['status']),
        createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
        updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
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

  Map<String, Object?> toJson() => {
        'name': name,
        'username': username,
        'uid': uid,
        'colorIndex': colorIndex,
        'seatOrder': seatOrder,
        'teamIndex': teamIndex,
        'total': total,
      };

  factory SharedParticipant.fromJson(Map<String, Object?> json) =>
      SharedParticipant(
        name: json['name'] as String? ?? '',
        username: json['username'] as String?,
        uid: json['uid'] as String?,
        colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
        seatOrder: (json['seatOrder'] as num?)?.toInt() ?? 0,
        teamIndex: (json['teamIndex'] as num?)?.toInt(),
        total: (json['total'] as num?)?.toInt() ?? 0,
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

  Map<String, Object?> toJson() => {
        'name': name,
        'username': username,
        'uid': uid,
        'total': total,
        'rank': rank,
        'winner': winner,
      };

  factory FinalScoreEntry.fromJson(Map<String, Object?> json) =>
      FinalScoreEntry(
        name: json['name'] as String? ?? '',
        username: json['username'] as String?,
        uid: json['uid'] as String?,
        total: (json['total'] as num?)?.toInt() ?? 0,
        rank: (json['rank'] as num?)?.toInt() ?? 0,
        winner: json['winner'] as bool? ?? false,
      );
}

/// Sıralı katılımcılardan final skor tablosu (§5.3): eşit toplam aynı
/// sırayı paylaşır; tablo süresiz saklanır.
List<FinalScoreEntry> buildFinalScoreboard(
  List<SharedParticipant> ranked, {
  Set<String> winnerNames = const {},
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
      winner: winnerNames.contains(participant.name),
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
      ownerUid: json['ownerUid'] as String? ?? '',
      ownerName: json['ownerName'] as String?,
      ownerPhotoUrl: json['ownerPhotoUrl'] as String?,
      ownerUsername: json['ownerUsername'] as String?,
      gameType: json['gameType'] as String? ?? '',
      gameName: json['gameName'] as String?,
      status: json['status'] as String? ?? 'ACTIVE',
      participants: [
        for (final raw in (json['participants'] as List? ?? const []))
          SharedParticipant.fromJson(Map<String, Object?>.from(raw as Map)),
      ],
      roundCount: (json['roundCount'] as num?)?.toInt() ?? 0,
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
      finishedAt: (json['finishedAt'] as num?)?.toInt(),
      deleted: json['deleted'] as bool? ?? false,
      finalScoreboard: board is Map
          ? [
              for (final raw in (board['ranking'] as List? ?? const []))
                FinalScoreEntry.fromJson(Map<String, Object?>.from(raw as Map)),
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
        roundIndex: (json['roundIndex'] as num?)?.toInt() ?? 0,
        scores: [
          for (final raw in (json['scores'] as List? ?? const []))
            (
              name: (raw as Map)['name'] as String? ?? '',
              points: (raw['points'] as num?)?.toInt() ?? 0,
            ),
        ],
        penalties: [
          for (final raw in (json['penalties'] as List? ?? const []))
            (
              name: (raw as Map)['name'] as String? ?? '',
              label: raw['label'] as String? ?? '',
              points: (raw['points'] as num?)?.toInt() ?? 0,
            ),
        ],
        createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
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

  Map<String, Object?> toJson() => {
        'blockerUid': blockerUid,
        'blockedUid': blockedUid,
        'blockedName': blockedName,
        'blockedUsername': blockedUsername,
        'createdAt': createdAt,
        'schemaVersion': 1,
      };

  factory BlockRecord.fromJson(Map<String, Object?> json) => BlockRecord(
        blockerUid: json['blockerUid'] as String? ?? '',
        blockedUid: json['blockedUid'] as String? ?? '',
        blockedName: json['blockedName'] as String?,
        blockedUsername: json['blockedUsername'] as String?,
        createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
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
