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
import 'package:cetele/l10n/generated/app_localizations.dart';

/// Küt oturum config'i (kurulum ekranının yazdığı varsayılanlar; §4.1).
const Map<String, String> kutConfig = {
  'mode': 'SELECTABLE',
  'series': '1',
  'firstSpeaker': '1',
  'islerPenalty': '25',
  'speakerBonus': 'false',
  'speakerBonusPoints': '50',
};

/// Localization'lı bir MaterialApp sarıcı: AppLocalizations.of(context)!
/// çağrıları widget testlerinde null dönmesin diye gerekli.
Widget localized(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

/// Stream'li ekranlarda pumpAndSettle sonsuz döngüye girebilir;
/// repo testlerinde kullanılan sabit süreli pompalama desenini uygular.
Future<void> settle(WidgetTester tester, [int repetitions = 3]) async {
  for (var i = 0; i < repetitions; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }
}

void main() {
  testWidgets('Küt paneli render edilir (GenericGameScreen KUT)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final playerRepo = PlayerRepository(db.playerDao);
    for (var i = 1; i <= 4; i++) {
      await playerRepo.addPlayer('Player$i', '');
    }

    final sessions = SessionRepository(db);
    final (sessionId, _) = await sessions.createSession(
      gameType: GameType.kut.storageKey,
      playersSeatOrder: [
        PlayerRecord(id: 1, firstName: 'Player1'),
        PlayerRecord(id: 2, firstName: 'Player2'),
        PlayerRecord(id: 3, firstName: 'Player3'),
        PlayerRecord(id: 4, firstName: 'Player4'),
      ],
      config: kutConfig,
      createdAt: 200,
    );

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sessionRepositoryProvider.overrideWithValue(sessions),
      ],
      child: localized(GenericGameScreen(sessionId: sessionId)),
    ));
    await settle(tester);

    // Küt paneli ve round etiketi render edilir
    expect(find.byType(KutPanel), findsOneWidget);
    // Tur hapı panelde; jenerik "Hand X / Y" başlığı tekrarlanmaz.
    expect(find.textContaining('Game 1 /'), findsOneWidget);
    expect(find.textContaining('Hand 1 /'), findsNothing);
  });

  test('Küt undo boş sessionda null döner', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final playerRepo = PlayerRepository(db.playerDao);
    for (var i = 1; i <= 3; i++) {
      await playerRepo.addPlayer('Player$i', '');
    }

    final sessions = SessionRepository(db);
    final (sessionId, _) = await sessions.createSession(
      gameType: GameType.kut.storageKey,
      playersSeatOrder: [
        PlayerRecord(id: 1, firstName: 'Player1'),
        PlayerRecord(id: 2, firstName: 'Player2'),
        PlayerRecord(id: 3, firstName: 'Player3'),
      ],
      config: kutConfig,
      createdAt: 200,
    );

    // Puansız sessionda undo yapılamaz
    expect(await sessions.undoLatestKutRound(sessionId), isNull);
  });

  test('Küt undo skorları siler, eli ve cezaları korur', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final playerRepo = PlayerRepository(db.playerDao);
    for (var i = 1; i <= 3; i++) {
      await playerRepo.addPlayer('Player$i', '');
    }

    final sessions = SessionRepository(db);
    final (sessionId, memberIds) = await sessions.createSession(
      gameType: GameType.kut.storageKey,
      playersSeatOrder: [
        PlayerRecord(id: 1, firstName: 'Player1'),
        PlayerRecord(id: 2, firstName: 'Player2'),
        PlayerRecord(id: 3, firstName: 'Player3'),
      ],
      config: kutConfig,
      createdAt: 200,
    );

    final roundId = await sessions.createRound(
      sessionId: sessionId,
      roundIndex: 0,
      meta: const {
        'task': 'g107',
        'speaker': '1',
        'mode': 'SELECTABLE',
        'speakerOutcome': 'opened',
      },
      createdAt: 201,
    );
    await sessions.saveScores(
      roundId: roundId,
      sessionPlayerIdByPlayerId: memberIds,
      scoresByPlayerId: const {1: 120, 2: 80, 3: 40},
      timestamp: 202,
    );
    // İş cezası (isler_atma) undo sonrası da kalır; konuşan bonusu silinir
    await sessions.addPenalty(
      roundId: roundId,
      sessionPlayerId: memberIds[2]!,
      typeKey: 'isler_atma',
      label: 'İş',
      points: -25,
      timestamp: 203,
    );
    await sessions.addPenalty(
      roundId: roundId,
      sessionPlayerId: memberIds[1]!,
      typeKey: 'speaker_bonus',
      label: 'Bonus',
      points: 50,
      timestamp: 204,
    );

    var snapshot = await sessions.loadSnapshot(sessionId);
    expect(snapshot?.scoredRoundCount, 1);
    expect(snapshot?.totalsByPlayerId, {1: 170, 2: 55, 3: 40});

    final undone = await sessions.undoLatestKutRound(sessionId);
    expect(undone, isNotNull);

    snapshot = await sessions.loadSnapshot(sessionId);
    // Skorlar ve konuşan bonusu silindi; el ve iş cezası korundu
    expect(snapshot?.scoredRoundCount, 0);
    expect(snapshot?.rounds, hasLength(1));
    expect(snapshot?.rounds.first.meta['task'], 'g107');
    expect(snapshot?.totalsByPlayerId, {1: 0, 2: -25, 3: 0});
  });

  test('Küt bitişinde en düşük toplam kazanır', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final playerRepo = PlayerRepository(db.playerDao);
    for (var i = 1; i <= 4; i++) {
      await playerRepo.addPlayer('Player$i', '');
    }

    final sessions = SessionRepository(db);
    final (sessionId, memberIds) = await sessions.createSession(
      gameType: GameType.kut.storageKey,
      playersSeatOrder: [
        PlayerRecord(id: 1, firstName: 'Player1'),
        PlayerRecord(id: 2, firstName: 'Player2'),
        PlayerRecord(id: 3, firstName: 'Player3'),
        PlayerRecord(id: 4, firstName: 'Player4'),
      ],
      config: kutConfig,
      createdAt: 200,
    );

    final roundId = await sessions.createRound(
      sessionId: sessionId,
      roundIndex: 0,
      meta: const {
        'task': 'g101',
        'speaker': '1',
        'mode': 'SELECTABLE',
        'speakerOutcome': 'opened',
      },
      createdAt: 201,
    );
    await sessions.saveScores(
      roundId: roundId,
      sessionPlayerIdByPlayerId: memberIds,
      scoresByPlayerId: const {1: 100, 2: 200, 3: 300, 4: 400},
      timestamp: 202,
    );

    await sessions.finishSession(sessionId, timestamp: 203);
    final snapshot = await sessions.loadSnapshot(sessionId);
    expect(snapshot?.session.status, 'FINISHED');

    // En düşük toplam kazanır (winnerHighest = false)
    final totals = snapshot!.totalsByPlayerId;
    final winnerIds = GameDefinitions.winners(
      GameType.kut,
      kutConfig,
      [for (final player in snapshot.playersSeatOrder) player.id],
      totals,
    );
    expect(winnerIds, {1});
  });
}
