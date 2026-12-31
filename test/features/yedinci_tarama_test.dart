import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/feedback_service.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/features/game/generic_game_screen.dart';
import 'package:cetele/features/result/share_card.dart';
import 'package:cetele/features/setup/generic_setup_screen.dart';
import 'package:cetele/features/tools/tools_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

void main() {
  testWidgets('özel oyun yolculuğu: iki el, form boşalır, bitiş, rövanş',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final repo = PlayerRepository(db.playerDao);
    final a = await repo.addPlayer('Ada', '');
    final b = await repo.addPlayer('Bora', '');
    final sessions = SessionRepository(db);
    final (sessionId, _) = await sessions.createSession(
      gameType: GameType.custom.storageKey,
      playersSeatOrder: [
        PlayerRecord(id: a, firstName: 'Ada'),
        PlayerRecord(id: b, firstName: 'Bora'),
      ],
      config: GameDefinitions.defaultsFor(GameType.custom),
      createdAt: 1,
    );
    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sessionRepositoryProvider.overrideWithValue(sessions),
        ],
        child: localized(GenericGameScreen(sessionId: sessionId)),
      ));
      await settle(tester);
      var fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '10');
      await tester.enterText(fields.at(1), '20');
      await tester.tap(find.text('Save Hand'));
      await settle(tester);
      expect(find.text('Hand 2'), findsOneWidget);
      fields = find.byType(TextField);
      // Eski skorlar yeni elde kalmaz.
      expect(tester.widget<TextField>(fields.at(0)).controller?.text, '');
      expect(tester.widget<TextField>(fields.at(1)).controller?.text, '');
      await tester.enterText(fields.at(0), '5');
      await tester.enterText(fields.at(1), '7');
      await tester.tap(find.text('Save Hand'));
      await settle(tester);
      expect(find.text('Hand 3'), findsOneWidget);
      final snap = await sessions.loadSnapshot(sessionId);
      expect(snap!.totalsByPlayerId[a], 15);
      expect(snap.totalsByPlayerId[b], 27);
      // Şimdi bitir → sonuç → rövanş yeni aktif oyun açar.
      await tester.ensureVisible(find.text('Finish Game'));
      await tester.tap(find.text('Finish Game'));
      await settle(tester);
      await tester.tap(find.text('OK'));
      await settle(tester, 6);
      expect(find.text('Rematch'), findsOneWidget);
      await tester.ensureVisible(find.text('Rematch'));
      await tester.tap(find.text('Rematch'));
      await settle(tester, 6);
      expect(find.text('Hand 1'), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });

  for (final (type, count) in [
    (GameType.king, 4),
    (GameType.okey101, 4),
    (GameType.okeyClassic, 4),
    (GameType.batak, 4),
    (GameType.pisti, 2),
    (GameType.tavla, 2),
  ]) {
    testWidgets('${type.name} yolculuğu: kurulum → oyun → bitiş → rövanş',
        (tester) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = PlayerRepository(db.playerDao);
      for (var i = 1; i <= 4; i++) {
        await repo.addPlayer('Player$i', '');
      }
      try {
        await tester.pumpWidget(ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: localized(GenericSetupScreen(type: type)),
        ));
        await settle(tester);
        for (var i = 1; i <= count; i++) {
          await tester.tap(find.text('Player$i'));
          await tester.pump();
        }
        await tester.tap(find.text('Continue'));
        await settle(tester);
        await tester.ensureVisible(find.text('Start Game'));
        await tester.tap(find.text('Start Game'));
        await settle(tester, 6);
        expect(find.textContaining('Hand 1'), findsWidgets);
        await tester.ensureVisible(find.text('Finish Game'));
        await tester.tap(find.text('Finish Game'));
        await settle(tester);
        await tester.tap(find.text('OK'));
        await settle(tester, 6);
        expect(find.text('Rematch'), findsOneWidget);
        await tester.ensureVisible(find.text('Rematch'));
        await tester.tap(find.text('Rematch'));
        await settle(tester, 6);
        expect(find.textContaining('Hand 1'), findsWidgets);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await db.close();
      }
    });
  }

  testWidgets('araçlar: zar sayısı eski yüzleri temizler, isim bayat kalmaz',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: localized(const ToolsScreen()),
    ));
    await settle(tester);
    await tester.tap(find.text('Roll'));
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp(r'^Dice: [1-6]$')), findsNWidgets(2));
    await tester.tap(find.text('6'));
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp(r'^Dice: [1-6]$')), findsNothing);
    // İsim kurası: çek, listeyi düzenle → eski sonuç kalkar.
    final nameField = find.byType(TextField);
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Ada\nBora');
    await tester.tap(find.text('Pick'));
    await tester.pump();
    expect(find.textContaining(RegExp(r'^(Ada|Bora)$')), findsWidgets);
    await tester.enterText(nameField, 'Cem');
    await tester.pump();
    expect(find.text('Ada'), findsNothing);
    expect(find.text('Bora'), findsNothing);
    semantics.dispose();
  });

  testWidgets('zamanlayıcı bitince ayarlara uygun uyarı verir', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final calls = <String>[];
    FeedbackService.debugOverride = calls.add;
    addTearDown(() => FeedbackService.debugOverride = null);
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: localized(const ToolsScreen()),
    ));
    await settle(tester);
    await tester.ensureVisible(find.text('1 min'));
    await tester.tap(find.text('1 min'));
    await tester.pump();
    var now = DateTime(2026, 1, 1);
    ToolsScreen.debugClock = () => now;
    addTearDown(() => ToolsScreen.debugClock = null);
    await tester.tap(find.text('Start'));
    now = now.add(const Duration(seconds: 61));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.text('00:00'), findsOneWidget);
    expect(calls, contains('vibration-timer'));
    expect(calls, contains('sound-timer'));
  });

  testWidgets('paylaşım kartı dar ekranda da 1080px yakalanır', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(localized(Scaffold(
      body: Center(
        child: SizedBox(
          width: 300,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: RepaintBoundary(
              key: key,
              child: ScoreShareCard(
                type: GameType.tavla,
                config: GameDefinitions.defaultsFor(GameType.tavla),
                players: const [
                  PlayerRecord(id: 1, firstName: 'Ada'),
                  PlayerRecord(id: 2, firstName: 'Bora'),
                ],
                totals: const {1: 5, 2: 3},
              ),
            ),
          ),
        ),
      ),
    )));
    await tester.pumpAndSettle();
    final png = await tester.runAsync(() => captureShareCardPng(key));
    expect(png, isNotNull);
    final width = (png![16] << 24) | (png[17] << 16) | (png[18] << 8) | png[19];
    expect(width, 1080);
  });

  test('rehber düzeltmeleri metinlerde', () async {
    final tr = await AppLocalizations.delegate.load(const Locale('tr'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(tr.guideOkey101, contains('en yüksek toplamlı oyuncu kaybeder'));
    expect(tr.guideOkey101, contains('2-4 kişiyle'));
    expect(tr.guideClassicOkey, isNot(contains('Renkli okey')));
    expect(tr.guideBatak, contains('4-13'));
    expect(en.guideClassicOkey, isNot(contains('coloured-Okey')));
    expect(en.feedbackCategoryTitle, 'Category');
  });
}
