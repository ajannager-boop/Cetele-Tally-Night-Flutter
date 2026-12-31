import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/features/game/generic_game_screen.dart';
import 'package:cetele/features/setup/generic_setup_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
  testWidgets('iki adım kurulum: oyuncu seçimi → seçenekler → oyun başlar',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final playerRepo = PlayerRepository(db.playerDao);
    for (var i = 1; i <= 4; i++) {
      await playerRepo.addPlayer('Player$i', '');
    }

    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: localized(const GenericSetupScreen(type: GameType.king)),
      ));
      await settle(tester);

      // Adım 0: oyuncu seçimi
      expect(find.text('Select Players'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      // 4 oyuncuyu seç (King için geçerli sayı)
      for (var i = 1; i <= 4; i++) {
        await tester.tap(find.text('Player$i'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
      }

      // Adım 2'ye geç
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // Adım 1: seçenekler + mod dropdown
      expect(find.text('Setup'), findsOneWidget);
      expect(find.text('King Mode'), findsOneWidget);
      expect(find.text('Choice'), findsOneWidget);

      // Oyunu başlat → oyun ekranı açılır, tur etiketi görünür
      await tester.tap(find.text('Start Game'));
      await settle(tester, 6);
      expect(find.text('Hand 1 / 20'), findsOneWidget);
    } finally {
      // playersProvider (Drift stream) aboneliği kapanmadan db.close()
      // FakeAsync içinde bekleyen Timer.run'ları bekler; önce ağacı sök.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });

  testWidgets('snackbar undo: tur kaydet → Geri al → form geri yüklenir',
      (tester) async {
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
    // Özel oyun = panelli oyunlar dışındaki jenerik manuel skor formu
    // (Pişti, Batak vb. artık kendi panelini kullanır; §5).
    final (sessionId, _) = await sessions.createSession(
      gameType: GameType.custom.storageKey,
      playersSeatOrder: players,
      config: GameDefinitions.defaultsFor(GameType.custom),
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

    // Tur 1 etiketi + 2 skor alanı
    expect(find.text('Hand 1'), findsOneWidget);
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));

    await tester.enterText(fields.at(0), '10');
    await tester.enterText(fields.at(1), '20');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Turu kaydet → snackbar + sonraki tur
    await tester.tap(find.text('Save Hand'));
    await settle(tester);
    expect(find.text('Hand saved'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, 'Undo Last Hand'), findsOneWidget);
    expect(find.text('Hand 2'), findsOneWidget);

    // Snackbar'daki Geri al → tur silinir, form geri yüklenir
    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo Last Hand'));
    await settle(tester);
    expect(find.text('Hand 1'), findsOneWidget);

    final restored = tester.widgetList<TextField>(fields).toList();
    expect(restored[0].controller?.text, '10');
    expect(restored[1].controller?.text, '20');
  });

  testWidgets('yükleme hatası: hata fırlatan depo ile hata ekranı',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sessionRepositoryProvider.overrideWithValue(_FailingRepository(db)),
      ],
      child: localized(const GenericGameScreen(sessionId: 1)),
    ));
    await settle(tester);

    expect(find.text('Could not load content.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}

/// loadSnapshot her zaman hata fırlatan depo (yükleme hatası senaryosu).
class _FailingRepository extends SessionRepository {
  // ignore: use_super_parameters — üst sınıfın parametresi özel isimli (_db).
  _FailingRepository(AppDatabase db) : super(db);

  @override
  Future<SessionSnapshot?> loadSnapshot(int sessionId) async {
    throw Exception('simulated load error');
  }
}
