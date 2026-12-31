import 'dart:io';

import 'package:cetele/core/model/player.dart';
import 'package:cetele/features/account/profile_service.dart';
import 'package:cetele/features/sharing/sharing_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bağlı oyuncu yalnız nickname gösterir, baş harf nickname den', () {
    const p = PlayerRecord(
      id: 1,
      firstName: 'Ercan',
      lastName: 'Ilman',
      linkedUid: 'u1',
      linkedUsername: 'cyclequestnl',
    );
    expect(p.fullName, '@cyclequestnl');
    expect(p.initials, 'C');
  });

  test('manuel oyuncu adı aynen kalır', () {
    const p = PlayerRecord(id: 2, firstName: 'aaaa');
    expect(p.fullName, 'aaaa');
  });

  test('profil kartı isim-soyisim/fotoğraf taşımaz, etiket nickname', () {
    const profile = UserProfile(
      uid: 'u1',
      username: 'cyclequestnl',
      code: 'CT-8VS7HB',
      displayName: 'Ercan Ilman',
      photoUrl: 'https://example.com/x.png',
    );
    expect(profile.displayLabel, '@cyclequestnl');
    final card = profile.toCardJson();
    expect(card.containsKey('displayName'), isFalse);
    expect(card.containsKey('photoUrl'), isFalse);
    final parsed = UserProfile.fromCardJson({
      'uid': 'u1',
      'username': 'cyclequestnl',
      'code': 'CT-8VS7HB',
      'displayName': 'Ercan Ilman',
      'photoUrl': 'https://example.com/x.png',
    });
    expect(parsed.displayName, isNull);
    expect(parsed.photoUrl, isNull);
    expect(parsed.displayLabel, '@cyclequestnl');
  });

  test('eski snapshot gerçek adı maskelenir', () {
    expect(
      resolveDisplayName(
          snapshotName: 'Ercan Ilman', snapshotUsername: 'cyclequestnl'),
      '@cyclequestnl',
    );
    expect(
      resolveOwnerLabel(
          ownerName: 'Ercan Ilman', ownerUsername: 'cyclequestnl'),
      '@cyclequestnl',
    );
    expect(resolveOwnerLabel(ownerName: 'Ercan Ilman'), '');
    expect(
      resolveParticipantLabel(
          snapshotName: 'Ercan Ilman',
          snapshotUsername: 'eski',
          liveUsername: 'yeni_ad'),
      '@yeni_ad',
    );
    expect(resolveParticipantLabel(snapshotName: 'aaaa'), 'aaaa');
  });

  test('etiket/engel JSON gerçek ad ve fotoğraf taşımaz', () {
    final tag = GameTag(
      id: 's_u2',
      sessionId: 's',
      ownerUid: 'u1',
      taggedUid: 'u2',
      gameType: 'tavla',
      status: TagStatus.pending,
      createdAt: 1,
      updatedAt: 1,
      ownerName: '@cyclequestnl',
      ownerPhotoUrl: 'https://example.com/x.png',
      ownerUsername: 'cyclequestnl',
    ).toJson();
    expect(tag['ownerName'], '@cyclequestnl');
    expect(tag.containsKey('ownerPhotoUrl'), isFalse);
    final block = const BlockRecord(
      blockerUid: 'u1',
      blockedUid: 'u2',
      createdAt: 1,
      blockedName: 'Ercan Ilman',
      blockedUsername: 'cyclequestnl',
    ).toJson();
    expect(block.containsKey('blockedName'), isFalse);
    expect(block['blockedUsername'], 'cyclequestnl');
  });

  test('kurallar isim-soyisim/fotoğraf alanlarına izin vermez', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules.contains('displayName'), isFalse);
    expect(rules.contains('photoUrl'), isFalse);
    expect(rules.contains('blockedName'), isFalse);
  });

  test('hesap silme: paylaşılan el listesi kuralı sorguda kanıtlanabilir', () {
    final rules = File('firestore.rules').readAsStringSync();
    // get/list ayrımı: liste üst belge koşuluna dayanır, resource
    // koşulu yalnız yetim el için where(ownerUid==uid) ile eşleşir.
    expect(rules, contains('allow list: if signedIn()'));
    expect(rules, contains('hasAcceptedTag(id, parentDoc().ownerUid)'));
    final gateway =
        File('lib/core/sync/sync_gateway.dart').readAsStringSync();
    expect(gateway, contains(".where('ownerUid', isEqualTo: uid)"));
  });
}
