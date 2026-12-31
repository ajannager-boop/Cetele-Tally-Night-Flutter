import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/text_normalize.dart';
import 'account_service.dart';

/// Herkese açık profil kartı (§4): e-posta asla taşınmaz.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.username,
    required this.code,
    this.displayName,
    this.photoUrl,
    this.searchable = true,
    this.taggable = true,
  });

  final String uid;
  final String username;
  final String code;
  final String? displayName;
  final String? photoUrl;
  final bool searchable;

  /// Etiketlenmeye izin (§5.3): kapatılırsa yeni etiket kuralla reddedilir.
  final bool taggable;

  UserProfile copyWith({String? username, bool? searchable, bool? taggable}) =>
      UserProfile(
        uid: uid,
        username: username ?? this.username,
        code: code,
        displayName: displayName,
        photoUrl: photoUrl,
        searchable: searchable ?? this.searchable,
        taggable: taggable ?? this.taggable,
      );

  /// Yalnız nickname: Google isim-soyisimi hiçbir yüzeyde gösterilmez.
  String get displayLabel => '@$username';

  /// Null alan yazılmaz: kural tip kilidi null'ı reddederdi.
  Map<String, dynamic> toCardJson() => {
        'uid': uid,
        'username': username,
        'code': code,
        'searchable': searchable,
        'taggable': taggable,
      };

  static UserProfile fromCardJson(Map<String, dynamic> d) => UserProfile(
        uid: d['uid'] is String ? d['uid'] as String : '',
        username: d['username'] is String ? d['username'] as String : '',
        code: d['code'] is String ? d['code'] as String : '',
        // Eski kayıtlardaki isim-soyisim/fotoğraf gösterimde maskelenir.
        displayName: null,
        photoUrl: null,
        searchable: d['searchable'] is bool ? d['searchable'] as bool : true,
        taggable: d['taggable'] is bool ? d['taggable'] as bool : true,
      );
}

enum ProfileError { invalidUsername, usernameTaken, codeNotFound, unknown }

class ProfileException implements Exception {
  const ProfileException(this.error, [this.code]);
  final ProfileError error;
  final String? code;
  @override
  String toString() => 'ProfileException($error, $code)';
}

/// Kullanıcı adı normalizasyonu (§4.0): Türkçe ASCII'ye katlanır,
/// küçük harf/rakam/alt çizgi, 3–20 karakter.
String normalizeUsername(String raw) {
  var value = searchFold(raw.trim().replaceFirst(RegExp(r'^@'), ''));
  value = value.replaceAll(RegExp(r'[^a-z0-9_]'), '_');
  value =
      value.replaceAll(RegExp(r'_+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  if (value.length > 20) {
    value = value.substring(0, 20).replaceAll(RegExp(r'_+$'), '');
  }
  return value;
}

bool isValidUsername(String username) =>
    RegExp(r'^[a-z0-9][a-z0-9_]{1,18}[a-z0-9]$').hasMatch(username) ||
    RegExp(r'^[a-z0-9]{3}$').hasMatch(username);

/// Google adından öneri türetir (§4.0).
String suggestUsername(String? displayName, String? email) {
  final fromName = normalizeUsername((displayName ?? '').replaceAll(' ', ''));
  if (isValidUsername(fromName)) return fromName;
  final local = (email ?? '').split('@').first;
  final fromEmail = normalizeUsername(local);
  if (isValidUsername(fromEmail)) return fromEmail;
  return 'oyuncu';
}

/// CT kodu (§4.1): karışan harfler (0/O, 1/I/L) yok.
const codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

String generateUserCode([Random? random]) {
  final rng = random ?? Random.secure();
  final chars =
      List.generate(6, (_) => codeAlphabet[rng.nextInt(codeAlphabet.length)])
          .join();
  return 'CT-$chars';
}

String normalizeUserCode(String raw) {
  var value = raw.trim().toUpperCase().replaceAll(' ', '');
  if (!value.startsWith('CT-') && value.length == 6) value = 'CT-$value';
  return value;
}

bool isValidUserCode(String code) =>
    RegExp(r'^CT-[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{6}$').hasMatch(code);

abstract interface class ProfileService {
  Future<UserProfile?> loadProfile(String uid);
  Future<bool> isUsernameAvailable(String username);
  Future<UserProfile> claimProfile({
    required AccountUser user,
    required String username,
    required bool searchable,
  });

  /// Kullanıcı adını değiştirir: yeni ad benzersiz olmalı, eski ad
  /// serbest kalır; sahip olduğu etiket/paylaşılan oyun kayıtlarındaki
  /// görünen ad da güncellenir.
  Future<UserProfile> changeUsername({
    required UserProfile profile,
    required String newUsername,
  });
  Future<void> setSearchable(UserProfile profile, bool searchable);
  Future<void> setTaggable(UserProfile profile, bool taggable);

  /// Prefix arama (§4.0): min 3 karakter, en fazla 10, searchable=false
  /// ve kendisi sonuçta çıkmaz. Boş/kısa sorguda sorgu bile yapılmaz.
  Future<List<UserProfile>> searchByUsername(String query,
      {required String selfUid});

  /// Kodla profil kartı (§4.2); bulunamazsa genel hata.
  Future<UserProfile> resolveCode(String code);
}

class FirestoreProfileService implements ProfileService {
  FirestoreProfileService([FirebaseFirestore? firestore])
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  // Tembel: kurulum Firebase başlatılmadan da güvenli (test/erken açılış).
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  @override
  Future<UserProfile?> loadProfile(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    final data = snap.data();
    if (data == null || data['username'] == null) return null;
    return UserProfile.fromCardJson({...data, 'uid': uid});
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    try {
      final snap = await _db.collection('usernames').doc(username).get();
      return !snap.exists;
    } on FirebaseException catch (e) {
      // searchable=false kayıt başkasına kapalı; okunamıyorsa doludur.
      if (e.code == 'permission-denied') return false;
      rethrow;
    }
  }

  @override
  Future<UserProfile> claimProfile({
    required AccountUser user,
    required String username,
    required bool searchable,
  }) async {
    final normalized = normalizeUsername(username);
    if (!isValidUsername(normalized)) {
      throw const ProfileException(ProfileError.invalidUsername);
    }
    final existing = await loadProfile(user.uid);
    if (existing != null) return existing;
    if (!await isUsernameAvailable(normalized)) {
      throw const ProfileException(ProfileError.usernameTaken);
    }
    // Kod çakışmasında yeniden üret (§4.1); kullanıcı adı çakışması
    // batch'i kurallarca reddedilir (create-only) ve taken'a çevrilir.
    for (var attempt = 0; attempt < 8; attempt++) {
      final code = generateUserCode();
      final profile = UserProfile(
        uid: user.uid,
        username: normalized,
        code: code,
        searchable: searchable,
      );
      final now = DateTime.now().millisecondsSinceEpoch;
      final batch = _db.batch();
      batch.set(
          _db.collection('usernames').doc(normalized), profile.toCardJson());
      // Kart codes belgesinde de yaşar: searchable=false profil
      // kapalıyken kodla ekleme buradan çözülür.
      batch.set(_db.collection('codes').doc(code), profile.toCardJson());
      batch.set(_db.collection('users').doc(user.uid), {
        'username': normalized,
        'code': code,
        'searchable': searchable,
        'taggable': true,
        'createdAt': now,
        'updatedAt': now,
      });
      try {
        await batch.commit();
        return profile;
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied') {
          throw ProfileException(ProfileError.unknown, e.code);
        }
        if (!await isUsernameAvailable(normalized)) {
          throw const ProfileException(ProfileError.usernameTaken);
        }
        // Kod çakıştı; yeni kodla tekrar dene.
      }
    }
    throw const ProfileException(ProfileError.unknown, 'code-collision');
  }

  @override
  Future<UserProfile> changeUsername({
    required UserProfile profile,
    required String newUsername,
  }) async {
    final normalized = normalizeUsername(newUsername);
    if (!isValidUsername(normalized)) {
      throw const ProfileException(ProfileError.invalidUsername);
    }
    if (normalized == profile.username) return profile;
    if (!await isUsernameAvailable(normalized)) {
      throw const ProfileException(ProfileError.usernameTaken);
    }
    final updated = profile.copyWith(username: normalized);
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = _db.batch();
    batch.set(
        _db.collection('usernames').doc(normalized), updated.toCardJson());
    batch.delete(_db.collection('usernames').doc(profile.username));
    batch.update(_db.collection('users').doc(profile.uid), {
      'username': normalized,
      'displayName': FieldValue.delete(),
      'photoUrl': FieldValue.delete(),
      'updatedAt': now,
    });
    batch.set(
        _db.collection('codes').doc(profile.code),
        {
          ...updated.toCardJson(),
          'displayName': FieldValue.delete(),
          'photoUrl': FieldValue.delete(),
        },
        SetOptions(merge: true));
    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' &&
          !await isUsernameAvailable(normalized)) {
        throw const ProfileException(ProfileError.usernameTaken);
      }
      throw ProfileException(ProfileError.unknown, e.code);
    }
    try {
      await _propagateUsername(profile, updated, now);
    } catch (_) {
      // Çekirdek değişim tamam; yayılım sonraki senkron/etiket
      // tazelemesinde kendiliğinden iyileşir, kullanıcıya hata dönme.
    }
    return updated;
  }

  /// Sahip olunan etiket ve paylaşılan oyun aynalarındaki görünen
  /// kullanıcı adını tazeler. Başkasının bağlı oyuncu kaydı kurallar
  /// gereği buradan yazılamaz; o cihaz profili canlı okuyup tazeler
  /// (PlayerRepository.refreshLinkedUsernames).
  Future<void> _propagateUsername(
      UserProfile oldProfile, UserProfile newProfile, int now) async {
    final uid = newProfile.uid;
    final writes = <void Function(WriteBatch)>[];
    final tags =
        await _db.collection('tags').where('ownerUid', isEqualTo: uid).get();
    for (final doc in tags.docs) {
      // Bozuk belge yayılımı kilitlemez, atlanır.
      if (doc.data()['ownerUsername'] is! String &&
          doc.data()['ownerUsername'] != null) {
        continue;
      }
      if (doc.data()['ownerUsername'] == newProfile.username &&
          doc.data()['ownerName'] == '@${newProfile.username}' &&
          !doc.data().containsKey('ownerPhotoUrl')) {
        continue;
      }
      // Kural updatedAt >= mevcut ister; etiket başka cihazın ileri
      // saatiyle yazıldıysa now geride kalıp batch'i düşürür (12. tur).
      final existing = doc.data()['updatedAt'];
      final stamp =
          existing is num && existing.toInt() > now ? existing.toInt() : now;
      writes.add((b) => b.update(doc.reference, {
            'ownerUsername': newProfile.username,
            // Eski etiketteki gerçek ad/fotoğraf da temizlenir
            // (gizlilik kilidi sonrası belge geçerli kalsın).
            'ownerName': '@${newProfile.username}',
            'ownerPhotoUrl': FieldValue.delete(),
            'updatedAt': stamp,
          }));
    }
    final shared = await _db
        .collection('sharedSessions')
        .where('ownerUid', isEqualTo: uid)
        .get();
    for (final doc in shared.docs) {
      final data = doc.data();
      if (data['participants'] != null && data['participants'] is! List) {
        continue; // bozuk ayna atlanır
      }
      List<Map<String, dynamic>> remap(Object? raw, {required bool byUid}) {
        if (raw is! List) return const [];
        // Bozuk girdi katılımcı kaybettirmesin: map olmayan varsa
        // listeyi olduğu gibi bırakmak çağıranın işi; burada yalnız
        // map girdiler işlenir.
        return [
          for (final entry in raw)
            if (entry is Map)
              {
                ...entry.cast<String, dynamic>(),
                if (entry['uid'] == uid ||
                    (entry['uid'] == null &&
                        entry['username'] == oldProfile.username))
                  'username': newProfile.username,
              }
            else
              // Bozuk girdi katılımcı kaybettirmesin: olduğu gibi kalır
              // (Map'e çevrilemezse üstte belge atlanır).
              <String, dynamic>{'name': '$entry'},
        ];
      }

      final board = data['finalScoreboard'];
      final participants = data['participants'];
      final ranking = board is Map ? board['ranking'] : null;
      bool mentionsOld(Object? raw) =>
          raw is List &&
          raw.any((e) =>
              e is Map &&
              (e['uid'] == uid ||
                  (e['uid'] == null && e['username'] == oldProfile.username)));
      if (data['ownerUsername'] == newProfile.username &&
          data['ownerName'] == '@${newProfile.username}' &&
          !data.containsKey('ownerPhotoUrl') &&
          !mentionsOld(participants) &&
          !mentionsOld(ranking)) {
        continue;
      }
      final existingShared = data['updatedAt'];
      final sharedStamp = existingShared is num && existingShared.toInt() > now
          ? existingShared.toInt()
          : now;
      writes.add((b) => b.update(doc.reference, {
            'ownerUsername': newProfile.username,
            // Eski aynadaki gerçek ad/fotoğraf kalırsa update'in
            // sonuç belgesi validSharedDoc kilidine takılır ve
            // yayılım sessizce düşerdi.
            'ownerName': '@${newProfile.username}',
            'ownerPhotoUrl': FieldValue.delete(),
            if (participants is List)
              'participants': remap(participants, byUid: true),
            // finalScoreboard bir Map: {finishedAt, ranking:[...]}
            if (board is Map)
              'finalScoreboard': {
                ...board.cast<String, dynamic>(),
                'ranking': remap(board['ranking'], byUid: true),
              },
            'updatedAt': sharedStamp,
          }));
    }
    // Firestore batch üst sınırı 500; parçalar hâlinde yaz.
    for (var i = 0; i < writes.length; i += 400) {
      final batch = _db.batch();
      for (final write in writes.skip(i).take(400)) {
        write(batch);
      }
      await batch.commit();
    }
  }

  @override
  Future<void> setSearchable(UserProfile profile, bool searchable) async {
    final batch = _db.batch();
    batch.update(_db.collection('users').doc(profile.uid), {
      'searchable': searchable,
      'displayName': FieldValue.delete(),
      'photoUrl': FieldValue.delete(),
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
    // Kart tam yazılır (merge): belge eksikse update not-found ile
    // bütün batch'i düşürürdü; codes ile aynı desen (12. tur).
    batch.set(
        _db.collection('usernames').doc(profile.username),
        {
          ...profile.copyWith(searchable: searchable).toCardJson(),
          'displayName': FieldValue.delete(),
          'photoUrl': FieldValue.delete(),
        },
        SetOptions(merge: true));
    batch.set(
        _db.collection('codes').doc(profile.code),
        {
          ...profile.copyWith(searchable: searchable).toCardJson(),
          'displayName': FieldValue.delete(),
          'photoUrl': FieldValue.delete(),
        },
        SetOptions(merge: true));
    await batch.commit();
  }

  @override
  Future<void> setTaggable(UserProfile profile, bool taggable) async {
    final batch = _db.batch();
    batch.update(_db.collection('users').doc(profile.uid), {
      'taggable': taggable,
      'displayName': FieldValue.delete(),
      'photoUrl': FieldValue.delete(),
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
    batch.set(
        _db.collection('usernames').doc(profile.username),
        {
          ...profile.copyWith(taggable: taggable).toCardJson(),
          'displayName': FieldValue.delete(),
          'photoUrl': FieldValue.delete(),
        },
        SetOptions(merge: true));
    batch.set(
        _db.collection('codes').doc(profile.code),
        {
          ...profile.copyWith(taggable: taggable).toCardJson(),
          'displayName': FieldValue.delete(),
          'photoUrl': FieldValue.delete(),
        },
        SetOptions(merge: true));
    await batch.commit();
  }

  @override
  Future<List<UserProfile>> searchByUsername(String query,
      {required String selfUid}) async {
    final q = normalizeUsername(query);
    if (q.length < 3) return const [];
    final snap = await _db
        .collection('usernames')
        .where('username', isGreaterThanOrEqualTo: q)
        .where('username', isLessThan: '$q\uf8ff')
        .where('searchable', isEqualTo: true)
        .limit(11)
        .get();
    return snap.docs
        .map((d) => UserProfile.fromCardJson(d.data()))
        .where((p) => p.searchable && p.uid != selfUid)
        .toList();
  }

  @override
  Future<UserProfile> resolveCode(String code) async {
    final normalized = normalizeUserCode(code);
    if (!isValidUserCode(normalized)) {
      throw const ProfileException(ProfileError.codeNotFound);
    }
    final snap = await _db.collection('codes').doc(normalized).get();
    final data = snap.data();
    final uid = data?['uid'] is String ? data!['uid'] as String : null;
    if (uid == null || data == null) {
      throw const ProfileException(ProfileError.codeNotFound);
    }
    // Kart codes belgesindeyse profil belgesine hiç gidilmez
    // (searchable=false kapısı kodla eklemeyi bozmaz).
    if (data['username'] is String && (data['username'] as String).isNotEmpty) {
      return UserProfile.fromCardJson({...data, 'code': normalized});
    }
    // Eski codes belgesi yalnız uid taşır: profil açıksa oradan.
    UserProfile? profile;
    try {
      profile = await loadProfile(uid);
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
    }
    if (profile == null) {
      throw const ProfileException(ProfileError.codeNotFound);
    }
    return profile;
  }
}

final profileServiceProvider =
    Provider<ProfileService>((ref) => FirestoreProfileService());

/// Girişli kullanıcının profili; yoksa null (ilk giriş kurulumu çıkar).
final userProfileProvider =
    FutureProvider.autoDispose.family<UserProfile?, String>((ref, uid) {
  return ref.watch(profileServiceProvider).loadProfile(uid);
});

/// Görüntüleme anında güncel kullanıcı adı (users/{uid} canlı profili).
/// Etiket/ayna/final tablosu/geçmiş kayıtları oluşturuldukları andaki
/// adı taşır; karşı taraf adını değiştirince snapshot eski kalır,
/// ekranlar bu çözümle tazeler. Profil kapalıysa (searchable=false)
/// veya çevrimdışıysa null döner, snapshot gösterilmeye devam eder.
final liveUsernameProvider =
    FutureProvider.autoDispose.family<String?, String>((ref, uid) async {
  if (uid.isEmpty) return null;
  try {
    final profile = await ref.watch(profileServiceProvider).loadProfile(uid);
    final username = profile?.username.trim();
    return (username == null || username.isEmpty) ? null : username;
  } catch (_) {
    return null;
  }
});

/// [liveUsernameProvider] kısayolu; uid yoksa sorgu bile yapılmaz.
String? liveUsernameOf(WidgetRef ref, String? uid) =>
    (uid == null || uid.isEmpty)
        ? null
        : ref.watch(liveUsernameProvider(uid)).value;

/// Bağlı katılımcıda yalnız güncel @nickname; snapshot'taki gerçek
/// isim-soyisim (eski kayıt) maskelenir. Bağlantısız manuel oyuncu
/// adı aynen kalır.
String resolveDisplayName({
  required String snapshotName,
  String? snapshotUsername,
  String? liveUsername,
}) {
  final live = liveUsername?.trim();
  final handle =
      (live != null && live.isNotEmpty) ? live : snapshotUsername?.trim();
  if (handle != null && handle.isNotEmpty) return '@$handle';
  return snapshotName.trim();
}

/// Sahip etiketi: yalnız @nickname; eski ownerName (isim-soyisim)
/// gösterilmez. Kullanıcı adı yoksa boş (çağıran genel metin kullanır).
String resolveOwnerLabel({
  String? ownerName,
  String? ownerUsername,
  String? liveUsername,
}) {
  final live = liveUsername?.trim();
  final handle =
      (live != null && live.isNotEmpty) ? live : ownerUsername?.trim();
  if (handle != null && handle.isNotEmpty) return '@$handle';
  final name = ownerName?.trim() ?? '';
  return name.startsWith('@') ? name : '';
}

/// Katılımcı/final satırı etiketi: bağlıysa yalnız @nickname,
/// manuel oyuncuysa yazılan ad.
String resolveParticipantLabel({
  required String snapshotName,
  String? snapshotUsername,
  String? liveUsername,
}) =>
    resolveDisplayName(
      snapshotName: snapshotName,
      snapshotUsername: snapshotUsername,
      liveUsername: liveUsername,
    );
