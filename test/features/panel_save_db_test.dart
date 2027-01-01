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
import 'package:cetele/l10n/generated/app_localizations.dart';

/// D1 kabul testi: her panelde Kaydet'e basılır, skor DB'den okunup
/// doğrulanır. Panel kablolaması (config okuma, motor çağrısı, meta)
/// bu testlerle kilitlenir.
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
  Harness(this.db, this.sessions, this.sessionId);
  final AppDatabase db;
  final SessionRepository sessions;
  final int sessionId;

  Future<SessionSnapshot> snapshot() async =>
      (await sessions.loadSnapshot(sessionId))!;
}

Future<Harness> startGame(
  WidgetTester tester, {
  required GameType type,
  required int playerCount,
  Map<String, String>? config,
  int seedZeroRounds = 0,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  final playerRepo = PlayerRepository(db.playerDao);
  for (var i = 1; i <= playerCount; i++) {
    await playerRepo.addPlayer('Player$i', '');
  }
  final sessions = SessionRepository(db);
  final (sessionId, _) = await sessions.createSession(
    gameType: type.storageKey,
    playersSeatOrder: [
      for (var i = 1; i <= playerCount; i++)
        PlayerRecord(id: i, firstName: 'Player$i'),
    ],
    config: config ?? GameDefinitions.defaultsFor(type),
    createdAt: 200,
  );
  if (seedZeroRounds > 0) {
    final snap0 = await sessions.loadSnapshot(sessionId);
    for (var i = 1; i <= seedZeroRounds; i++) {
      final roundId = await sessions.createRound(
          sessionId: sessionId,
          roundIndex: i,
          meta: {'section': 'el', 'takerSeat': '0'});
      await sessions.saveScores(
          roundId: roundId,
          sessionPlayerIdByPlayerId: snap0!.sessionPlayerIdByPlayerId,
          scoresByPlayerId: {for (var j = 1; j <= playerCount; j++) j: 0});
    }
  }
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      sessionRepositoryProvider.overrideWithValue(sessions),
    ],
    child: localized(GenericGameScreen(sessionId: sessionId)),
  ));
  await settle(tester);
  return Harness(db, sessions, sessionId);
}

Future<void> tapText(WidgetTester tester, String text, {int nth = 0}) async {
  final finder = find.text(text).at(nth);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester, 1);
}

/// [stepperIndex] numaralı stepper'ın + düğmesine [times] kez basar.
Future<void> tapStepper(
    WidgetTester tester, int stepperIndex, int times) async {
  for (var i = 0; i < times; i++) {
    final finder = find.text('+').at(stepperIndex);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
  }
  await settle(tester, 1);
}

Future<void> save(WidgetTester tester) async {
  final finder = find.text('Save Hand');
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  testWidgets('Batak eşli: takım hesabı DB ye yazılır', (tester) async {
    final h = await startGame(tester,
        type: GameType.batak,
        playerCount: 4,
        config: {
          ...GameDefinitions.defaultsFor(GameType.batak),
          'mode': 'esli'
        });
    await tapText(tester, 'Player1', nth: 1); // ihaleci (0=toplam kartı)
    // Eller 4,3,3,3 = 13; ihale 90, takım eli 7 < 9 battı.
    await tapStepper(tester, 0, 4);
    await tapStepper(tester, 1, 3);
    await tapStepper(tester, 2, 3);
    await tapStepper(tester, 3, 3);
    await save(tester);
    final snap = await h.snapshot();
    expect(snap.totalsByPlayerId, {1: -9, 2: 6, 3: -9, 4: 6});
    expect(snap.scoredRounds.single.meta['teams'], '1');
    expect(snap.scoredRounds.single.meta['bidder'], '1');
  });

  testWidgets('Batak koz maça sözlü: söz hesabı + kozOver DB ye yazılır',
      (tester) async {
    final h = await startGame(tester,
        type: GameType.batak,
        playerCount: 4,
        config: {
          ...GameDefinitions.defaultsFor(GameType.batak),
          'mode': 'koz_maca'
        });
    // Sözler varsayılan 3; eller 6,3,2,2 (söz stepper'ları önce gelir).
    await tapStepper(tester, 4, 6);
    await tapStepper(tester, 5, 3);
    await tapStepper(tester, 6, 2);
    await tapStepper(tester, 7, 2);
    await save(tester);
    final snap = await h.snapshot();
    // 6>=3+3 kozOver battı -30; 3 sözü yaptı 30; 2<3 battı -30.
    expect(snap.totalsByPlayerId, {1: -30, 2: 30, 3: -30, 4: -30});
    final meta = snap.scoredRounds.single.meta;
    expect(meta['contracts'], '1:3,2:3,3:3,4:3');
    expect(meta['kozSoz'], '1');
    expect(meta['trump'], 'spades');
  });

  testWidgets('King seçimli: bölüm seçimi + selector meta DB ye yazılır',
      (tester) async {
    final h = await startGame(tester, type: GameType.king, playerCount: 4);
    await tapText(tester, 'No Tricks (0/2)');
    await tapStepper(tester, 0, 13);
    await save(tester);
    final snap = await h.snapshot();
    expect(snap.totalsByPlayerId, {1: -650, 2: 0, 3: 0, 4: 0});
    final meta = snap.scoredRounds.single.meta;
    expect(meta['section'], 'el');
    expect(meta['selector'], '0');
  });

  testWidgets('King Tek Başına ignored: oyun biter, kazanan yazılır, skor yok',
      (tester) async {
    final h = await startGame(tester,
        type: GameType.king,
        playerCount: 4,
        seedZeroRounds: 4,
        config: {
          ...GameDefinitions.defaultsFor(GameType.king),
          'kingMode': 'fixed',
        });
    await tapStepper(tester, 0, 10);
    await tapStepper(tester, 1, 1);
    await tapStepper(tester, 2, 1);
    await tapStepper(tester, 3, 1);
    await save(tester);
    final snap = await h.snapshot();
    expect(snap.session.status, 'FINISHED');
    expect(snap.config[GameDefinitions.keyKingMadeWinner], '1');
    expect(snap.totalsByPlayerId, {1: 0, 2: 0, 3: 0, 4: 0});
    expect(snap.scoredRoundCount, 5);
    expect(snap.scoredRounds.last.meta['kingMade'], '1');
  });

  testWidgets('101 bitiren yok: deste bitimi herkes açmadı 202',
      (tester) async {
    final h = await startGame(tester, type: GameType.okey101, playerCount: 4);
    // Tehlikeli varsayılan yok: bitiren yok + durumlar açıkça seçilir.
    await tapText(tester, 'No finisher (tiles ran out)');
    for (var i = 0; i < 4; i++) {
      await tapText(tester, 'Did not open', nth: i);
    }
    await save(tester);
    final snap = await h.snapshot();
    expect(snap.totalsByPlayerId, {1: 202, 2: 202, 3: 202, 4: 202});
    expect(snap.scoredRounds.single.meta.containsKey('finisher'), isFalse);
  });

  testWidgets('101 eski oturum: pairsNotOpenRule yoksa multiplied 404',
      (tester) async {
    final config = {...GameDefinitions.defaultsFor(GameType.okey101)}
      ..remove('pairsNotOpenRule');
    final h = await startGame(tester,
        type: GameType.okey101, playerCount: 4, config: config);
    await tapText(tester, 'Player1', nth: 1); // bitiren (0=toplam kartı)
    // Diğer üç oyuncu çift açmadı.
    await tapText(tester, 'Did Not Open Pairs', nth: 0);
    await tapText(tester, 'Did Not Open Pairs', nth: 1);
    await tapText(tester, 'Did Not Open Pairs', nth: 2);
    await save(tester);
    final snap = await h.snapshot();
    expect(snap.totalsByPlayerId, {1: -101, 2: 404, 3: 404, 4: 404});
    expect(snap.scoredRounds.single.meta['finisher'], '1');
  });

  testWidgets('Klasik gösterge + eski eşli hesap DB ye yazılır',
      (tester) async {
    final config = {
      ...GameDefinitions.defaultsFor(GameType.okeyClassic),
      'mode': 'teams',
    }..remove('teamScoring');
    final h = await startGame(tester,
        type: GameType.okeyClassic, playerCount: 4, config: config);
    await tapText(tester, 'Player1', nth: 1); // bitiren (0=toplam kartı)
    await tapText(tester, 'Player2',
        nth: 2); // gösteren (0=toplam,1=bitiren çipleri)
    await save(tester);
    final snap = await h.snapshot();
    // Düşme 2 (eski: eş de düşer), gösterge 1 (rakip takım düşer).
    expect(snap.totalsByPlayerId, {1: -1, 2: -2, 3: -3, 4: -2});
    final meta = snap.scoredRounds.single.meta;
    expect(meta['finisher'], '1');
    expect(meta['indicator'], '2');
    expect(meta['dropProfile'], '2/4');
  });

  testWidgets('Tavla geleneksel: küp/pas yok, mars 2 puan', (tester) async {
    final h = await startGame(tester, type: GameType.tavla, playerCount: 2);
    expect(find.text('64'), findsNothing);
    expect(find.text('Pass (drop)'), findsNothing);
    await tapText(tester, 'Player1', nth: 1);
    await tapText(tester, 'Gammon');
    await save(tester);
    final snap = await h.snapshot();
    expect(snap.totalsByPlayerId, {1: 2, 2: 0});
    final meta = snap.scoredRounds.single.meta;
    expect(meta['type'], 'mars');
    expect(meta['cube'], '1');
    expect(meta.containsKey('deadCube'), isFalse);
  });

  testWidgets('Tavla eski oturum: üçlü açık, pas küp ile çarpılır',
      (tester) async {
    final h = await startGame(tester,
        type: GameType.tavla,
        playerCount: 2,
        config: const {'endMode': 'target', 'endValue': '5'});
    await tapText(tester, 'Player1', nth: 1);
    await tapText(tester, 'Pass (drop)');
    await tapText(tester, '4');
    await save(tester);
    final snap = await h.snapshot();
    expect(snap.totalsByPlayerId, {1: 4, 2: 0});
    final meta = snap.scoredRounds.single.meta;
    expect(meta['type'], 'drop');
    expect(meta['cube'], '4');
  });

  testWidgets('Küt: görev takibi + Kaydet yazarken etkinleşir', (tester) async {
    final h = await startGame(tester,
        type: GameType.kut,
        playerCount: 4,
        config: const {
          'series': '1',
          'tasks': 'one_triple_set,one_triple_run',
          'mode': 'SELECTABLE',
          'firstSpeaker': '1',
          'islerPenalty': '25',
          'speakerBonus': 'false',
        });
    await tapText(tester, '1 Triple Set');
    await tapText(tester, 'Enter Scores');
    for (var i = 0; i < 4; i++) {
      await tester.enterText(find.byType(TextField).at(i), '${(i + 1) * 10}');
      await tester.pump();
    }
    await tapText(tester, 'Save round');
    final snap = await h.snapshot();
    expect(snap.totalsByPlayerId, {1: 10, 2: 20, 3: 30, 4: 40});
    expect(snap.scoredRounds.single.meta['task'], 'one_triple_set');
    // Tur sonucu tam ekran; sonraki elde oynanan görev işaretli, final kilitli.
    await tester.scrollUntilVisible(find.text('Next Game'), 200);
    await tapText(tester, 'Next Game');
    expect(find.text('1 Triple Run'), findsOneWidget);
    expect(find.text('Finish From Hand'), findsOneWidget);
  });

  testWidgets('Pişti: geçerli el + Android sides meta DB ye yazılır',
      (tester) async {
    final h = await startGame(tester, type: GameType.pisti, playerCount: 2);
    // Taraf 0: as 4, vale 4, sinek2, en çok kart = 13.
    await tapStepper(tester, 2, 4);
    await tapStepper(tester, 3, 4);
    await tester.tap(find.byType(Checkbox).at(0));
    await tester.pump();
    await tester.tap(find.byType(Checkbox).at(2));
    await tester.pump();
    // Taraf 1: karo10 = 3. Toplam 16.
    await tester.tap(find.byType(Checkbox).at(4));
    await settle(tester, 1);
    await save(tester);
    final snap = await h.snapshot();
    expect(snap.totalsByPlayerId, {1: 13, 2: 3});
    expect(snap.scoredRounds.single.meta['sides'],
        'side0=0:0:4:4:1:0:1:cards:null|side1=0:0:0:0:0:1:0:cards:null');
  });
}
