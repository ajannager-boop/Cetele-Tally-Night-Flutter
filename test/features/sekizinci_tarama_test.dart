import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/features/history/history_detail_screen.dart';
import 'package:cetele/features/players/players_screen.dart';
import 'package:cetele/features/result/result_content.dart';
import 'package:cetele/features/result/share_card.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget localized(Widget child) => MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }
}

const teamPlayers = [
  PlayerRecord(id: 1, firstName: 'Ada'),
  PlayerRecord(id: 2, firstName: 'Bora'),
  PlayerRecord(id: 3, firstName: 'Cem'),
  PlayerRecord(id: 4, firstName: 'Deniz'),
];

void main() {
  testWidgets('takım paylaşım kartı takım sıralaması gösterir', (tester) async {
    tester.view.physicalSize = const Size(700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final config = {
      ...GameDefinitions.defaultsFor(GameType.pisti),
      'mode': 'teams',
    };
    // Eşli Pişti: taraf skoru iki eşe de yazılır (50/30).
    await tester.pumpWidget(localized(Scaffold(
      body: SingleChildScrollView(
        child: ScoreShareCard(
          type: GameType.pisti,
          config: config,
          players: teamPlayers,
          totals: const {1: 50, 2: 30, 3: 50, 4: 30},
        ),
      ),
    )));
    await settle(tester);
    expect(find.text('TAKIM'), findsOneWidget);
    expect(find.textContaining('Takım 1 · Ada & Cem'), findsOneWidget);
    expect(find.textContaining('Takım 2 · Bora & Deniz'), findsOneWidget);
    // Bireysel satır yok: isim tek başına satır olarak görünmez.
    expect(find.text('Ada'), findsNothing);
    expect(find.text('50'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('takım paylaşım metni takım satırları üretir', (tester) async {
    final config = {
      ...GameDefinitions.defaultsFor(GameType.okey101),
      'mode': 'teams',
    };
    late String text;
    await tester.pumpWidget(localized(Builder(builder: (context) {
      text = ResultContent(
        type: GameType.okey101,
        config: config,
        players: teamPlayers,
        totals: const {1: 100, 2: 200, 3: 150, 4: 50},
      ).shareText(AppLocalizations.of(context)!);
      return const SizedBox();
    })));
    await settle(tester);
    // 101 düşük kazanır: Takım 2 (250) Takım 1'den (250) önce/sonra eşit;
    // kritik olan takım toplamlarının yazılması.
    expect(text, contains('Takım 1 (Ada & Cem): 250'));
    expect(text, contains('Takım 2 (Bora & Deniz): 250'));
    expect(text, isNot(contains('Ada: 100')));
  });

  testWidgets('geçmiş detayından paylaşım açılır', (tester) async {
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
      gameType: GameType.tavla.storageKey,
      playersSeatOrder: [
        PlayerRecord(id: a, firstName: 'Ada'),
        PlayerRecord(id: b, firstName: 'Bora'),
      ],
      config: GameDefinitions.defaultsFor(GameType.tavla),
      createdAt: 1,
    );
    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sessionRepositoryProvider.overrideWithValue(sessions),
        ],
        child: localized(HistoryDetailScreen(sessionId: sessionId)),
      ));
      await settle(tester);
      expect(find.text('Skoru Paylaş'), findsOneWidget);
      await tester.tap(find.text('Skoru Paylaş'));
      await settle(tester);
      expect(find.byType(ScoreShareCard), findsOneWidget);
    } finally {
      await db.close();
    }
  });

  testWidgets('geçmiş detayı olmayan oyun boş durum gösterir', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: localized(const HistoryDetailScreen(sessionId: 999)),
      ));
      await settle(tester);
      expect(find.text('Ana sayfaya dön'), findsOneWidget);
    } finally {
      await db.close();
    }
  });

  testWidgets('uzun isim ve çok oyuncu paylaşım kartında taşmaz',
      (tester) async {
    tester.view.physicalSize = const Size(700, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final players = [
      for (var i = 1; i <= 20; i++)
        PlayerRecord(
            id: i,
            firstName: 'ÇokUzunİsimliOyuncuNumara$i',
            lastName: 'SoyadıDaUzun$i'),
    ];
    await tester.pumpWidget(localized(Scaffold(
      body: SingleChildScrollView(
        child: ScoreShareCard(
          type: GameType.custom,
          config: const {'name': 'Kalabalık Oyun'},
          players: players,
          totals: {for (var i = 1; i <= 20; i++) i: i * 10},
        ),
      ),
    )));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('200'), findsOneWidget);
  });

  testWidgets('oyuncu ekleme: odak, uzunluk sınırı, Enter ile kayıt',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: localized(const Scaffold(body: PlayerEditDialog())),
      ));
      await settle(tester);
      final fields = find.byType(TextField);
      expect(tester.widget<TextField>(fields.at(0)).autofocus, isTrue);
      expect(tester.widget<TextField>(fields.at(0)).textInputAction,
          TextInputAction.next);
      expect(tester.widget<TextField>(fields.at(1)).textInputAction,
          TextInputAction.done);
      await tester.enterText(fields.at(0), 'A' * 60);
      expect(
          tester.widget<TextField>(fields.at(0)).controller!.text.length, 40);
      await tester.enterText(fields.at(0), 'Ada');
      await tester.enterText(fields.at(1), 'Yılmaz');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      final players = await tester
          .runAsync(() => PlayerRepository(db.playerDao).players.first);
      expect(players!.map((p) => p.fullName), contains('Ada Yılmaz'));
    } finally {
      // db.close() tam pakette asılabiliyor; bellek DB süreçle gider.
    }
  });
}
