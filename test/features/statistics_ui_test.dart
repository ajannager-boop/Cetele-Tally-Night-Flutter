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
import 'package:cetele/features/history/history_providers.dart';
import 'package:cetele/features/statistics/statistics_calculator.dart';
import 'package:cetele/features/statistics/statistics_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

/// Localization'lı bir MaterialApp sarıcı.
Widget localized(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

/// Sabit süreli pompalama (stream/future ekranları için).
Future<void> settle(WidgetTester tester, [int repetitions = 4]) async {
  for (var i = 0; i < repetitions; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }
}

void main() {
  testWidgets('istatistik yönü UI: Batak en iyi 120, 101 en iyi 300', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final playerRepo = PlayerRepository(db.playerDao);
    for (var i = 1; i <= 3; i++) {
      await playerRepo.addPlayer('Player$i', '');
    }
    final players = [
      const PlayerRecord(id: 1, firstName: 'Player1'),
      const PlayerRecord(id: 2, firstName: 'Player2'),
      const PlayerRecord(id: 3, firstName: 'Player3'),
    ];

    final sessions = SessionRepository(db);

    // Batak: yüksek kazanır → en iyi max = 120
    final (batakId, batakMembers) = await sessions.createSession(
      gameType: GameType.batak.storageKey,
      playersSeatOrder: players,
      config: GameDefinitions.defaultsFor(GameType.batak),
      createdAt: 100,
    );
    final batakRound = await sessions.createRound(
        sessionId: batakId, roundIndex: 1, createdAt: 101);
    await sessions.saveScores(
      roundId: batakRound,
      sessionPlayerIdByPlayerId: batakMembers,
      scoresByPlayerId: const {1: 120, 2: 40, 3: -20},
      timestamp: 102,
    );
    await sessions.finishSession(batakId, timestamp: 103);

    // 101: düşük kazanır → en iyi min = 300
    final (okeyId, okeyMembers) = await sessions.createSession(
      gameType: GameType.okey101.storageKey,
      playersSeatOrder: players,
      config: GameDefinitions.defaultsFor(GameType.okey101),
      createdAt: 200,
    );
    final okeyRound = await sessions.createRound(
        sessionId: okeyId, roundIndex: 1, createdAt: 201);
    await sessions.saveScores(
      roundId: okeyRound,
      sessionPlayerIdByPlayerId: okeyMembers,
      scoresByPlayerId: const {1: 300, 2: 500, 3: 700},
      timestamp: 202,
    );
    await sessions.finishSession(okeyId, timestamp: 203);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sessionRepositoryProvider.overrideWithValue(sessions),
      ],
      child: localized(const StatisticsScreen()),
    ));
    await settle(tester);

    expect(find.textContaining('best 120'), findsWidgets);
    expect(find.textContaining('best 300'), findsWidgets);
    expect(find.textContaining('worst -20'), findsWidgets);
    expect(find.textContaining('worst 700'), findsWidgets);
  });

  test('özel oyun başlangıç ofseti istatistiğe eklenir', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final playerRepo = PlayerRepository(db.playerDao);
    await playerRepo.addPlayer('Ada', '');
    await playerRepo.addPlayer('Bora', '');

    final sessions = SessionRepository(db);
    final (sessionId, members) = await sessions.createSession(
      gameType: GameType.custom.storageKey,
      playersSeatOrder: const [
        PlayerRecord(id: 1, firstName: 'Ada'),
        PlayerRecord(id: 2, firstName: 'Bora'),
      ],
      config: const {'start': '50', 'endMode': 'free', 'winnerHigh': 'true'},
      createdAt: 1,
    );
    final roundId = await sessions.createRound(
        sessionId: sessionId, roundIndex: 1, createdAt: 2);
    await sessions.saveScores(
      roundId: roundId,
      sessionPlayerIdByPlayerId: members,
      scoresByPlayerId: const {1: 30, 2: 10},
      timestamp: 3,
    );
    await sessions.finishSession(sessionId, timestamp: 4);

    final snapshot = await sessions.loadSnapshot(sessionId);
    final summary = computeStatistics([
      FinishedSessionEntry(session: snapshot!.session, snapshot: snapshot),
    ]);
    final type = summary.types.single;
    expect(type.best, 80); // 30 + 50
    expect(type.worst, 60); // 10 + 50
    expect(type.average, 70.0);
    expect(summary.totalGames, 1);
    expect(summary.totalRounds, 1);
    expect(summary.uniquePlayers, 2);
    expect(summary.mostPlayedType, GameType.custom);
  });

  test('galibiyet ve oynanan sayıları doğru hesaplanır', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final playerRepo = PlayerRepository(db.playerDao);
    await playerRepo.addPlayer('Ada', '');
    await playerRepo.addPlayer('Bora', '');

    const players = [
      PlayerRecord(id: 1, firstName: 'Ada'),
      PlayerRecord(id: 2, firstName: 'Bora'),
    ];
    final sessions = SessionRepository(db);

    // 1. oyun: Ada kazanır (Pişti, yüksek)
    final (firstId, firstMembers) = await sessions.createSession(
      gameType: GameType.pisti.storageKey,
      playersSeatOrder: players,
      config: GameDefinitions.defaultsFor(GameType.pisti),
      createdAt: 10,
    );
    final firstRound = await sessions.createRound(
        sessionId: firstId, roundIndex: 1, createdAt: 11);
    await sessions.saveScores(
      roundId: firstRound,
      sessionPlayerIdByPlayerId: firstMembers,
      scoresByPlayerId: const {1: 50, 2: 30},
      timestamp: 12,
    );
    await sessions.finishSession(firstId, timestamp: 13);

    // 2. oyun: Bora kazanır
    final (secondId, secondMembers) = await sessions.createSession(
      gameType: GameType.pisti.storageKey,
      playersSeatOrder: players,
      config: GameDefinitions.defaultsFor(GameType.pisti),
      createdAt: 20,
    );
    final secondRound = await sessions.createRound(
        sessionId: secondId, roundIndex: 1, createdAt: 21);
    await sessions.saveScores(
      roundId: secondRound,
      sessionPlayerIdByPlayerId: secondMembers,
      scoresByPlayerId: const {1: 20, 2: 60},
      timestamp: 22,
    );
    await sessions.finishSession(secondId, timestamp: 23);

    final entries = <FinishedSessionEntry>[];
    for (final session in await sessions.loadFinishedSessions()) {
      final snap = await sessions.loadSnapshot(session.id);
      entries.add(FinishedSessionEntry(session: snap!.session, snapshot: snap));
    }
    final summary = computeStatistics(entries);

    expect(summary.totalGames, 2);
    final ada = summary.players.firstWhere((p) => p.player.id == 1);
    final bora = summary.players.firstWhere((p) => p.player.id == 2);
    expect(ada.wins, 1);
    expect(ada.played, 2);
    expect(bora.wins, 1);
    expect(bora.played, 2);
    expect(summary.mostPlayedType, GameType.pisti);
  });
}
