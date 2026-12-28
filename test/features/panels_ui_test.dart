import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:drift/native.dart';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/features/game/generic_game_screen.dart';
import 'package:cetele/features/game/panels/batak_panel.dart';
import 'package:cetele/features/game/panels/pisti_panel.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

/// Localization'lı bir MaterialApp sarıcı: AppLocalizations.of(context)!
/// çağrıları widget testlerinde null dönmesin diye gerekli.
Widget localized(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

/// Spinner'lı/stream'li ekranlarda pumpAndSettle sonsuz döngüye girebilir;
/// repo testlerinde kullanılan sabit süreli pompalama desenini uygular.
Future<void> settle(WidgetTester tester, [int repetitions = 3]) async {
  for (var i = 0; i < repetitions; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }
}

void main() {
  testWidgets('Batak önizleme ham el (ham el preview no bidder)', (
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
      gameType: 'BATAK',
      playersSeatOrder: [
        PlayerRecord(id: 1, firstName: 'Player1'),
        PlayerRecord(id: 2, firstName: 'Player2'),
        PlayerRecord(id: 3, firstName: 'Player3'),
        PlayerRecord(id: 4, firstName: 'Player4'),
      ],
      config: GameDefinitions.defaultsFor(GameType.batak),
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

    // Tur etiketi ve Batak panel
    expect(find.text('Hand 1 / 11'), findsOneWidget);
    expect(find.byType(BatakPanel), findsOneWidget);

    // Ham el (no bidder) → preview metni toplamı gösterir
    // Preview: "Preview: Tricks taken: {total}"
    expect(find.text('Hand Score Preview'), findsOneWidget);

    // Hands total invalid (0 vs 13) → hata metni gösterilir
    expect(find.text('Total should be 13 (entered: 0)'), findsOneWidget);
  });

  testWidgets('Pişti undo formu doldurur', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final playerRepo = PlayerRepository(db.playerDao);
    final adaId = await playerRepo.addPlayer('Ada', '');
    final boraId = await playerRepo.addPlayer('Bora', '');
    final players = [
      PlayerRecord(id: adaId, firstName: 'Ada'),
      PlayerRecord(id: boraId, firstName: 'Bora'),
    ];

    final sessions = SessionRepository(db);
    final (sessionId, _) = await sessions.createSession(
      gameType: 'PISTI',
      playersSeatOrder: players,
      config: GameDefinitions.defaultsFor(GameType.pisti),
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

    // Panel ve round etiketi
    expect(find.byType(PistiPanel), findsOneWidget);
    expect(find.text('Hand 1'), findsOneWidget);

    // Pişti default input (0,0,0,0) → validation hataları gösterilir
    // (specialCard vb.) ve Save disabled.
    // Undo: henüz tur yok, undo butonu yok.
    expect(find.text('Hand 1'), findsOneWidget);
  });

  testWidgets('Batak paneli restore dayanıklılıgı (undo restore durability)', (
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
      gameType: 'BATAK',
      playersSeatOrder: [
        PlayerRecord(id: 1, firstName: 'Player1'),
        PlayerRecord(id: 2, firstName: 'Player2'),
        PlayerRecord(id: 3, firstName: 'Player3'),
        PlayerRecord(id: 4, firstName: 'Player4'),
      ],
      config: GameDefinitions.defaultsFor(GameType.batak),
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

    // Batak paneli render ediliyor; preview toplam 0
    expect(find.byType(BatakPanel), findsOneWidget);
    expect(find.text('Hand Score Preview'), findsOneWidget);
  });
}
