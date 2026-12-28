import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/app.dart';
import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/features/guide/guide_screen.dart';
import 'package:cetele/features/history/history_detail_screen.dart';
import 'package:cetele/features/history/history_screen.dart';
import 'package:cetele/features/statistics/statistics_screen.dart';
import 'package:cetele/features/tools/tools_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

Widget localized(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

Future<void> settle(WidgetTester tester, [int repetitions = 4]) async {
  for (var i = 0; i < repetitions; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }
}

/// İki elli bitmiş Pişti oyunu: Ada 80, Bora 40.
Future<(int, SessionRepository)> _seedFinishedPisti(AppDatabase db) async {
  final playerRepo = PlayerRepository(db.playerDao);
  await playerRepo.addPlayer('Ada', '');
  await playerRepo.addPlayer('Bora', '');
  final sessions = SessionRepository(db);
  final (sessionId, members) = await sessions.createSession(
    gameType: GameType.pisti.storageKey,
    playersSeatOrder: const [
      PlayerRecord(id: 1, firstName: 'Ada'),
      PlayerRecord(id: 2, firstName: 'Bora'),
    ],
    config: GameDefinitions.defaultsFor(GameType.pisti),
    createdAt: 100,
  );
  final first = await sessions.createRound(
      sessionId: sessionId, roundIndex: 1, createdAt: 101);
  await sessions.saveScores(
    roundId: first,
    sessionPlayerIdByPlayerId: members,
    scoresByPlayerId: const {1: 50, 2: 30},
    timestamp: 102,
  );
  final second = await sessions.createRound(
      sessionId: sessionId, roundIndex: 2, createdAt: 103);
  await sessions.saveScores(
    roundId: second,
    sessionPlayerIdByPlayerId: members,
    scoresByPlayerId: const {1: 30, 2: 10},
    timestamp: 104,
  );
  await sessions.finishSession(sessionId, timestamp: 105);
  return (sessionId, sessions);
}

void main() {
  testWidgets('geçmiş: bitmiş oyun kazananla listelenir', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final (_, sessions) = await _seedFinishedPisti(db);

    // Aktif (bitmemiş) oyun geçmişte görünmemeli
    await sessions.createSession(
      gameType: GameType.batak.storageKey,
      playersSeatOrder: const [
        PlayerRecord(id: 1, firstName: 'Ada'),
        PlayerRecord(id: 2, firstName: 'Bora'),
      ],
      config: GameDefinitions.defaultsFor(GameType.batak),
      createdAt: 300,
    );

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sessionRepositoryProvider.overrideWithValue(sessions),
      ],
      child: localized(const HistoryScreen()),
    ));
    await settle(tester);

    // Tür filtresi: Tümü + mevcut tür (Pişti); kartta da oyun adı
    expect(find.text('All'), findsOneWidget);
    expect(find.widgetWithText(BrandChip, 'Pişti'), findsOneWidget);
    expect(find.widgetWithText(BrandChip, 'Batak'), findsNothing);
    expect(find.text('Pişti'), findsNWidgets(2));
    expect(find.text('Ada · Bora'), findsOneWidget);
    // Kupa ile kazanan: Ada (80 > 40)
    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
    expect(find.text('Ada'), findsOneWidget);
  });

  testWidgets('geçmiş detayı: grafik, el düzenleme ve audit kaydı', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final (sessionId, sessions) = await _seedFinishedPisti(db);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sessionRepositoryProvider.overrideWithValue(sessions),
      ],
      child: localized(HistoryDetailScreen(sessionId: sessionId)),
    ));
    await settle(tester);

    expect(find.text('Game Details'), findsOneWidget);
    // ≥2 el → kümülatif grafik
    expect(find.text('Cumulative'), findsOneWidget);
    expect(find.text('Rounds'), findsOneWidget);
    // Toplamlar: Ada 80, Bora 40
    expect(find.text('80'), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    expect(find.text('Edit history'), findsOneWidget);
    expect(find.text('No edits yet.'), findsOneWidget);
    expect(find.text('Edit round'), findsNWidgets(2));

    // İlk eli düzenle
    await tester.tap(find.text('Edit round').first);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));

    final saveButton = find.widgetWithText(FilledButton, 'Save');
    // Geçersiz giriş → Kaydet kapalı
    await tester.enterText(find.byType(TextField).first, 'abc');
    await tester.pump();
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);

    // Geçerli giriş → Kaydet açık
    await tester.enterText(find.byType(TextField).first, '77');
    await tester.pump();
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNotNull);
    await tester.tap(saveButton);
    await settle(tester);

    // Audit kaydı görünür, dialog kapandı
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Round 1 · Ada: 50 → 77'), findsOneWidget);
    expect(find.text('No edits yet.'), findsNothing);
  });

  testWidgets('araçlar: 6 zar taşmaz, isim seçici boşta hata verir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final sessions = SessionRepository(db);
    final semantics = tester.ensureSemantics();

    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sessionRepositoryProvider.overrideWithValue(sessions),
        ],
        child: localized(const ToolsScreen()),
      ));
      await settle(tester);

      // Varsayılan 2 zar
      expect(find.text('Number of dice'), findsOneWidget);
      await tester.tap(find.text('Roll'));
      await tester.pump();
      // a11y açıklaması değer içerir
      expect(
        find.bySemanticsLabel(RegExp(r'Dice result: [1-6](, [1-6])?$')),
        findsOneWidget,
      );

      // 6 zara çıkar ve at → taşma yok
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byIcon(Icons.add));
        await tester.pump();
      }
      expect(find.text('Number of dice'), findsOneWidget);
      await tester.tap(find.text('Roll'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        find.bySemanticsLabel(RegExp(r'Dice result: [1-6](, [1-6]){5}$')),
        findsOneWidget,
      );

      // Yazı tura
      expect(find.text('Flip'), findsNWidgets(2)); // başlık ipucu + buton
      await tester.tap(find.widgetWithText(FilledButton, 'Flip'));
      await tester.pump();
      expect(
        find.text('Heads').evaluate().isNotEmpty ||
            find.text('Tails').evaluate().isNotEmpty,
        isTrue,
      );

      // Sayaç: başlat → duraklat
      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(find.text('Pause'), findsOneWidget);
      await tester.tap(find.text('Pause'));
      await tester.pump();
      expect(find.text('Start'), findsOneWidget);

      // İsim seçici: oyuncu yok → hata
      await tester.tap(find.widgetWithText(FilledButton, 'Pick'));
      await tester.pump();
      expect(find.text('Add a player first.'), findsOneWidget);
    } finally {
      semantics.dispose();
      // Drift stream aboneliklerini kapatıp bekleyen Timer.run'ları işle,
      // sonra veritabanını güvenle kapat.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });

  testWidgets('rehber: 7 oyun akordeonu, tek kart açık', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(localized(const GuideScreen()));
    await tester.pump();

    expect(find.text('How to Play'), findsOneWidget);
    expect(find.text('Americano'), findsOneWidget);
    expect(find.text('King'), findsOneWidget);
    expect(find.text('101 Okey'), findsOneWidget);
    expect(find.text('Classic Okey'), findsOneWidget);
    expect(find.text('Batak'), findsOneWidget);
    expect(find.text('Pişti'), findsOneWidget);
    expect(find.text('Backgammon'), findsOneWidget);

    // Küt kartını aç
    await tester.tap(find.text('Americano'));
    await tester.pump();
    expect(find.textContaining('Goal:'), findsOneWidget);
    expect(find.text('Goal:'), findsOneWidget);

    // King aç → Küt kapanır (tek kart açık)
    await tester.scrollUntilVisible(find.text('King'), 300);
    await tester.pump();
    await tester.tap(find.text('King'));
    await tester.pump();
    expect(find.textContaining('rummy-style'), findsNothing);
    expect(find.textContaining('King is a card game for four players'),
        findsOneWidget);
    expect(find.text('Goal:'), findsOneWidget);
  });

  testWidgets('ana sayfa: geçmiş/istatistik/araçlar kartları ekranları açar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'language': 'en'});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const CeteleApp(skipSplash: true),
      ));
      await settle(tester);

      await tester.tap(find.text('Game History'));
      await settle(tester);
      expect(find.byType(HistoryScreen), findsOneWidget);
      await tester.pageBack();
      await settle(tester);

      await tester.tap(find.text('Statistics'));
      await settle(tester);
      expect(find.byType(StatisticsScreen), findsOneWidget);
      await tester.pageBack();
      await settle(tester);

      await tester.tap(find.text('Tools'));
      await settle(tester);
      expect(find.byType(ToolsScreen), findsOneWidget);
    } finally {
      // Drift stream aboneliklerini kapatıp bekleyen Timer.run'ları işle,
      // sonra veritabanını güvenle kapat.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });
}
