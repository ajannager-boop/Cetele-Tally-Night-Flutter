import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/meta_codec.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/features/batak/batak_engine.dart';
import 'package:cetele/features/king/king_engine.dart';
import 'package:cetele/features/pisti/pisti_engine.dart';
import 'package:cetele/features/setup/custom_games_screen.dart';
import 'package:cetele/features/setup/generic_setup_screen.dart';
import 'package:cetele/features/tavla/tavla_engine.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

Future<AppDatabase> pumpSetup(
  WidgetTester tester,
  GameType type, {
  int players = 4,
}) async {
  tester.view.physicalSize = const Size(900, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final repo = PlayerRepository(db.playerDao);
  for (var i = 1; i <= players; i++) {
    await repo.addPlayer('Player$i', '');
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: localized(GenericSetupScreen(type: type)),
    ),
  );
  await settle(tester);
  return db;
}

Future<void> closeDb(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  await db.close();
}

Future<void> selectPlayers(WidgetTester tester, int count) async {
  for (var i = 1; i <= count; i++) {
    await tester.tap(find.text('Player$i'));
    await tester.pump();
  }
  await tester.tap(find.byKey(const ValueKey('setup-next')));
  await settle(tester);
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await settle(tester, 1);
  await tester.tap(finder);
  await settle(tester, 1);
}

Future<void> expandScoreSettings(WidgetTester tester) async {
  await tapKey(tester, 'score-settings');
  await settle(tester, 2);
}

Future<void> incrementStepper(WidgetTester tester, String key) async {
  final stepper = find.byKey(ValueKey('setup-stepper-$key'));
  await tester.ensureVisible(stepper);
  await settle(tester, 1);
  await tester.tap(
    find.descendant(of: stepper, matching: find.text('+')),
  );
  await settle(tester, 1);
}

Future<Map<String, String>> startAndReadConfig(
  WidgetTester tester,
  AppDatabase db,
) async {
  await tapKey(tester, 'setup-start');
  await settle(tester, 5);
  final sessions = await db.select(db.gameSessions).get();
  expect(sessions, hasLength(1));
  return MetaCodec.decode(sessions.single.configJson);
}

void main() {
  testWidgets('King seçenekleri ve puan ayarları config ile motora yansır',
      (tester) async {
    final db = await pumpSetup(tester, GameType.king);
    try {
      await selectPlayers(tester, 4);
      await tapKey(tester, 'setup-option-kingMode-fixed');
      await tapKey(tester, 'setup-option-threshold-11');
      await tapKey(tester, 'setup-option-kingMadeRule-counted');
      await expandScoreSettings(tester);
      await incrementStepper(tester, 'kingKozPoints');

      final config = await startAndReadConfig(tester, db);
      expect(config['kingMode'], 'fixed');
      expect(config['threshold'], '11');
      expect(config['kingMadeRule'], 'counted');
      expect(config['kingKozPoints'], '51');
      expect(
        KingEngine.sectionWithPoints(KingEngine.koz, config).unitPoints,
        51,
      );
    } finally {
      await closeDb(tester, db);
    }
  });

  testWidgets('101 seçenekleri config ve ceza presetlerine yansır',
      (tester) async {
    final db = await pumpSetup(tester, GameType.okey101);
    try {
      await selectPlayers(tester, 4);
      await tapKey(tester, 'setup-option-hands-7');
      await tapKey(tester, 'setup-option-penaltyPoints-202');
      await tapKey(tester, 'setup-option-pairsNotOpenRule-multiplied');
      await tapKey(tester, 'setup-option-deckOutRule-half');
      await expandScoreSettings(tester);
      await incrementStepper(tester, 'finisherPoints');

      final config = await startAndReadConfig(tester, db);
      expect(config['hands'], '7');
      expect(config['pairsNotOpenRule'], 'multiplied');
      expect(config['deckOutRule'], 'half');
      expect(config['finisherPoints'], '102');
      expect(
        GameDefinitions.penaltyPresets(GameType.okey101, config)
            .every((preset) => preset.points == 202),
        isTrue,
      );
      expect(GameDefinitions.expectedRounds(GameType.okey101, config), 7);
    } finally {
      await closeDb(tester, db);
    }
  });

  testWidgets('Klasik seçenekleri confige yazılır', (tester) async {
    final db = await pumpSetup(tester, GameType.okeyClassic);
    try {
      await selectPlayers(tester, 4);
      await tapKey(tester, 'setup-option-endMode-fixed');
      await tapKey(tester, 'setup-option-endValue-15');
      await tapKey(tester, 'setup-option-dropProfile-custom');
      await tapKey(tester, 'setup-option-dropBase-3');
      await tapKey(tester, 'setup-option-indicator-off');
      await expandScoreSettings(tester);
      await incrementStepper(tester, 'indicatorPoints');

      final config = await startAndReadConfig(tester, db);
      expect(config['endMode'], 'fixed');
      expect(config['endValue'], '15');
      expect(config['dropProfile'], 'custom');
      expect(config['dropBase'], '3');
      expect(config['indicator'], 'off');
      expect(config['indicatorPoints'], '2');
      expect(
        GameDefinitions.expectedRounds(GameType.okeyClassic, config),
        15,
      );
    } finally {
      await closeDb(tester, db);
    }
  });

  testWidgets('Batak seçenekleri config ve motor hesabına yansır',
      (tester) async {
    final db = await pumpSetup(tester, GameType.batak);
    try {
      await selectPlayers(tester, 4);
      await tapKey(tester, 'setup-option-profile-x10');
      await tapKey(tester, 'setup-option-zeroMode-fixed');
      await tapKey(tester, 'setup-option-endMode-target');
      await expandScoreSettings(tester);
      await incrementStepper(tester, 'othersPerTrick');
      await incrementStepper(tester, 'zeroFixedPoints');

      final config = await startAndReadConfig(tester, db);
      expect(config['profile'], 'x10');
      expect(config['zeroMode'], 'fixed');
      expect(config['endMode'], 'target');
      expect(config['endValue'], '501');
      expect(config['othersPerTrick'], '11');
      expect(config['zeroFixedPoints'], '101');
      final scores = BatakEngine.scoreHand(
        mode: config['mode']!,
        profile: config['profile']!,
        bidderId: 1,
        bidPoints: 70,
        tricksByPlayerId: const {1: 7, 2: 0, 3: 3, 4: 3},
        zeroPenaltyEnabled: true,
        zeroMode: config['zeroMode']!,
        othersPerTrick: int.parse(config['othersPerTrick']!),
        zeroFixedPoints: int.parse(config['zeroFixedPoints']!),
      );
      expect(scores[2], -101);
      expect(scores[3], 33);
    } finally {
      await closeDb(tester, db);
    }
  });

  testWidgets('Pişti hedefi ve puan ayarları motora yansır', (tester) async {
    final db = await pumpSetup(tester, GameType.pisti, players: 2);
    try {
      await selectPlayers(tester, 2);
      await tapKey(tester, 'setup-option-endValue-151');
      await expandScoreSettings(tester);
      await incrementStepper(tester, 'pistiPoints');

      final config = await startAndReadConfig(tester, db);
      expect(config['endValue'], '151');
      expect(config['pistiPoints'], '11');
      expect(PistiEngine.pointsFromConfig(config).pisti, 11);
      expect(GameDefinitions.targetPoints(GameType.pisti, config), 151);
    } finally {
      await closeDb(tester, db);
    }
  });

  testWidgets('Tavla modern preset ve puan ayarları motora yansır',
      (tester) async {
    final db = await pumpSetup(tester, GameType.tavla, players: 2);
    try {
      await selectPlayers(tester, 2);
      await tapKey(tester, 'setup-option-tavlaPreset-modern');
      await tapKey(tester, 'setup-option-endValue-7');
      await expandScoreSettings(tester);
      await incrementStepper(tester, 'tavlaNormalPoints');

      final config = await startAndReadConfig(tester, db);
      expect(config['tavlaPreset'], 'modern');
      expect(config['cube'], 'on');
      expect(config['katmerli'], 'on');
      expect(config['crawford'], 'on');
      expect(config['endValue'], '7');
      expect(TavlaEngine.rulesFromConfig(config).cube, isTrue);
      expect(TavlaEngine.pointsFromConfig(config).normal, 2);
    } finally {
      await closeDb(tester, db);
    }
  });

  testWidgets(
      'Batak 3 kişi gömmeli olur; uyumsuz mod Başlayı kapatır; geri seçimleri korur',
      (tester) async {
    final db = await pumpSetup(tester, GameType.batak, players: 3);
    try {
      // Seçim sırası koltuk sırasıdır: 3, 1, 2 sırasıyla seç.
      for (final name in ['Player3', 'Player1', 'Player2']) {
        await tester.tap(find.text(name));
        await tester.pump();
      }
      expect(find.text('1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('setup-next')));
      await settle(tester);
      expect(
        tester
            .widget<BrandChip>(
              find.byKey(const ValueKey('setup-option-mode-gommeli')),
            )
            .selected,
        isTrue,
      );

      await tapKey(tester, 'setup-option-mode-ihale');
      expect(
        find.byKey(const ValueKey('setup-incompatible-mode')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('setup-start')),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await settle(tester);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    } finally {
      await closeDb(tester, db);
    }
  });

  testWidgets('kurulumda yerinde oyuncu eklenir ve otomatik seçilir',
      (tester) async {
    final db = await pumpSetup(tester, GameType.tavla, players: 1);
    try {
      await tester.tap(find.text('Player1'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('setup-add-player')));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('setup-add-first-name')),
        'Yeni',
      );
      await tester.tap(find.text('Add'));
      await settle(tester);
      expect(find.text('Yeni'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('setup-next')))
            .onPressed,
        isNotNull,
      );
    } finally {
      await closeDb(tester, db);
    }
  });

  testWidgets('özel oyun oluşturulur, listeden kurulur ve config boş değildir',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final repo = PlayerRepository(db.playerDao);
    await repo.addPlayer('Ada', '');
    await repo.addPlayer('Bora', '');
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: localized(const CustomGamesScreen()),
        ),
      );
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('custom-create-button')));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('custom-name')),
        'Ev Oyunu',
      );
      await tester.enterText(
        find.byKey(const ValueKey('custom-end-value')),
        '51',
      );
      await tester.enterText(
        find.byKey(const ValueKey('quick-label-0')),
        'Bonus',
      );
      await tester.enterText(
        find.byKey(const ValueKey('quick-points-0')),
        '5',
      );
      await tester.enterText(
        find.byKey(const ValueKey('penalty-label-0')),
        'Ceza',
      );
      await tester.enterText(
        find.byKey(const ValueKey('penalty-points-0')),
        '10',
      );
      await tapKey(tester, 'custom-save');
      await settle(tester);
      expect(find.text('Ev Oyunu'), findsOneWidget);

      await tester.pumpAndSettle();
      await tester.tap(find.text('Ev Oyunu'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 30 && find.text('Ada').evaluate().isEmpty; i++) {
        await settle(tester, 1);
      }
      await tester.tap(find.text('Ada'));
      await tester.tap(find.text('Bora'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('setup-next')));
      await settle(tester);
      expect(find.text('Ev Oyunu'), findsWidgets);
      expect(find.text('2–4 players'), findsOneWidget);

      final config = await startAndReadConfig(tester, db);
      expect(config['name'], 'Ev Oyunu');
      expect(config['minP'], '2');
      expect(config['maxP'], '4');
      expect(config['winnerHigh'], 'true');
      expect(config['endMode'], 'target');
      expect(config['endValue'], '51');
      expect(config['quick'], 'Bonus|5');
      expect(config['penalties'], 'Ceza|10');
      expect(config['customGameId'], isNotNull);
      expect(GameDefinitions.quickScoreButtons(config).single.points, 5);
      expect(
        GameDefinitions.penaltyPresets(GameType.custom, config).single.points,
        10,
      );
    } finally {
      await closeDb(tester, db);
    }
  });
}
