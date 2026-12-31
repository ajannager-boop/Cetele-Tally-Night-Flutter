import 'package:cloud_firestore/cloud_firestore.dart';

import 'sync_models.dart';

/// Bulut aynası geçidi. Testlerde sahte uygulanır; üretimde Firestore.
abstract interface class SyncGateway {
  Future<void> push(String uid, List<SyncRecord> records);
  Future<List<SyncRecord>> pullAll(String uid);
  Future<void> deleteUserTree(String uid);
}

/// Firestore şeması (§3.3):
/// users/{uid}/players|sessions|customGames|customSeries/{syncId}
/// users/{uid}/sessions/{syncId}/rounds/{roundSyncId}
class FirestoreSyncGateway implements SyncGateway {
  FirestoreSyncGateway([FirebaseFirestore? firestore]) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  // Tembel: kurulum Firebase başlatılmadan da güvenli (test/erken açılış).
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid, SyncRecord r) {
    final user = _db.collection('users').doc(uid);
    return switch (r.entityType) {
      SyncEntity.player => user.collection('players').doc(r.syncId),
      SyncEntity.session => user.collection('sessions').doc(r.syncId),
      SyncEntity.customGame => user.collection('customGames').doc(r.syncId),
      SyncEntity.customSeries => user.collection('customSeries').doc(r.syncId),
      SyncEntity.round => user
          .collection('sessions')
          .doc(r.data['sessionSyncId']! as String)
          .collection('rounds')
          .doc(r.syncId),
      // K2 (§5.3): paylaşım aynası + etiket üst düzey koleksiyonlarda.
      SyncEntity.sharedSession =>
        _db.collection('sharedSessions').doc(r.syncId),
      SyncEntity.sharedRound => _db
          .collection('sharedSessions')
          .doc(r.data['sessionSyncId']! as String)
          .collection('rounds')
          .doc(r.syncId),
      SyncEntity.tag => _db.collection('tags').doc(r.syncId),
      _ => throw ArgumentError('Bilinmeyen senkron türü: ${r.entityType}'),
    };
  }

  /// Paylaşım/etiket belgeleri düz alan taşır; kullanıcı ağacı kayıtları
  /// SyncRecord sarmalayıcısıyla yazılır (§3.3).
  Map<String, dynamic> _payload(SyncRecord r) => switch (r.entityType) {
        SyncEntity.sharedSession ||
        SyncEntity.sharedRound ||
        SyncEntity.tag =>
          // Kural şemasına birebir uydurulur: null/şema dışı (eski
          // sürümden kuyrukta kalmış ownerPhotoUrl, gerçek ad
          // ownerName) alanlar tek başına bütün aynayı — final
          // aynası dahil — permission-denied ile düşürmesin.
          sanitizeSharedPayload(
            r.entityType,
            r.data,
            nowMs: DateTime.now().millisecondsSinceEpoch,
          ),
        _ => r.toJson(),
      };

  @override
  Future<void> push(String uid, List<SyncRecord> records) async {
    // Sıra önemli: ayna önce commit edilir ki el/etiket kuralları üst
    // belgeyi görebilsin (aynı batch içinde get() eski durumu görür).
    int phase(SyncRecord r) => switch (r.entityType) {
          SyncEntity.sharedSession => 1,
          SyncEntity.sharedRound => 2,
          SyncEntity.tag => 3,
          _ => 0,
        };
    final ordered = [...records]..sort((a, b) => phase(a).compareTo(phase(b)));
    // Firestore batch sınırı 500; faz içinde 400'lük parçalarla yaz.
    for (var i = 0; i < ordered.length;) {
      final currentPhase = phase(ordered[i]);
      final chunk = <SyncRecord>[];
      while (i < ordered.length &&
          phase(ordered[i]) == currentPhase &&
          chunk.length < 400) {
        chunk.add(ordered[i++]);
      }
      final batch = _db.batch();
      for (final record in chunk) {
        batch.set(_doc(uid, record), _payload(record));
      }
      await batch.commit().timeout(const Duration(seconds: 30));
    }
  }

  @override
  Future<List<SyncRecord>> pullAll(String uid) async {
    final user = _db.collection('users').doc(uid);
    final records = <SyncRecord>[];
    // Belge bazlı ayrıştırma: tek bozuk belge tüm çekmeyi düşürmez.
    void addDoc(Map<String, dynamic> data) {
      try {
        records.add(SyncRecord.fromJson(data));
      } catch (_) {
        // Bozuk belge atlanır; gerisi uygulanır.
      }
    }

    QuerySnapshot<Map<String, dynamic>>? sessions;
    for (final collection in [
      'players',
      'sessions',
      'customGames',
      'customSeries'
    ]) {
      final snap = await user
          .collection(collection)
          .get()
          .timeout(const Duration(seconds: 30));
      if (collection == 'sessions') sessions = snap;
      for (final doc in snap.docs) {
        addDoc(doc.data());
      }
    }
    for (final session in sessions?.docs ?? const []) {
      final rounds = await session.reference
          .collection('rounds')
          .get()
          .timeout(const Duration(seconds: 30));
      for (final doc in rounds.docs) {
        addDoc(doc.data());
      }
    }
    return records;
  }

  @override
  Future<void> deleteUserTree(String uid) async {
    final user = _db.collection('users').doc(uid);
    // Önce tüm referanslar toplanır, sonra 400'lük batch'lerle silinir:
    // belge belge await büyük hesapta reauth tazeliğini aşıyordu.
    final refs = <DocumentReference<Map<String, dynamic>>>[];
    Future<void> collect(Query<Map<String, dynamic>> q) async {
      final snap = await q.get().timeout(const Duration(seconds: 30));
      refs.addAll(snap.docs.map((d) => d.reference));
    }

    for (final collection in ['players', 'customGames', 'customSeries']) {
      await collect(user.collection(collection));
    }
    final sessions = await user
        .collection('sessions')
        .get()
        .timeout(const Duration(seconds: 30));
    for (final session in sessions.docs) {
      await collect(session.reference.collection('rounds'));
      refs.add(session.reference);
    }
    final shared = await _db
        .collection('sharedSessions')
        .where('ownerUid', isEqualTo: uid)
        .get()
        .timeout(const Duration(seconds: 30));
    for (final doc in shared.docs) {
      await collect(
          doc.reference.collection('rounds').where('ownerUid', isEqualTo: uid));
      refs.add(doc.reference);
    }
    for (final field in ['ownerUid', 'taggedUid']) {
      await collect(_db.collection('tags').where(field, isEqualTo: uid));
    }
    await collect(_db.collection('blocks').where('blockerUid', isEqualTo: uid));
    for (final collection in ['usernames', 'codes']) {
      await collect(_db.collection(collection).where('uid', isEqualTo: uid));
    }
    refs.add(user);
    for (var i = 0; i < refs.length; i += 400) {
      final batch = _db.batch();
      for (final ref in refs.skip(i).take(400)) {
        batch.delete(ref);
      }
      await batch.commit().timeout(const Duration(seconds: 30));
    }
  }
}
