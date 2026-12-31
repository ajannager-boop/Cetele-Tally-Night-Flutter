import 'dart:convert';

import 'package:cetele/core/backup/backup_manager.dart';
import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/features/history/history_providers.dart';
import 'package:cetele/features/statistics/statistics_calculator.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/backup_fixtures.dart';

void main() {
  group('13. tur: yedek import fuzz', () {
    test('BOM ve çevre boşluklarıyla geçerli yedek kabul edilir', () {
      final text = '\uFEFF  ${backupJson()}\n';
      expect(BackupManager.parseAndValidate(text), isNotNull);
    });

    test('bozuk girdiler reddedilir, çökme yok', () {
      for (final text in [
        '${backupJson()} artık',
        '{"version":1,"app":"cetele","players":null}',
        '{"version":1,"app":"cetele","players":[null]}',
        '{"version":1,"app":"cetele","players":[[1]]}',
        '{"version":NaN,"app":"cetele"}',
        '{"version":2,"app":"cetele"}',
        'null',
        '42',
        '"cetele"',
      ]) {
        expect(BackupManager.parseAndValidate(text), isNull, reason: text);
      }
    });

    test('aşırı büyük zaman damgaları reddedilir (tarih ekranı çökmez)', () {
      final hugeCreated = deepCopyBackup();
      (hugeCreated['sessions'] as List).first['createdAt'] = 9007199254740991;
      expect(BackupManager.parseAndValidate(backupJson(hugeCreated)), isNull);

      final hugeFinished = deepCopyBackup();
      (hugeFinished['sessions'] as List).first['finishedAt'] =
          4611686018427387904;
      expect(BackupManager.parseAndValidate(backupJson(hugeFinished)), isNull);

      final hugeUpdated = deepCopyBackup();
      (hugeUpdated['scores'] as List).first['updatedAt'] = 99999999999999;
      expect(BackupManager.parseAndValidate(backupJson(hugeUpdated)), isNull);

      // 2100 sınırı dahil kabul edilir.
      final atBound = deepCopyBackup();
      final session = (atBound['sessions'] as List).first;
      session['createdAt'] = 4102444800000;
      session['finishedAt'] = 4102444800000;
      expect(BackupManager.parseAndValidate(backupJson(atBound)), isNotNull);
    });

    test('boş linkedUid bağlı sayılmaz, import tekilliğe takılmaz', () async {
      final backup = deepCopyBackup();
      final players = backup['players'] as List;
      players[0]['linkedUid'] = '';
      players[0]['linkedUsername'] = 'hayalet';
      players[1]['linkedUid'] = '  ';
      players[1]['linkedCode'] = 'CT-XXXX';
      (backup['sessions'] as List).first['sharedOwnerUid'] = '';

      final parsed = BackupManager.parseAndValidate(backupJson(backup));
      expect(parsed, isNotNull);
      expect(parsed!.tables['players']![0]['linkedUid'], isNull);
      expect(parsed.tables['players']![0]['linkedUsername'], isNull);
      expect(parsed.tables['players']![1]['linkedCode'], isNull);
      expect(parsed.tables['sessions']!.first['sharedOwnerUid'], isNull);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      expect(await BackupManager.importJson(db, backupJson(backup)), isTrue);
      final rows = await db.select(db.players).get();
      expect(rows.every((p) => p.linkedUid == null), isTrue);
    });

    test('kimliksiz kullanıcı adı/kod temizlenir', () {
      final backup = deepCopyBackup();
      (backup['players'] as List).first['linkedUsername'] = 'sahipsiz';
      final parsed = BackupManager.parseAndValidate(backupJson(backup));
      expect(parsed!.tables['players']!.first['linkedUsername'], isNull);
    });

    test('yazma aşamasında patlayan import veriyi olduğu gibi bırakır',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      expect(await BackupManager.importJson(db, backupJson()), isTrue);
      final before = await BackupManager.exportJson(db);

      // Doğrulamayı atlayan yinelenen kimlikli belge: transaction geri
      // alınmalı, kısmi import olmamalı.
      final good = BackupManager.parseAndValidate(backupJson())!;
      final broken = BackupDocument({
        for (final entry in good.tables.entries)
          entry.key: entry.key == 'players'
              ? [...entry.value, entry.value.first]
              : entry.value,
      });
      expect(await BackupManager.importDocument(db, broken), isFalse);
      expect(await BackupManager.exportJson(db), before);
    });

    test('bilinmeyen oyun türü + bozuk config/meta geçmişi patlatmaz',
        () async {
      final backup = deepCopyBackup();
      final session = (backup['sessions'] as List).first;
      session['gameType'] = 'GELECEK_OYUN';
      session['configJson'] = ';;;===bozuk';
      (backup['rounds'] as List).first['metaJson'] = '{"yarim":';
      (backup['scores'] as List).first['breakdownJson'] = '[[[';

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      expect(await BackupManager.importJson(db, backupJson(backup)), isTrue);
      final repo = SessionRepository(db);
      final summaries = await repo.loadFinishedSummaries();
      expect(summaries, hasLength(1));
      final entries = [for (final s in summaries) FinishedSessionEntry(s)];
      expect(entries.single.winnerIds, isEmpty);
      final stats = computeStatistics(entries);
      expect(stats.totalGames, 1);
      expect(stats.mostPlayedType, isNull);
      // Aktif bilinmeyen tür ana ekrana sızmaz.
      final active = deepCopyBackup();
      (active['sessions'] as List).first['status'] = 'ACTIVE';
      (active['sessions'] as List).first['finishedAt'] = null;
      (active['sessions'] as List).first['gameType'] = 'GELECEK_OYUN';
      expect(await BackupManager.importJson(db, backupJson(active)), isTrue);
      expect(await repo.loadActiveSummaries(), isEmpty);
    });

    test('oyuncusuz bitmiş oyun ve int32 uç puanlar istatistiği patlatmaz',
        () async {
      final backup = deepCopyBackup();
      backup['sessionPlayers'] = [];
      backup['scores'] = [];
      backup['penalties'] = [];
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      expect(await BackupManager.importJson(db, backupJson(backup)), isTrue);
      final repo = SessionRepository(db);
      final entries = [
        for (final s in await repo.loadFinishedSummaries())
          FinishedSessionEntry(s),
      ];
      expect(entries.single.winnerIds, isEmpty);
      expect(computeStatistics(entries).uniquePlayers, 0);

      final extreme = deepCopyBackup();
      (extreme['scores'] as List).first['points'] = 2147483647;
      (extreme['penalties'] as List).first['points'] = -2147483648;
      expect(await BackupManager.importJson(db, backupJson(extreme)), isTrue);
      final extremeEntries = [
        for (final s in await repo.loadFinishedSummaries())
          FinishedSessionEntry(s),
      ];
      expect(computeStatistics(extremeEntries).totalGames, 1);
    });

    test('tablo boyutu sınırı aşan yedek reddedilir', () {
      final backup = deepCopyBackup();
      backup['players'] = [
        for (var i = 1; i <= 10001; i++) {'id': i, 'firstName': 'P$i'},
      ];
      backup['sessionPlayers'] = [];
      backup['scores'] = [];
      backup['penalties'] = [];
      expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
    });
  });

  group('13. tur: eski sürüm veri göçü', () {
    test('eksik opsiyonel alanlar güvenli varsayılanlara düşer', () {
      final backup = deepCopyBackup();
      backup['sessions'] = [
        {'id': 10, 'gameType': 'PISTI'},
      ];
      backup['rounds'] = [
        {'id': 1000, 'sessionId': 10, 'roundIndex': 0},
      ];
      final parsed = BackupManager.parseAndValidate(backupJson(backup));
      expect(parsed, isNotNull);
      final session = parsed!.tables['sessions']!.first;
      expect(session['status'], 'ACTIVE');
      expect(session['configJson'], '{}');
      // Paylaşım varsayılanı kapalı tarafta.
      expect(session['sharingEnabled'], false);
      expect(session['sharedOwnerUid'], isNull);
      expect(parsed.tables['rounds']!.first['metaJson'], '{}');
    });

    test('v5 şeması (senkron/bağlı oyuncu/paylaşım yok) açılır, veri korunur',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE players (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              first_name TEXT NOT NULL,
              last_name TEXT NOT NULL DEFAULT '',
              color_index INTEGER NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL,
              archived INTEGER NOT NULL DEFAULT 0
            );
            CREATE TABLE game_sessions (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              game_type TEXT NOT NULL,
              config_json TEXT NOT NULL DEFAULT '{}',
              status TEXT NOT NULL DEFAULT 'ACTIVE',
              created_at INTEGER NOT NULL,
              finished_at INTEGER
            );
            CREATE TABLE session_players (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              session_id INTEGER NOT NULL,
              player_id INTEGER NOT NULL,
              seat_order INTEGER NOT NULL,
              team_index INTEGER
            );
            CREATE TABLE rounds (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              session_id INTEGER NOT NULL,
              round_index INTEGER NOT NULL,
              meta_json TEXT NOT NULL DEFAULT '{}',
              note TEXT,
              created_at INTEGER NOT NULL
            );
            CREATE TABLE score_entries (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              round_id INTEGER NOT NULL,
              session_player_id INTEGER NOT NULL,
              points INTEGER NOT NULL,
              breakdown_json TEXT NOT NULL DEFAULT '{}',
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            );
            CREATE TABLE penalty_entries (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              round_id INTEGER NOT NULL,
              session_player_id INTEGER NOT NULL,
              type_key TEXT NOT NULL,
              label TEXT NOT NULL,
              points INTEGER NOT NULL,
              created_at INTEGER NOT NULL
            );
          ''');
          raw.execute("INSERT INTO players (id, first_name, created_at) VALUES "
              "(1, 'Ali', 1000), (2, 'Veli', 1000)");
          // Eski kayıt: config boş, meta boş.
          raw.execute("INSERT INTO game_sessions "
              "(id, game_type, config_json, status, created_at, finished_at) "
              "VALUES (10, 'PISTI', '', 'FINISHED', 1000, 2000)");
          raw.execute(
              'INSERT INTO session_players (id, session_id, player_id, seat_order) '
              'VALUES (100, 10, 1, 0), (101, 10, 2, 1)');
          raw.execute(
              "INSERT INTO rounds (id, session_id, round_index, meta_json, created_at) "
              "VALUES (1000, 10, 0, '', 1500)");
          raw.execute('INSERT INTO score_entries '
              '(id, round_id, session_player_id, points, created_at, updated_at) '
              'VALUES (2000, 1000, 100, 60, 1500, 1500), '
              '(2001, 1000, 101, 40, 1500, 1500)');
          raw.execute('PRAGMA user_version = 5;');
        },
      ));
      addTearDown(db.close);

      final repo = SessionRepository(db);
      final summaries = await repo.loadFinishedSummaries();
      expect(summaries, hasLength(1));
      expect(summaries.single.totalsByPlayerId, {1: 60, 2: 40});
      // Yeni sütunlar güvenli varsayılanlarla geldi.
      expect(summaries.single.session.sharingEnabled, isFalse);
      expect(summaries.single.session.sharedOwnerUid, isNull);
      expect(
        summaries.single.playersSeatOrder.every((p) => p.linkedUid == null),
        isTrue,
      );
      final snapshot = await repo.loadSnapshot(10);
      expect(snapshot, isNotNull);
      expect(snapshot!.config, isEmpty);
      expect(snapshot.rounds.single.meta, isEmpty);
      final entries = [FinishedSessionEntry(summaries.single)];
      expect(entries.single.winnerIds, {1});
      expect(computeStatistics(entries).totalGames, 1);
    });
  });

  group('13. tur: büyük veri performansı', () {
    test('1000 bitmiş + 10 aktif oyun: geçmiş/istatistik/ana ekran hızlı',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      const playerCount = 40;
      const finishedCount = 1000;
      const activeCount = 10;
      const roundsPerGame = 10;
      await db.batch((batch) {
        batch.insertAll(db.players, [
          for (var i = 1; i <= playerCount; i++)
            PlayersCompanion.insert(
              id: Value(i),
              firstName: 'Oyuncu$i',
              createdAt: 1000,
            ),
        ]);
        batch.insertAll(db.gameSessions, [
          for (var s = 1; s <= finishedCount + activeCount; s++)
            GameSessionsCompanion.insert(
              id: Value(s),
              gameType: 'PISTI',
              status: Value(s <= finishedCount ? 'FINISHED' : 'ACTIVE'),
              createdAt: 1000000 + s,
              finishedAt: Value(s <= finishedCount ? 2000000 + s : null),
            ),
        ]);
        batch.insertAll(db.sessionPlayers, [
          for (var s = 1; s <= finishedCount + activeCount; s++)
            for (var seat = 0; seat < 4; seat++)
              SessionPlayersCompanion.insert(
                id: Value(s * 10 + seat),
                sessionId: s,
                playerId: (s + seat) % playerCount + 1,
                seatOrder: seat,
              ),
        ]);
        batch.insertAll(db.rounds, [
          for (var s = 1; s <= finishedCount; s++)
            for (var r = 0; r < roundsPerGame; r++)
              RoundsCompanion.insert(
                id: Value(s * 100 + r),
                sessionId: s,
                roundIndex: r,
                createdAt: 1500000,
              ),
        ]);
        batch.insertAll(db.scoreEntries, [
          for (var s = 1; s <= finishedCount; s++)
            for (var r = 0; r < roundsPerGame; r++)
              for (var seat = 0; seat < 4; seat++)
                ScoreEntriesCompanion.insert(
                  id: Value(s * 1000 + r * 10 + seat),
                  roundId: s * 100 + r,
                  sessionPlayerId: s * 10 + seat,
                  points: seat + 1,
                  createdAt: 1500000,
                  updatedAt: 1500000,
                ),
        ]);
      });

      final repo = SessionRepository(db);
      final watch = Stopwatch()..start();
      final summaries = await repo.loadFinishedSummaries();
      final historyMs = watch.elapsedMilliseconds;
      expect(summaries, hasLength(finishedCount));
      expect(summaries.first.roundCount, roundsPerGame);
      // Her oyunda koltuk toplamları 10/20/30/40.
      expect(
        summaries.first.totalsByPlayerId.values.toSet(),
        {10, 20, 30, 40},
      );

      watch.reset();
      final entries = [for (final s in summaries) FinishedSessionEntry(s)];
      final stats = computeStatistics(entries);
      final statsMs = watch.elapsedMilliseconds;
      expect(stats.totalGames, finishedCount);
      expect(stats.totalRounds, finishedCount * roundsPerGame);
      expect(stats.uniquePlayers, playerCount);

      watch.reset();
      final active = await repo.loadActiveSummaries();
      final homeMs = watch.elapsedMilliseconds;
      expect(active, hasLength(activeCount));

      // Cömert eşik: patolojik yavaşlığı yakalar, flaky olmaz.
      // ignore: avoid_print
      print('13. tur perf: geçmiş ${historyMs}ms, istatistik ${statsMs}ms, '
          'ana ekran ${homeMs}ms');
      expect(historyMs, lessThan(10000));
      expect(statsMs, lessThan(10000));
      expect(homeMs, lessThan(10000));
    });
  });

  test('jsonEncode fixture tutarlılığı (fuzz temeli)', () {
    expect(jsonDecode(backupJson()), isA<Map<String, dynamic>>());
  });
}
