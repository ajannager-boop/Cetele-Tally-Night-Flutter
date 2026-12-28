import 'dart:convert';

import 'package:cetele/core/backup/backup_manager.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/text_normalize.dart';
import 'package:cetele/features/account/account_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'backup_fixtures.dart';

void main() {
  group('Türkçe metin (madde 16/19)', () {
    test('turkishLower/Upper I-İ eşlemesi', () {
      expect(turkishLower('IŞIK İSTANBUL'), 'ışık istanbul');
      expect(turkishUpper('ışık istanbul'), 'IŞIK İSTANBUL');
    });

    test('arama aksan katlar', () {
      expect(turkishContains('Işık Yılmaz', 'isik'), isTrue);
      expect(turkishContains('Işık Yılmaz', 'YILMAZ'), isTrue);
      expect(turkishContains('Işık', 'mehmet'), isFalse);
    });

    test('baş harfler Türkçe', () {
      expect(
        const PlayerRecord(id: 1, firstName: 'ışık', lastName: 'istanbul')
            .initials,
        'Iİ',
      );
    });
  });

  group('özel oyun displayed totals (madde 6)', () {
    test('başlangıç ofseti hedefe sayılır', () {
      final config = {
        ...GameDefinitions.defaultsFor(GameType.custom),
        'endMode': 'target',
        'endValue': '100',
        'start': '90',
        'winnerHigh': 'true',
      };
      // Ham toplam 5 < 100 ama görünen 95; 15 ile görünen 105 hedefi aşar.
      expect(
        GameDefinitions.targetReached(
            GameType.custom, config, {1: 5, 2: 0}),
        isFalse,
      );
      expect(
        GameDefinitions.targetReached(
            GameType.custom, config, {1: 15, 2: 0}),
        isTrue,
      );
    });
  });

  group('yedek doğrulama (madde 15)', () {
    test('Int alanı 32-bit aralığı dışında reddedilir', () {
      final backup = validBackupMap();
      ((backup['scores'] as List).first as Map)['points'] = 2147483648;
      expect(
        BackupManager.parseAndValidate(jsonEncode(backup)),
        isNull,
      );
    });

    test('10 MB sınırı karakter sayar, bayt değil', () {
      // Çok baytlı karakterlerle bayt sınırı aşılır ama karakter sınırı
      // aşılmazsa Android gibi kabul edilir (geçerli yedek + boşluk yerine
      // isim alanı uzatılır).
      final backup = validBackupMap();
      ((backup['players'] as List).first as Map)['firstName'] =
          'ş' * (maxBackupBytes ~/ 2);
      final text = jsonEncode(backup);
      expect(text.length, lessThan(maxBackupBytes));
      expect(utf8.encode(text).length, greaterThan(maxBackupBytes));
      expect(BackupManager.parseAndValidate(text), isNotNull);
    });
  });

  group('hesap hata eşlemesi (madde 33)', () {
    test('yapılandırma hataları notConfigured olur', () {
      expect(mapFirebaseAuthError('unauthorized-domain'),
          AccountError.notConfigured);
      expect(mapFirebaseAuthError('operation-not-allowed'),
          AccountError.notConfigured);
      expect(mapFirebaseAuthError('invalid-api-key'),
          AccountError.notConfigured);
      expect(mapFirebaseAuthError('popup-closed-by-user'),
          AccountError.cancelled);
      expect(mapFirebaseAuthError('network-request-failed'),
          AccountError.offline);
    });

    test('hata kodu korunur', () {
      final e = accountExceptionFor('unauthorized-domain');
      expect(e.code, 'unauthorized-domain');
      expect(e.error, AccountError.notConfigured);
    });
  });
}
