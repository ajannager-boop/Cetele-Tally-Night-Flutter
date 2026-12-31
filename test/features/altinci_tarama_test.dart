import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/sync/sync_service.dart';

void main() {
  group('altıncı tarama: hata kodu kısaltma', () {
    test('ham exception kısa sabit koda iner', () {
      expect(
        shortSyncErrorCode(Exception(
            '[cloud_firestore/unavailable] The service is currently unavailable')),
        'unavailable',
      );
      expect(shortSyncErrorCode(StateError('permission-denied: 2 kayıt')),
          'permission-denied');
      expect(shortSyncErrorCode(Exception('TimeoutException after 0:00:30')),
          'timeout');
      expect(shortSyncErrorCode(Exception('bilinmeyen iç detay xyz')),
          'unknown');
    });
  });

  group('altıncı tarama: kurallar', () {
    final rules = File('firestore.rules').readAsStringSync();

    test('kullanıcı adı formatı kuralda kilitli', () {
      expect(rules, contains("username.matches('[a-z0-9_]{3,20}')"));
    });

    test('gelecek updatedAt zehirlenmesi kapalı', () {
      expect(
        'request.time.toMillis() + 300000'.allMatches(rules).length,
        greaterThanOrEqualTo(4),
      );
    });

    test('blocks yoklaması üçüncü kişiye oracle vermez', () {
      expect(rules, contains("blockId.split('_')[0] == request.auth.uid"));
      expect(rules, contains('resource.data.blockerUid == request.auth.uid;'));
    });

    test('kod belgesi kimliğiyle tutarlı', () {
      expect(rules, contains('request.resource.data.code == code'));
    });
  });

  group('altıncı tarama: ham hata sızıntısı yok', () {
    test('hesap ekranında ham exception gösterilmez', () {
      final source =
          File('lib/features/account/account_screen.dart').readAsStringSync();
      expect(source, isNot(contains("Text('\$e')")));
      expect(source, isNot(contains('(\$e)')));
    });
  });
}
