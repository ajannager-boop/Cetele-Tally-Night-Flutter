import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/features/game/generic_game_screen.dart';
import 'package:cetele/features/game/panels/kut_panel.dart';
import 'package:cetele/features/result/result_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

/// D3-B: Küt tur sonucu + bitiş, rövanş, sonuç ekranı geri al,
/// çıkış onayı (Android KutResultScreen/KutFinishScreen paritesi).

const players = [
  PlayerRecord(id: 1, firstName: 'Ada'),
  PlayerRecord(id: 2, firstName: 'Bora'),
  PlayerRecord(id: 3, firstName: 'Cem'),
  PlayerRecord(id: 4, firstName: 'Deniz'),
];

Map<String, String> kutConfig(String tasks) => {
      'mode': 'SELECTABLE',
      'series': '1',
      'tasks': tasks,
      'firstSpeaker': '1',
      'islerPenalty': '25',
      'speakerBonus': 'false',
      'speakerBonusPoints': '50',
    };

Widget localized(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

Future<void> settle(WidgetTester tester, [int repetitions = 3]) async {
  for (var i = 0; i < repetitions; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }
}

class Harness {
  Harness(this.db, this.sessions, this.sessionId, this.mapping);
  final AppDatabase db;
  final SessionRepository sessions;
  final int sessionId;
  final Map<int, int> mapping;

  Future<SessionSnapshot> snapshot([int? id]) async =>
      (await sessions.loadSnapshot(id ?? sessionId))!;

  Future<void> seedRound(int index, String task, Map<int, int> scores) async {
    final roundId = await sessions.createRound(
        sessionId: sessionId,
        roundIndex: index,
        meta: {'task': task, 'speaker': '1', 'mode': 'SELECTABLE'});
    await sessions.saveScores(
        roundId: roundId,
        sessionPlayerIdByPlayerId: mapping,
        scoresByPlayerId: scores);
  }
}

Future<Harness> createKut(WidgetTester tester, String tasks) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  final playerRepo = PlayerRepository(db.playerDao);
  for (final p in players) {
    await playerRepo.addPlayer(p.firstName, '');
  }
  final sessions = SessionRepository(db);
  final (sessionId, mapping) = await sessions.createSession(
    gameType: GameType.kut.storageKey,
    playersSeatOrder: players,
    config: kutConfig(tasks),
    createdAt: 200,
  );
  return Harness(db, sessions, sessionId, mapping);
}

Future<void> pumpScreen(WidgetTester tester, Harness h, Widget screen) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(h.db),
      sessionRepositoryProvider.overrideWithValue(h.sessions),
    ],
    child: localized(screen),
  ));
  await settle(tester);
}

Future<void> enterScores(WidgetTester tester, List<int> scores) async {
  for (var i = 0; i < scores.length; i++) {
    await tester.enterText(find.byType(TextField).at(i), '${scores[i]}');
    await tester.pump();
  }
}

Future<void> tapSave(WidgetTester tester) async {
  final finder = find.text('Save round');
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

/// Bitmiş Küt oturumu: tek görev + final eli oynanmış, FINISHED.
Future<Harness> finishedKut(WidgetTester tester) async {
  final h = await createKut(tester, 'one_triple_set');
  await h.seedRound(1, 'one_triple_set', {1: 10, 2: 20, 3: 30, 4: 40});
  await h.seedRound(2, 'final_round', {1: 5, 2: 15, 3: 25, 4: 35});
  await h.sessions.finishSession(h.sessionId);
  return h;
}

void main() {
  test('kutAllTasksPlayed: final dahil tüm görevler gerekir', () {
    final config = kutConfig('one_triple_set,one_triple_run');
    expect(kutAllTaskKeys(config),
        ['one_triple_set', 'one_triple_run', 'final_round']);
    expect(
        kutAllTasksPlayed(config, [
          {'task': 'one_triple_set'},
          {'task': 'one_triple_run'},
        ]),
        isFalse);
    expect(
        kutAllTasksPlayed(config, [
          {'task': 'one_triple_set'},
          {'task': 'one_triple_run'},
          {'task': 'final_round'},
        ]),
        isTrue);
    // Seri varsayılanı: 11 görev + final.
    expect(kutAllTaskKeys(const {'series': '1'}).length, 12);
  });

  testWidgets(
      'Küt tur sonucu: el sonrası görev/puan/toplam/sıralama, '
      'sonraki el', (tester) async {
    final h = await createKut(tester, 'one_triple_set,one_triple_run');
    await pumpScreen(tester, h, GenericGameScreen(sessionId: h.sessionId));

    await tester.tap(find.text('1 Triple Set'));
    await settle(tester, 1);
    await tester.tap(find.text('Enter Scores'));
    await settle(tester, 1);
    await enterScores(tester, [40, 10, 30, 20]);
    await tapSave(tester);

    // Tur sonucu görünümü: görev, kırılım, tur puanı + toplam, sıralama
    // (en düşük toplam önde: Bora 10 birinci).
    expect(find.text('Round Result'), findsOneWidget);
    expect(find.text('Game 1 / 3'), findsOneWidget);
    expect(find.text('Task: 1 Triple Set'), findsOneWidget);
    expect(find.text('Remaining 10 + Penalty 0'), findsOneWidget);
    expect(find.text('Bora'), findsWidgets);
    final snap = await h.snapshot();
    expect(snap.session.status, 'ACTIVE');
    expect(snap.totalsByPlayerId, {1: 40, 2: 10, 3: 30, 4: 20});

    await tester.tap(find.text('Next Game'));
    await settle(tester);
    expect(find.text('Round Result'), findsNothing);
    // Sonraki el: oynanan görev işaretli, diğeri seçilebilir, final kilitli
    // olarak listede görünür (Android görev listesi).
    expect(find.text('1 Triple Run'), findsOneWidget);
    expect(find.text('Finish From Hand'), findsOneWidget);
  });

  testWidgets(
      'Küt bitişi: tüm görevler bitince FINISHED + kazanan + '
      'geçmişe düşer', (tester) async {
    final h = await createKut(tester, 'one_triple_set');
    await h.seedRound(1, 'one_triple_set', {1: 10, 2: 20, 3: 30, 4: 40});
    await pumpScreen(tester, h, GenericGameScreen(sessionId: h.sessionId));

    // Final eli açıldı.
    await tester.tap(find.text('Finish From Hand'));
    await settle(tester, 1);
    await tester.tap(find.text('Enter Scores'));
    await settle(tester, 1);
    await enterScores(tester, [5, 5, 5, 5]);
    await tapSave(tester);

    final snap = await h.snapshot();
    expect(snap.session.status, 'FINISHED');
    expect(snap.totalsByPlayerId, {1: 15, 2: 25, 3: 35, 4: 45});
    final finished = await h.sessions.loadFinishedSessions();
    expect(finished.map((s) => s.id), contains(h.sessionId));

    // Sonuç ekranı: kazanan adı + final tablosu, erken bitiş notu yok.
    expect(find.byType(ResultScreen), findsOneWidget);
    expect(find.text('Winner'), findsOneWidget);
    expect(find.text('Ada'), findsWidgets);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('This game ended early.'), findsNothing);
  });

  testWidgets('Küt erken bitirme: tur sonucundan Şimdi bitir onaylı',
      (tester) async {
    final h = await createKut(tester, 'one_triple_set,one_triple_run');
    await pumpScreen(tester, h, GenericGameScreen(sessionId: h.sessionId));
    await tester.tap(find.text('1 Triple Set'));
    await settle(tester, 1);
    await tester.tap(find.text('Enter Scores'));
    await settle(tester, 1);
    await enterScores(tester, [10, 20, 30, 40]);
    await tapSave(tester);
    expect(find.text('Round Result'), findsOneWidget);

    await tester.tap(find.text('Finish Game'));
    await settle(tester);
    expect(find.text('Finish this game?'), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.text('Finish')));
    await settle(tester);

    final snap = await h.snapshot();
    expect(snap.session.status, 'FINISHED');
    expect(find.byType(ResultScreen), findsOneWidget);
    expect(find.text('This game ended early.'), findsOneWidget);
    expect(find.text('Winner'), findsOneWidget);
  });

  testWidgets('Rövanş: sonuç ekranından aynı oyuncu/config ile yeni oturum',
      (tester) async {
    final h = await finishedKut(tester);
    await pumpScreen(tester, h, ResultScreen(sessionId: h.sessionId));
    expect(find.text('Winner'), findsOneWidget);

    await tester.tap(find.text('New Game with Same Players'));
    await settle(tester);
    // Rövanş doğrudan oyun açmaz: ön-dolu kurulum akışı (madde 11).
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Continue'));
      await settle(tester, 1);
    }
    await tester.tap(find.text('Start Game'));
    await settle(tester);

    expect(find.byType(GenericGameScreen), findsOneWidget);
    // Oyun ekranı açıkken DB sorguları gerçek async'te koşar.
    final active =
        await tester.runAsync(() => h.sessions.loadActiveSummaries());
    expect(active!.length, 1);
    final newId = active.single.session.id;
    expect(newId, isNot(h.sessionId));
    final fresh = await tester.runAsync(() => h.snapshot(newId));
    expect(fresh!.session.status, 'ACTIVE');
    expect(fresh.scoredRoundCount, 0);
    expect(fresh.playersSeatOrder.map((p) => p.id), [1, 2, 3, 4]);
    expect(fresh.config['tasks'], 'one_triple_set');
    // Eski oturum bitmiş olarak geçmişte kalır.
    final old = await tester.runAsync(() => h.snapshot());
    expect(old!.session.status, 'FINISHED');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'Sonuç geri al (Küt): son el geri alınır, oturum ACTIVE, '
      'skorlar forma döner', (tester) async {
    final h = await finishedKut(tester);
    await pumpScreen(tester, h, ResultScreen(sessionId: h.sessionId));

    await tester.tap(find.text('Undo'));
    await settle(tester);

    final snap = await h.snapshot();
    expect(snap.session.status, 'ACTIVE');
    expect(snap.scoredRoundCount, 1);
    expect(snap.totalsByPlayerId, {1: 10, 2: 20, 3: 30, 4: 40});
    expect(find.byType(GenericGameScreen), findsOneWidget);
    // Geri alınan skorlar doğrudan puan adımında formda.
    expect(find.text('Score Entry'), findsOneWidget);
    final fields = tester.widgetList<TextField>(find.byType(TextField)).take(4);
    expect(fields.map((f) => f.controller!.text), ['5', '15', '25', '35']);
  });

  testWidgets(
      'Sonuç geri al (King Made erken bitiş): oturum ACTIVE, '
      'kazanan meta temizlenir', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final playerRepo = PlayerRepository(db.playerDao);
    for (final p in players) {
      await playerRepo.addPlayer(p.firstName, '');
    }
    final sessions = SessionRepository(db);
    final (sessionId, mapping) = await sessions.createSession(
      gameType: GameType.king.storageKey,
      playersSeatOrder: players,
      config: {
        ...GameDefinitions.defaultsFor(GameType.king),
        'kingMadeRule': 'ignored',
        GameDefinitions.keyKingMadeWinner: '1',
      },
      createdAt: 200,
    );
    for (var i = 1; i <= 4; i++) {
      final roundId = await sessions.createRound(
          sessionId: sessionId,
          roundIndex: i,
          meta: {'section': 'el', 'takerSeat': '0'});
      await sessions.saveScores(
          roundId: roundId,
          sessionPlayerIdByPlayerId: mapping,
          scoresByPlayerId: {1: 0, 2: 0, 3: 0, 4: 0});
    }
    // King Made eli: skor yazılmaz, kingMade meta'sı ile tanınır.
    await sessions.createRound(sessionId: sessionId, roundIndex: 5, meta: {
      'section': 'koz',
      'kingMade': '1',
      'counts': '1:10,2:1,3:1,4:1',
    });
    await sessions.finishSession(sessionId);
    final h = Harness(db, sessions, sessionId, mapping);

    await pumpScreen(tester, h, ResultScreen(sessionId: sessionId));
    expect(find.text('King made! Game over.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);

    final snap = await h.snapshot();
    expect(snap.session.status, 'ACTIVE');
    expect(snap.scoredRoundCount, 4);
    expect(snap.config.containsKey(GameDefinitions.keyKingMadeWinner), isFalse);
    expect(find.byType(GenericGameScreen), findsOneWidget);
  });

  testWidgets('Çıkış onayı: aktif Küt oyunundan geri çıkış onay ister',
      (tester) async {
    final h = await createKut(tester, 'one_triple_set');
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        sessionRepositoryProvider.overrideWithValue(h.sessions),
      ],
      child: localized(Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) =>
                          GenericGameScreen(sessionId: h.sessionId))),
              child: const Text('Open game'),
            ),
          ),
        ),
      )),
    ));
    await settle(tester);
    await tester.tap(find.text('Open game'));
    await settle(tester);
    expect(find.byType(KutPanel), findsOneWidget);

    // Geri: onay dialogu, Vazgeç oyunda tutar.
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Leave the game?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.byType(KutPanel), findsOneWidget);

    // Geri + Çık: ana sayfaya döner, oyun ACTIVE kalır.
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('Leave'));
    await settle(tester);
    expect(find.text('Open game'), findsOneWidget);
    expect((await h.snapshot()).session.status, 'ACTIVE');
  });
}
