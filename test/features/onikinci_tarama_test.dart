import 'dart:io';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/sync/sync_engine.dart';
import 'package:cetele/core/sync/sync_gateway.dart';
import 'package:cetele/core/sync/sync_models.dart';
import 'package:cetele/core/sync/sync_service.dart';
import 'package:cetele/core/text_normalize.dart';
import 'package:cetele/features/account/account_service.dart';
import 'package:cetele/features/account/profile_service.dart';
import 'package:cetele/features/sharing/sharing_models.dart';
import 'package:cetele/features/sharing/sharing_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SyncGateway implements SyncGateway {
  @override
  Future<void> push(String uid, List<SyncRecord> records) async {}
  @override
  Future<List<SyncRecord>> pullAll(String uid) async => const [];
  @override
  Future<void> deleteUserTree(String uid) async {}
}

class _SharingGateway implements SharingGateway {
  int? lastUpdatedAt;
  @override
  Future<GameTag?> getTag(String tagId) async => null;
  @override
  Future<void> createTag(GameTag tag) async {}
  @override
  Future<void> updateTagStatus(
      String tagId, TagStatus status, int updatedAt) async {
    lastUpdatedAt = updatedAt;
  }

  @override
  Stream<List<GameTag>> watchTagsForTagged(String uid) => const Stream.empty();
  @override
  Stream<List<GameTag>> watchTagsForSession(
          String sessionId, String ownerUid) =>
      const Stream.empty();
  @override
  Future<List<GameTag>> tagsFromTo(String ownerUid, String taggedUid) async =>
      const [];
  @override
  Future<bool> isBlocked(String blockerUid, String blockedUid) async => false;
  @override
  Future<void> setBlocked(BlockRecord record, {required bool blocked}) async {}
  @override
  Stream<List<BlockRecord>> watchBlocks(String uid) => const Stream.empty();
  @override
  Stream<SharedSessionView?> watchSharedSession(String sessionId) =>
      const Stream.empty();
  @override
  Stream<List<SharedRoundView>> watchSharedRounds(String sessionId) =>
      const Stream.empty();
  @override
  Future<bool?> profileTaggable(String uid) async => true;
}

class _ProfileService implements ProfileService {
  @override
  Future<UserProfile?> loadProfile(String uid) async => null;
  @override
  Future<bool> isUsernameAvailable(String username) async => true;
  @override
  Future<UserProfile> claimProfile(
          {required AccountUser user,
          required String username,
          required bool searchable}) async =>
      throw UnimplementedError();
  @override
  Future<UserProfile> changeUsername(
          {required UserProfile profile, required String newUsername}) async =>
      profile;
  @override
  Future<void> setSearchable(UserProfile profile, bool searchable) async {}
  @override
  Future<void> setTaggable(UserProfile profile, bool taggable) async {}
  @override
  Future<List<UserProfile>> searchByUsername(String query,
          {required String selfUid}) async =>
      const [];
  @override
  Future<UserProfile> resolveCode(String code) async =>
      throw UnimplementedError();
}

void main() {
  group('12. tur: istemci yazması ↔ Firestore kuralı sınırları', () {
    test('clampText rune bazlı kırpar, vekil çifti bölmez', () {
      expect(clampText(null, 80), isNull);
      expect(clampText('kısa', 80), 'kısa');
      final long = '${'a' * 79}😀${'b' * 10}';
      final clamped = clampText(long, 80)!;
      expect(clamped.runes.length, 80);
      expect(clamped.endsWith('😀'), isTrue);
      expect(clampPhotoUrl('x' * 2049), isNull);
      expect(clampPhotoUrl('x' * 2048), isNotNull);
    });

    test('profil kartı uzun Google adı/fotoğrafıyla kurala uyar', () {
      final card = UserProfile(
        uid: 'u',
        username: 'oyuncu',
        code: 'CT-ABC234',
        displayName: 'Çok Uzun İsim ' * 10,
        photoUrl: 'https://example.com/${'x' * 2100}',
      ).toCardJson();
      expect(card.containsKey('displayName'), isFalse);
      expect(card.containsKey('photoUrl'), isFalse);
    });

    test('etiket ve engel belgeleri kural sınırlarında yazılır', () {
      final tag = GameTag(
        id: 's_u',
        sessionId: 's',
        ownerUid: 'o',
        taggedUid: 'u',
        gameType: 'CUSTOM',
        status: TagStatus.pending,
        createdAt: 1,
        updatedAt: 1,
        ownerName: 'Sahip ' * 20,
        ownerPhotoUrl: 'x' * 3000,
        ownerUsername: 'kullanici_adi_cok_uzun_olamaz',
        gameName: 'Özel Oyun ' * 12,
      ).toJson();
      // ownerName gerçek ad olamaz; kullanıcı adı da sınır aşımı olduğundan alan düşer.
      expect(tag.containsKey('ownerName'), isFalse);
      expect((tag['gameName'] as String).runes.length, 80);
      expect((tag['ownerUsername'] as String).runes.length, 20);
      expect(tag.containsKey('ownerPhotoUrl'), isFalse);

      final block = BlockRecord(
        blockerUid: 'a',
        blockedUid: 'b',
        createdAt: 1,
        blockedName: 'Ad ' * 40,
        blockedUsername: 'u' * 30,
      ).toJson();
      expect(block.containsKey('blockedName'), isFalse);
      expect((block['blockedUsername'] as String).runes.length, 20);
    });

    test('uzun/bozuk deviceId yeniden üretilir (kural <= 64)', () async {
      SharedPreferences.setMockInitialValues({'sync_device_id': 'x' * 100});
      final prefs = await SharedPreferences.getInstance();
      expect(deviceIdFor(prefs).length, lessThanOrEqualTo(64));
    });

    test('etiket kabul damgası sahip saatinden geride kalmaz', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final gateway = _SharingGateway();
      final service = SharingService(
        db: db,
        engine: SyncEngine(db, _SyncGateway(), deviceId: 'd'),
        gateway: gateway,
        profileService: _ProfileService(),
        prefs: prefs,
        currentUser: () => const AccountUser(uid: 'friend'),
        now: () => DateTime.fromMillisecondsSinceEpoch(1000),
      );
      const tag = GameTag(
        id: 's_friend',
        sessionId: 's',
        ownerUid: 'owner',
        taggedUid: 'friend',
        gameType: 'PISTI',
        status: TagStatus.pending,
        createdAt: 1,
        // Sahip cihazı saati ileri: damga bizim now'ımızdan büyük.
        updatedAt: 5000,
      );
      await service.respondToTag(tag, TagStatus.accepted);
      expect(gateway.lastUpdatedAt, 5000,
          reason: 'kural updatedAt >= mevcut ister');
    });

    test(
        'kurallar: sahip geri alınmış aynanın ellerini okuyabilir, '
        'sınırlar istemci üst sınırlarını kapsar', () {
      final rules = File('firestore.rules').readAsStringSync();
      // Hesap silme tombstone aynanın rounds alt koleksiyonunu listeler.
      expect(rules, contains('parentDoc().ownerUid == request.auth.uid'));
      expect(rules, contains('parentDoc().deleted == false'));
      expect(rules, contains('d.participants.size() <= 32'));
      expect(rules, contains('d.participantUids.size() <= 32'));
      expect(rules, contains('d.scores.size() <= 32'));
      expect(rules, contains('d.penalties.size() <= 1000'));
      expect(rules, contains('d.roundCount <= 100000'));
    });
  });
}
