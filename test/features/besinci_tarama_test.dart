import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

void main() {
  group('geçmiş özet sorgusu', () {
    late AppDatabase db;
    late SessionRepository repo;
    late PlayerRecord ada;
    late PlayerRecord bora;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = SessionRepository(db);
      final adaId = await db.playerDao.insertPlayer(
          PlayersCompanion.insert(firstName: 'Ada', createdAt: 1));
      final boraId = await db.playerDao.insertPlayer(
          PlayersCompanion.insert(firstName: 'Bora', createdAt: 2));
      ada = PlayerRecord(id: adaId, firstName: 'Ada');
      bora = PlayerRecord(id: boraId, firstName: 'Bora');
    });
    tearDown(() => db.close());

    Future<int> finishedGame(int finishedAt, int adaScore) async {
      final (sessionId, members) = await repo.createSession(
        gameType: 'PISTI',
        playersSeatOrder: [ada, bora],
        config: const {'mode': 'single'},
        createdAt: finishedAt - 10,
      );
      final round = await repo.createRound(
          sessionId: sessionId, roundIndex: 1, createdAt: finishedAt - 9);
      await repo.saveScores(
        roundId: round,
        sessionPlayerIdByPlayerId: members,
        scoresByPlayerId: {ada.id: adaScore, bora.id: 10},
        timestamp: finishedAt - 8,
      );
      await repo.addPenalty(
        roundId: round,
        sessionPlayerId: members[bora.id]!,
        typeKey: 'custom_preset',
        label: 'Ceza',
        points: -4,
        timestamp: finishedAt - 7,
      );
      await repo.createRound(
          sessionId: sessionId, roundIndex: 2, createdAt: finishedAt - 6);
      await repo.finishSession(sessionId, timestamp: finishedAt);
      return sessionId;
    }

    test('özet toplamları snapshot ile aynı (skor + ceza), el sayısı tam',
        () async {
      final id = await finishedGame(100, 20);
      final summary = (await repo.loadFinishedSummaries()).single;
      final snapshot = await repo.loadSnapshot(id);
      expect(summary.totalsByPlayerId, snapshot!.totalsByPlayerId);
      expect(summary.totalsByPlayerId, {ada.id: 20, bora.id: 6});
      expect(summary.roundCount, snapshot.rounds.length);
      expect(summary.playersSeatOrder.map((p) => p.id), [ada.id, bora.id]);
      expect(summary.config, {'mode': 'single'});
    });

    test('sayfalama: limit/offset bitiş sırasını korur, aktif oyun girmez',
        () async {
      final first = await finishedGame(100, 1);
      final second = await finishedGame(200, 2);
      final third = await finishedGame(300, 3);
      await repo.createSession(
        gameType: 'PISTI',
        playersSeatOrder: [ada, bora],
        config: const {},
        createdAt: 400,
      );
      final all = await repo.loadFinishedSummaries();
      expect(all.map((s) => s.session.id), [third, second, first]);
      final page1 = await repo.loadFinishedSummaries(limit: 2);
      expect(page1.map((s) => s.session.id), [third, second]);
      final page2 = await repo.loadFinishedSummaries(limit: 2, offset: 2);
      expect(page2.map((s) => s.session.id), [first]);
      expect(await repo.loadFinishedSummaries(limit: 2, offset: 9), isEmpty);
    });
  });

  group('metinler', () {
    test('EN çoğullar tekil/çoğul doğru', () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      expect(en.kutCustomSelectedCount(1), '1 task selected');
      expect(en.kutCustomSelectedCount(3), '3 tasks selected');
      expect(en.tavlaPointsFormat(1), '+1 point');
      expect(en.tavlaPointsFormat(2), '+2 points');
      expect(en.backupImportSummary(1, 1, 0, 1),
          'Backup contains 1 player, 1 game (0 in progress), and 1 round record.');
      expect(en.backupImportSummary(2, 3, 1, 4),
          'Backup contains 2 players, 3 games (1 in progress), and 4 round records.');
    });

    test('TR cümle üslubu siz (Android paritesi)', () async {
      final tr = await AppLocalizations.delegate.load(const Locale('tr'));
      expect(tr.accountGuestTitle, 'Hesapsız kullanıyorsunuz');
      expect(tr.tagInvitedYou('Ada'), 'Ada sizi bir oyuna etiketledi');
      expect(tr.sharingOwnerNote, contains('yalnız siz girersiniz'));
    });

    test('ARB anahtarları EN/TR birebir ve ölü anahtar yok', () {
      Map<String, dynamic> arb(String path) =>
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      final en = arb('lib/l10n/app_en.arb');
      final tr = arb('lib/l10n/app_tr.arb');
      final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
      final trKeys = tr.keys.where((k) => !k.startsWith('@')).toSet();
      expect(enKeys, trKeys);
      final sources = StringBuffer();
      for (final dir in ['lib', 'test']) {
        for (final file in Directory(dir).listSync(recursive: true)) {
          if (file is File &&
              file.path.endsWith('.dart') &&
              !file.path.contains('l10n/generated')) {
            sources.write(file.readAsStringSync());
          }
        }
      }
      final src = sources.toString();
      final dead = [
        for (final key in enKeys)
          if (!RegExp('\\b$key\\b').hasMatch(src)) key,
      ];
      expect(dead, isEmpty, reason: 'Ölü ARB anahtarları: $dead');
    });
  });
}
