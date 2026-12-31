import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' show Value;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/db/app_database.dart';
import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/settings/settings.dart';
import '../../core/sync/sync_engine.dart';
import '../../core/sync/sync_models.dart';
import '../../core/sync/sync_service.dart';
import '../../core/text_normalize.dart';
import '../account/account_service.dart';
import '../account/profile_service.dart';
import 'sharing_models.dart';

/// Paylaşım bulutu geçidi. Testlerde sahte uygulanır; üretimde Firestore.
/// Ayna/el yazmaları senkron kuyruğundan gider (SyncGateway), burası
/// etiket/engel okuma-yazma ve izleyici dinleyicileridir.
abstract interface class SharingGateway {
  Future<GameTag?> getTag(String tagId);
  Future<void> createTag(GameTag tag);
  Future<void> updateTagStatus(String tagId, TagStatus status, int updatedAt);
  Stream<List<GameTag>> watchTagsForTagged(String uid);
  Stream<List<GameTag>> watchTagsForSession(String sessionId, String ownerUid);
  Future<List<GameTag>> tagsFromTo(String ownerUid, String taggedUid);
  Future<bool> isBlocked(String blockerUid, String blockedUid);
  Future<void> setBlocked(BlockRecord record, {required bool blocked});
  Stream<List<BlockRecord>> watchBlocks(String uid);
  Stream<SharedSessionView?> watchSharedSession(String sessionId);
  Stream<List<SharedRoundView>> watchSharedRounds(String sessionId);

  /// Hedefin "etiketlenmeyi kapat" ayarı; profil yoksa null.
  Future<bool?> profileTaggable(String uid);
}

class FirestoreSharingGateway implements SharingGateway {
  FirestoreSharingGateway([FirebaseFirestore? firestore])
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  // Tembel: kurulum Firebase başlatılmadan da güvenli (test/erken açılış).
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  @override
  Future<GameTag?> getTag(String tagId) async {
    final snap = await _db.collection('tags').doc(tagId).get();
    final data = snap.data();
    return data == null ? null : GameTag.fromJson(snap.id, data);
  }

  @override
  Future<void> createTag(GameTag tag) =>
      _db.collection('tags').doc(tag.id).set(tag.toJson());

  @override
  Future<void> updateTagStatus(String tagId, TagStatus status, int updatedAt) =>
      _db.collection('tags').doc(tagId).update({
        'status': status.wire,
        'updatedAt': updatedAt,
      });

  @override
  Stream<List<GameTag>> watchTagsForTagged(String uid) => _db
      .collection('tags')
      .where('taggedUid', isEqualTo: uid)
      .snapshots()
      .map((snap) => [
            for (final doc in snap.docs) GameTag.fromJson(doc.id, doc.data()),
          ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Stream<List<GameTag>> watchTagsForSession(
          String sessionId, String ownerUid) =>
      _db
          .collection('tags')
          .where('sessionId', isEqualTo: sessionId)
          .where('ownerUid', isEqualTo: ownerUid)
          .snapshots()
          .map((snap) => [
                for (final doc in snap.docs)
                  GameTag.fromJson(doc.id, doc.data()),
              ]);

  @override
  Future<List<GameTag>> tagsFromTo(String ownerUid, String taggedUid) async {
    final snap = await _db
        .collection('tags')
        .where('ownerUid', isEqualTo: ownerUid)
        .where('taggedUid', isEqualTo: taggedUid)
        .get();
    return [for (final doc in snap.docs) GameTag.fromJson(doc.id, doc.data())];
  }

  @override
  Future<bool> isBlocked(String blockerUid, String blockedUid) async {
    final snap = await _db
        .collection('blocks')
        .doc(blockIdFor(blockerUid, blockedUid))
        .get();
    return snap.exists;
  }

  @override
  Future<void> setBlocked(BlockRecord record, {required bool blocked}) {
    final doc = _db
        .collection('blocks')
        .doc(blockIdFor(record.blockerUid, record.blockedUid));
    return blocked ? doc.set(record.toJson()) : doc.delete();
  }

  @override
  Stream<List<BlockRecord>> watchBlocks(String uid) => _db
      .collection('blocks')
      .where('blockerUid', isEqualTo: uid)
      .snapshots()
      .map((snap) => [
            for (final doc in snap.docs) BlockRecord.fromJson(doc.data()),
          ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Stream<SharedSessionView?> watchSharedSession(String sessionId) =>
      _db.collection('sharedSessions').doc(sessionId).snapshots().map((snap) {
        final data = snap.data();
        return data == null ? null : SharedSessionView.fromJson(snap.id, data);
      });

  @override
  Stream<List<SharedRoundView>> watchSharedRounds(String sessionId) => _db
      .collection('sharedSessions')
      .doc(sessionId)
      .collection('rounds')
      .snapshots()
      .map((snap) => [
            for (final doc in snap.docs)
              if (doc.data()['deleted'] != true)
                SharedRoundView.fromJson(doc.id, doc.data()),
          ]..sort((a, b) => a.roundIndex.compareTo(b.roundIndex)));

  @override
  Future<bool?> profileTaggable(String uid) async {
    try {
      final snap = await _db.collection('users').doc(uid).get();
      final data = snap.data();
      if (data == null) return null;
      return data['taggable'] is bool ? data['taggable'] as bool : true;
    } on FirebaseException catch (e) {
      // searchable=false profil kapalı: bilinmiyor sayılır.
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }
}

/// Paylaşım servisi (§5): sahip aynayı senkron kuyruğu üzerinden yazar,
/// bağlı oyuncuları etiketler, geri almada tombstone gönderir.
/// Hesapsız/çıkış yapmış sahipte paylaşım duraklatılır (§5.4); skor
/// girişi yalnız sahiptedir, izleyici yazması kurallarca reddedilir.
class SharingService {
  SharingService({
    required AppDatabase db,
    required SyncEngine engine,
    required SharingGateway gateway,
    required ProfileService profileService,
    required SharedPreferences prefs,
    required AccountUser? Function() currentUser,
    DateTime Function()? now,
  })  : _db = db,
        _engine = engine,
        _gateway = gateway,
        _profileService = profileService,
        _prefs = prefs,
        _currentUser = currentUser,
        _now = now ?? DateTime.now;

  final AppDatabase _db;
  final SyncEngine _engine;
  final SharingGateway _gateway;
  final ProfileService _profileService;
  final SharedPreferences _prefs;
  final AccountUser? Function() _currentUser;
  final DateTime Function() _now;

  final Set<int> _refreshing = {};
  final Set<int> _dirtyWhileRefreshing = {};

  SharingGateway get gateway => _gateway;

  int _nowMs() => _now().millisecondsSinceEpoch;

  String _mirrorSentKey(String syncId) => 'shared_mirror_sent_$syncId';
  String _roundIdsKey(String syncId) => 'shared_round_ids_$syncId';
  String _summaryKey(String syncId) => 'shared_summary_$syncId';

  /// SessionRepository kancası: hata yutulur, oyun akışı kilitlenmez.
  void handleSessionChanged(
    int sessionId, {
    bool deleted = false,
    bool sharingEnabled = false,
    String? sharedOwnerUid,
  }) {
    () async {
      try {
        if (deleted) {
          if (sharingEnabled && sharedOwnerUid != null) {
            await withdrawDeleted(sessionId, sharedOwnerUid);
          }
        } else {
          await refreshSession(sessionId);
        }
      } catch (e) {
        debugPrint('Çetele paylaşım hatası: $e');
      }
    }();
  }

  Future<String?> sessionSyncId(int sessionId) =>
      _engine.syncIdOf(SyncEntity.session, sessionId);

  /// Oturumun aynasını + ellerini kuyruğa yazar, göndermeyi dener ve
  /// bağlı oyuncuları etiketler. Paylaşım kapalıysa tombstone gönderir.
  Future<void> refreshSession(int sessionId) async {
    if (_refreshing.contains(sessionId)) {
      _dirtyWhileRefreshing.add(sessionId);
      return;
    }
    _refreshing.add(sessionId);
    try {
      do {
        _dirtyWhileRefreshing.remove(sessionId);
        await _refreshOnce(sessionId);
      } while (_dirtyWhileRefreshing.contains(sessionId));
    } finally {
      _refreshing.remove(sessionId);
    }
  }

  Future<void> _refreshOnce(int sessionId) async {
    final repo = SessionRepository(_db);
    final snap = await repo.loadSnapshot(sessionId);
    if (snap == null) return;
    final session = snap.session;
    final user = _currentUser();
    // Hesapsız/çıkış: paylaşım duraklatılır, yerel oyun sürer (§5.4).
    if (user == null) return;
    if (session.sharedOwnerUid != null && session.sharedOwnerUid != user.uid) {
      return; // Başka hesabın oyunu; ayna yalnız sahibince yazılır.
    }

    final syncId = await _engine.ensureSyncId(SyncEntity.session, sessionId);
    if (!session.sharingEnabled) {
      // İşaret bu cihaza özgüdür; oyun başka cihazda paylaşıldıysa
      // işaret yoktur ama ayna canlıdır. Tombstone koşulsuz gönderilir
      // (ayna yoksa zararsız, idempotent).
      await _enqueueTombstone(syncId, user.uid, snap: snap);
      if (await _flush(user.uid)) {
        await _prefs.setBool(_mirrorSentKey(syncId), false);
      }
      return;
    }

    if (session.sharedOwnerUid == null) {
      await (_db.update(_db.gameSessions)..where((s) => s.id.equals(sessionId)))
          .write(GameSessionsCompanion(sharedOwnerUid: Value(user.uid)));
    }

    final profile = await _profileService.loadProfile(user.uid);
    final ownerName = profile?.displayLabel ?? user.displayName;
    final records = <SyncRecord>[];
    records.add(SyncRecord(
      syncId: syncId,
      entityType: SyncEntity.sharedSession,
      updatedAt: _nowMs(),
      deviceId: _engine.deviceId,
      data: _mirrorDoc(snap, user, ownerName, profile?.username),
    ));

    // Eller alt koleksiyonda (§5.1); yalnız skorlu eller aynalanır,
    // geri alınan el tombstone ile düşer.
    final currentRoundIds = <String>{};
    for (final round in snap.scoredRounds) {
      final roundSyncId =
          await _engine.ensureSyncId(SyncEntity.round, round.id);
      currentRoundIds.add(roundSyncId);
      records.add(SyncRecord(
        syncId: roundSyncId,
        entityType: SyncEntity.sharedRound,
        updatedAt: _nowMs(),
        deviceId: _engine.deviceId,
        data: _roundDoc(snap, round, syncId, user.uid),
      ));
    }
    final previousRoundIds =
        (_prefs.getStringList(_roundIdsKey(syncId)) ?? const []).toSet();
    for (final staleId in previousRoundIds.difference(currentRoundIds)) {
      records.add(SyncRecord(
        syncId: staleId,
        entityType: SyncEntity.sharedRound,
        updatedAt: _nowMs(),
        deviceId: _engine.deviceId,
        deleted: true,
        data: {
          'sessionId': syncId,
          'sessionSyncId': syncId,
          'ownerUid': user.uid,
          'roundIndex': 0,
          'scores': const [],
          'penalties': const [],
          'createdAt': _nowMs(),
          'updatedAt': _nowMs(),
          'deleted': true,
          'schemaVersion': 1,
          'deviceId': _engine.deviceId,
        },
      ));
    }

    await _engine.enqueue(records, ownerUid: user.uid);
    final flushed = await _flush(user.uid);
    if (flushed) {
      // Prefs işaretleri yalnız gönderim başarısından sonra yazılır;
      // çevrimdışı kuyruk "gönderildi" sayılmaz.
      await _prefs.setBool(_mirrorSentKey(syncId), true);
      await _prefs.setStringList(
          _roundIdsKey(syncId), currentRoundIds.toList());
      await _prefs.setString(
        _summaryKey(syncId),
        jsonEncode({
          'gameType': session.gameType,
          'gameName': snap.config['name'],
          'ownerName': ownerName,
          'ownerUsername': profile?.username,
          'createdAt': session.createdAt,
        }),
      );
    }
    await _ensureTags(snap, syncId, user, ownerName, profile);
  }

  Map<String, Object?> _mirrorDoc(
    SessionSnapshot snap,
    AccountUser user,
    String? ownerName,
    String? ownerUsername,
  ) {
    final session = snap.session;
    final totals = snap.scoredTotalsByPlayerId;
    final participants = [
      for (var i = 0; i < snap.playersSeatOrder.length; i++)
        SharedParticipant(
          name: snap.playersSeatOrder[i].fullName,
          username: snap.playersSeatOrder[i].linkedUsername,
          uid: snap.playersSeatOrder[i].linkedUid,
          colorIndex: snap.playersSeatOrder[i].colorIndex,
          seatOrder: i,
          total: totals[snap.playersSeatOrder[i].id] ?? 0,
        ),
    ];
    Map<String, Object?>? finalScoreboard;
    if (session.status == 'FINISHED') {
      final type = GameType.fromStorageKey(session.gameType);
      final ids = snap.playersSeatOrder.map((p) => p.id).toList();
      final rankedIds = type == null
          ? ([...ids]
            ..sort((a, b) => (totals[b] ?? 0).compareTo(totals[a] ?? 0)))
          : GameDefinitions.ranking(type, snap.config, ids, totals);
      final winnerIds = type == null
          ? <int>{}
          : GameDefinitions.winners(type, snap.config, ids, totals);
      final byId = {for (final p in snap.playersSeatOrder) p.id: p};
      final ranked = [
        for (final id in rankedIds)
          participants.firstWhere((p) =>
              p.name == byId[id]?.fullName &&
              p.seatOrder == snap.playersSeatOrder.indexOf(byId[id]!)),
      ];
      // Kazanan koltuk/uid ile işaretlenir; aynı adlı iki oyuncu karışmaz.
      final entries = buildFinalScoreboard(
        ranked,
        winnerSeatOrders: {
          for (final id in winnerIds)
            snap.playersSeatOrder.indexWhere((p) => p.id == id),
        },
        winnerUids: {
          for (final id in winnerIds)
            if (byId[id]?.linkedUid != null) byId[id]!.linkedUid!,
        },
      );
      finalScoreboard = {
        'finishedAt': session.finishedAt ?? _nowMs(),
        'ranking': [for (final e in entries) e.toJson()],
      };
    }
    return {
      'ownerUid': user.uid,
      // Kural sınırları: uzun ad/fotoğraf aynayı düşürmesin (12. tur).
      'ownerName': clampText(ownerName, 80),
      'ownerPhotoUrl': clampPhotoUrl(user.photoUrl),
      'ownerUsername': clampText(ownerUsername, 20),
      'gameType': session.gameType,
      'gameName': clampText(snap.config['name'], 80),
      'status': session.status,
      'participants': [for (final p in participants) p.toJson()],
      'participantUids': [
        for (final p in participants)
          if (p.uid != null) p.uid,
      ],
      'roundCount': snap.scoredRoundCount,
      'createdAt': session.createdAt,
      'updatedAt': _nowMs(),
      'finishedAt': session.finishedAt,
      'deleted': false,
      'finalScoreboard': finalScoreboard,
      'deviceId': _engine.deviceId,
      'schemaVersion': 1,
    };
  }

  Map<String, Object?> _roundDoc(
    SessionSnapshot snap,
    SessionRoundSnapshot round,
    String sessionSyncId,
    String ownerUid,
  ) {
    final nameOf = {
      for (final p in snap.playersSeatOrder) p.id: p.fullName,
    };
    final seatPlayer = {
      for (final e in snap.sessionPlayerIdByPlayerId.entries) e.value: e.key,
    };
    return {
      'sessionId': sessionSyncId,
      'sessionSyncId': sessionSyncId,
      'ownerUid': ownerUid,
      'roundIndex': round.roundIndex,
      'scores': [
        for (final p in snap.playersSeatOrder)
          if (round.scoresByPlayerId.containsKey(p.id))
            {'name': p.fullName, 'points': round.scoresByPlayerId[p.id]},
      ],
      'penalties': [
        for (final penalty in round.penalties)
          {
            'name': nameOf[seatPlayer[penalty.sessionPlayerId]] ?? '',
            'label': penalty.label,
            'points': penalty.points,
          },
      ],
      'createdAt': _nowMs(),
      'updatedAt': _nowMs(),
      'deleted': false,
      'schemaVersion': 1,
      'deviceId': _engine.deviceId,
    };
  }

  /// Bağlı oyuncuları etiketler (§5.3). Yalnız bağlı oyuncu etiketlenir;
  /// engel/etiketlenmeyi kapatma/günlük sınır atlanır, aynı oyunda
  /// var olan etiket (reddedilmiş olsa bile) tekrar gönderilmez.
  Future<void> _ensureTags(
    SessionSnapshot snap,
    String syncId,
    AccountUser user,
    String? ownerName,
    UserProfile? profile,
  ) async {
    for (final player in snap.playersSeatOrder) {
      final taggedUid = player.linkedUid;
      if (taggedUid == null || taggedUid == user.uid) continue;
      final tagId = tagIdFor(syncId, taggedUid);
      try {
        final existing = await _gateway.getTag(tagId);
        final reason = evaluateTag(
          ownerUid: user.uid,
          taggedUid: taggedUid,
          alreadyTagged: existing != null,
          blockedByTarget:
              existing == null && await _gateway.isBlocked(taggedUid, user.uid),
          blockedTarget:
              existing == null && await _gateway.isBlocked(user.uid, taggedUid),
          // Bilinmiyorsa (searchable=false profil kapalı) deneme yapılır;
          // taggable kuralı sunucuda kesin denetler.
          targetTaggable: existing != null ||
              (await _gateway.profileTaggable(taggedUid) ?? true),
          tagsSentTodayToTarget: existing == null
              ? countTagsToday(
                  await _gateway.tagsFromTo(user.uid, taggedUid), _now())
              : 0,
        );
        if (reason != TagBlockReason.none) continue;
        final tag = GameTag(
          id: tagId,
          sessionId: syncId,
          ownerUid: user.uid,
          taggedUid: taggedUid,
          gameType: snap.session.gameType,
          gameName: snap.config['name'],
          ownerName: ownerName,
          ownerPhotoUrl: user.photoUrl,
          ownerUsername: profile?.username,
          status: TagStatus.pending,
          createdAt: _nowMs(),
          updatedAt: _nowMs(),
        );
        try {
          await _gateway.createTag(tag);
        } catch (e) {
          // Kalıcı ret (engel/taggable kapalı) kuyruğa atılmaz.
          if ('$e'.contains('permission-denied')) continue;
          // Çevrimdışı: etiket senkron kuyruğuna girer, bağlantıda gider.
          await _engine.enqueue([
            SyncRecord(
              syncId: tagId,
              entityType: SyncEntity.tag,
              updatedAt: _nowMs(),
              deviceId: _engine.deviceId,
              data: tag.toJson(),
            ),
          ], ownerUid: user.uid);
          await _flush(user.uid);
        }
      } catch (e) {
        debugPrint('Çetele etiket hatası: $e');
      }
    }
  }

  Future<void> _enqueueTombstone(
    String syncId,
    String ownerUid, {
    SessionSnapshot? snap,
  }) async {
    Map<String, Object?> summary = const {};
    final raw = _prefs.getString(_summaryKey(syncId));
    if (raw != null) {
      try {
        summary = Map<String, Object?>.from(jsonDecode(raw) as Map);
      } catch (_) {}
    }
    final now = _nowMs();
    await _engine.enqueue([
      SyncRecord(
        syncId: syncId,
        entityType: SyncEntity.sharedSession,
        updatedAt: now,
        deviceId: _engine.deviceId,
        deleted: true,
        data: {
          'ownerUid': ownerUid,
          'ownerName': clampText(summary['ownerName'] as String?, 80),
          'ownerPhotoUrl': null,
          'ownerUsername': clampText(summary['ownerUsername'] as String?, 20),
          'gameType': snap?.session.gameType ?? summary['gameType'] ?? '',
          'gameName': clampText(
              snap?.config['name'] ?? summary['gameName'] as String?, 80),
          'status': snap?.session.status ?? 'ACTIVE',
          // Geri almada skorlar aynadan silinir; izleyici yalnız
          // "paylaşım sona erdi" görür (§5.3).
          'participants': const [],
          'participantUids': const [],
          'roundCount': 0,
          'createdAt': snap?.session.createdAt ??
              (summary['createdAt'] as num?)?.toInt() ??
              now,
          'updatedAt': now,
          'finishedAt': snap?.session.finishedAt,
          'deleted': true,
          'finalScoreboard': null,
          'deviceId': _engine.deviceId,
          'schemaVersion': 1,
        },
      ),
    ], ownerUid: ownerUid);
    // mirrorSent işareti çağıran tarafta flush başarısıyla temizlenir.
  }

  /// Silinen oturumun aynasını tombstone yapar.
  Future<void> withdrawDeleted(int sessionId, String ownerUid) async {
    final user = _currentUser();
    if (user == null || user.uid != ownerUid) return;
    final syncId = await sessionSyncId(sessionId);
    if (syncId == null) return;
    // Koşulsuz: ayna başka cihazdan gönderilmiş olabilir.
    await _enqueueTombstone(syncId, ownerUid);
    if (await _flush(ownerUid)) {
      await _prefs.setBool(_mirrorSentKey(syncId), false);
    }
  }

  /// Yedek import öncesi: paylaşılan tüm oyunların aynasını geri al
  /// (import senkron kimliğini koparır, eski ayna yetim kalmasın).
  Future<void> withdrawAllSharing() async {
    final sessions = await (_db.select(_db.gameSessions)
          ..where((s) => s.sharingEnabled.equals(true)))
        .get();
    for (final session in sessions) {
      final owner = session.sharedOwnerUid;
      if (owner == null) continue;
      try {
        await withdrawDeleted(session.id, owner);
      } catch (e) {
        debugPrint('Çetele ayna geri alma hatası: $e');
      }
    }
  }

  Future<bool> _flush(String uid) async {
    try {
      await _engine.flushOutbox(uid);
      return true;
    } catch (e) {
      // Çevrimdışı: kayıtlar kuyrukta kalır, senkronla gider (§3.6).
      debugPrint('Çetele paylaşım kuyruğu bekliyor: $e');
      return false;
    }
  }

  /// Giriş sonrası paylaşımı açık tüm oyunları tazeler (duraklatılmış
  /// paylaşım kaldığı yerden sürer, §5.4).
  Future<void> refreshAllSharing() async {
    final sessions = await (_db.select(_db.gameSessions)
          ..where((s) => s.sharingEnabled.equals(true)))
        .get();
    for (final session in sessions) {
      try {
        await refreshSession(session.id);
      } catch (e) {
        debugPrint('Çetele paylaşım tazeleme hatası: $e');
      }
    }
  }

  Future<void> respondToTag(GameTag tag, TagStatus status) async {
    if (!tag.status.canTransitionTo(status)) return;
    // Kural updatedAt >= etiketin damgası ister; sahip cihazı saati
    // ileriyse kabul/red permission-denied olurdu (12. tur). Etiket
    // damgası oluşturulurken sunucu+5dk sınırından geçtiği için
    // max() üst sınırı da aşmaz.
    final now = _nowMs();
    await _gateway.updateTagStatus(
        tag.id, status, now > tag.updatedAt ? now : tag.updatedAt);
  }

  Future<void> setBlocked({
    required String blockedUid,
    required bool blocked,
    String? blockedName,
    String? blockedUsername,
  }) async {
    final user = _currentUser();
    if (user == null || user.uid == blockedUid) return;
    await _gateway.setBlocked(
      BlockRecord(
        blockerUid: user.uid,
        blockedUid: blockedUid,
        blockedName: blockedName,
        blockedUsername: blockedUsername,
        createdAt: _nowMs(),
      ),
      blocked: blocked,
    );
  }

  /// Sahip tarafı etiket durumları (oyuncu satırında görünür, §5.3).
  Stream<List<GameTag>> watchOwnerTags(int sessionId) async* {
    final user = _currentUser();
    if (user == null) {
      yield const [];
      return;
    }
    // İlk paylaşımda syncId tazelemeyle oluşur; kısa süre bekleyip
    // akışı bağla ki durum satırı "gönderilemedi"de takılmasın.
    String? syncId;
    for (var attempt = 0; attempt < 15 && syncId == null; attempt++) {
      syncId = await sessionSyncId(sessionId);
      if (syncId == null) {
        yield const [];
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
    if (syncId == null) return;
    yield* _gateway.watchTagsForSession(syncId, user.uid);
  }
}

AccountUser? _firebaseCurrentUser() {
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return AccountUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  } catch (_) {
    return null; // Firebase hazır değil / test ortamı.
  }
}

final sharingGatewayProvider =
    Provider<SharingGateway>((ref) => FirestoreSharingGateway());

final sharingServiceProvider = Provider<SharingService>((ref) {
  return SharingService(
    db: ref.watch(appDatabaseProvider),
    engine: ref.watch(syncEngineProvider),
    gateway: ref.watch(sharingGatewayProvider),
    profileService: ref.watch(profileServiceProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    currentUser: _firebaseCurrentUser,
  );
});

/// Bana gelen etiketler (rozet + liste); hesapsızda boş.
final myTagsProvider = StreamProvider<List<GameTag>>((ref) {
  final user = ref.watch(accountUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(sharingGatewayProvider).watchTagsForTagged(user.uid);
});

final pendingTagCountProvider = Provider<int>((ref) {
  final tags = ref.watch(myTagsProvider).value ?? const [];
  return tags.where((t) => t.status == TagStatus.pending).length;
});

/// Katıldığım oyunlar: kabul edilmiş etiketler (§5.2).
final joinedTagsProvider = Provider<List<GameTag>>((ref) {
  final tags = ref.watch(myTagsProvider).value ?? const [];
  return tags.where((t) => t.status == TagStatus.accepted).toList();
});

final sharedSessionProvider =
    StreamProvider.family<SharedSessionView?, String>((ref, sessionId) {
  return ref.watch(sharingGatewayProvider).watchSharedSession(sessionId);
});

/// Ana ekran için yalnız aktif katıldığım oyunlar. Paylaşılan oyun
/// durumu yüklenene kadar kart gösterilmez; böylece bitmiş oyunlar
/// ana ekranda bir anlığına da görünmez.
final activeJoinedTagsProvider = Provider<List<GameTag>>((ref) {
  return [
    for (final tag in ref.watch(joinedTagsProvider))
      if (ref
              .watch(sharedSessionProvider(tag.sessionId))
              .value
              ?.isActiveJoinedGame ==
          true)
        tag,
  ];
});

/// Etiketler ekranında ayrı bölümde, final tablosuyla saklanan
/// bitmiş katıldığım oyunlar.
final finishedJoinedTagsProvider = Provider<List<GameTag>>((ref) {
  return [
    for (final tag in ref.watch(joinedTagsProvider))
      if (ref
              .watch(sharedSessionProvider(tag.sessionId))
              .value
              ?.isFinishedJoinedGame ==
          true)
        tag,
  ];
});

final sharedRoundsProvider =
    StreamProvider.family<List<SharedRoundView>, String>((ref, sessionId) {
  return ref.watch(sharingGatewayProvider).watchSharedRounds(sessionId);
});

final myBlocksProvider = StreamProvider<List<BlockRecord>>((ref) {
  final user = ref.watch(accountUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(sharingGatewayProvider).watchBlocks(user.uid);
});

final ownerTagsProvider =
    StreamProvider.family<List<GameTag>, int>((ref, sessionId) {
  // Hesap durumu değişince yeniden kurulur.
  ref.watch(accountUserProvider);
  return ref.watch(sharingServiceProvider).watchOwnerTags(sessionId);
});
