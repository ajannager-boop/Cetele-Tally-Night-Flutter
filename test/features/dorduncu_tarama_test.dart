import 'dart:convert';
import 'dart:io';

import 'package:cetele/core/backup/backup_manager.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/sync/sync_service.dart';
import 'package:cetele/features/king/king_engine.dart';
import 'package:cetele/features/result/result_content.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/backup_fixtures.dart';

void main() {
  group('King seçimli mod haklar + tamamlanabilirlik', () {
    test('3 ceza seçen oyuncuya 4. ceza sunulmaz', () {
      // Koltuk 0: el 0,4,8'de üç ceza; el 12'de hakkı dolu.
      final played = <(int, String)>[
        (0, 'el'),
        (1, 'kupa'),
        (2, 'erkek'),
        (3, 'kiz'),
        (0, 'rifki'),
        (1, 'soniki'),
        (2, 'el'),
        (3, 'kupa'),
        (0, 'erkek'),
        (1, 'kiz'),
        (2, 'rifki'),
        (3, 'soniki'),
      ];
      final available = KingEngine.choiceAvailableSections(0, played, 12);
      expect(available.map((s) => s.key), ['koz']);
    });

    test('yasal sıra kilitlenmeden 20 ele tamamlanır', () {
      // Baştan açgözlü seçim: tamamlanabilirlik filtresi kilitlenmeye
      // götüren seçimi hiç sunmamalı.
      var played = <(int, String)>[];
      for (var hand = 0; hand < 20; hand++) {
        final seat = hand % 4;
        final available =
            KingEngine.choiceAvailableSections(seat, played, hand);
        expect(available, isNotEmpty, reason: 'el $hand');
        played = [...played, (seat, available.first.key)];
      }
      final counts = KingEngine.penaltyPlayCounts(played);
      for (final section in KingEngine.penaltySections) {
        expect(counts[section.key], 2, reason: section.key);
      }
      for (var seat = 0; seat < 4; seat++) {
        final own = played.where((p) => p.$1 == seat).toList();
        expect(own.where((p) => p.$2 != 'koz').length, 3);
        expect(own.where((p) => p.$2 == 'koz').length, 2);
      }
    });

    test('rifki/soniki birim puan clamp', () {
      expect(KingEngine.scoresForRifki(1, [1, 2], -99999)[1], -2000);
      expect(KingEngine.scoresForSonIki(1, 1, [1], -99999)[1], -2000);
    });
  });

  group('eşli hedef birimi + beraberlik', () {
    test('eşli Pişti hedef 101 iki kat saymaz', () {
      const config = {'mode': 'teams', 'endMode': 'target', 'endValue': '101'};
      expect(
          GameDefinitions.targetReached(
              GameType.pisti, config, const {1: 51, 2: 10, 3: 51, 4: 10},
              seatPlayerIds: const [1, 2, 3, 4]),
          isFalse);
      expect(
          GameDefinitions.targetReached(
              GameType.pisti, config, const {1: 101, 2: 10, 3: 101, 4: 10},
              seatPlayerIds: const [1, 2, 3, 4]),
          isTrue);
      expect(
          GameDefinitions.teamScores(GameType.pisti, config, const [1, 2, 3, 4],
              const {1: 51, 2: 10, 3: 51, 4: 10}),
          {0: 51, 1: 10});
    });

    test('101 tekli normal bitiş beraberlik değil', () {
      const config = {'mode': 'single', 'lossRule': 'last1'};
      expect(
          GameDefinitions.isTie(GameType.okey101, config, const [1, 2, 3, 4],
              const {1: 10, 2: 50, 3: 90, 4: 202}),
          isFalse);
      expect(
          GameDefinitions.isTie(
              GameType.okey101, config, const [1, 2], const {1: 202, 2: 202}),
          isTrue);
      expect(
          GameDefinitions.isTie(GameType.batak, const {'mode': 'esli'},
              const [1, 2, 3, 4], const {1: 50, 2: 10, 3: 50, 4: 10}),
          isFalse);
    });

    test('özel oyun başlangıç ofseti clamp', () {
      expect(GameDefinitions.startOffset(GameType.custom, {'start': '2000000'}),
          1000000);
      expect(
          GameDefinitions.startOffset(GameType.custom, {'start': '-2000000'}),
          -1000000);
    });
  });

  testWidgets('101 sonuç başlığı Kazanan, paylaşım beraberlik demez',
      (tester) async {
    const players = [
      PlayerRecord(id: 1, firstName: 'Ali', lastName: '', colorIndex: 0),
      PlayerRecord(id: 2, firstName: 'Veli', lastName: '', colorIndex: 1),
      PlayerRecord(id: 3, firstName: 'Can', lastName: '', colorIndex: 2),
      PlayerRecord(id: 4, firstName: 'Deniz', lastName: '', colorIndex: 3),
    ];
    const content = ResultContent(
      type: GameType.okey101,
      config: {'mode': 'single', 'lossRule': 'last1'},
      players: players,
      totals: {1: 10, 2: 50, 3: 90, 4: 202},
    );
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: content)),
    ));
    await tester.pumpAndSettle();
    // last1: kaybeden dışında herkes kazanan → çoğul başlık + isimler.
    expect(find.text('Kazananlar'), findsOneWidget);
    expect(find.text('Ali, Veli, Can'), findsOneWidget);
    final context = tester.element(find.byType(ResultContent));
    final l10n = AppLocalizations.of(context)!;
    expect(content.shareText(l10n), contains('Ali'));
    expect(content.shareText(l10n), isNot(contains(l10n.tieResult)));
  });

  group('yedek/senkron kimliği', () {
    test('import sonrası resolved + paylaşım işaretleri sıfırlanır', () async {
      SharedPreferences.setMockInitialValues({
        'sync_first_resolved_u1': true,
        'shared_mirror_sent_x': true,
        'shared_round_ids_x': ['a'],
        'sync_device_id': 'dev',
      });
      final prefs = await SharedPreferences.getInstance();
      await resetSyncIdentityAfterImport(prefs);
      expect(prefs.getBool('sync_first_resolved_u1'), isNull);
      expect(prefs.getBool('shared_mirror_sent_x'), isNull);
      expect(prefs.getString('sync_device_id'), 'dev');
    });

    test('durum/bitiş tutarsız yedek reddedilir', () {
      final map = deepCopyBackup();
      ((map['sessions'] as List).first as Map)['finishedAt'] = null;
      expect(BackupManager.parseAndValidate(jsonEncode(map)), isNull);
      final map2 = deepCopyBackup();
      ((map2['sessions'] as List).first as Map)['status'] = 'ACTIVE';
      expect(BackupManager.parseAndValidate(jsonEncode(map2)), isNull);
    });
  });

  test('kurallar: blok erişimi keser, tombstone koşulsuz', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains("blocks/\$(ownerUid + '_' + request.auth.uid)"));
    final sharing =
        File('lib/features/sharing/sharing_service.dart').readAsStringSync();
    expect(sharing, contains('withdrawAllSharing'));
    expect(sharing, isNot(contains('if (!(_prefs.getBool(_mirrorSentKey')));
  });
}
