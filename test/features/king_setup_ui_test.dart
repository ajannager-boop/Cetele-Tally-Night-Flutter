import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:drift/native.dart';

import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/features/setup/generic_setup_screen.dart';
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
  testWidgets('King Made üç seçenek görünür (kırpılma regresyonu)',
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

      // 4 oyuncuyu seç (King için geçerli sayı)
      for (var i = 1; i <= 4; i++) {
        await tester.tap(find.text('Player$i'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
      }

      // Seçenekler adımına geç
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // King Made kural başlığı + üç BrandChip görünür (kırpılma regresyonu:
      // seçenekler kesilmemeli, hepsi render edilmeli)
      expect(find.text('King Made Rule'), findsOneWidget);
      expect(
          find.widgetWithText(
              BrandChip, 'Trump Points Ignored + Game Ends (King Alone)'),
          findsOneWidget);
      expect(find.widgetWithText(BrandChip, 'Trump Points Count + Game Ends'),
          findsOneWidget);
      expect(
          find.widgetWithText(
              BrandChip, 'Celebrate Only (Game Continues to 20)'),
          findsOneWidget);

      // Varsayılan 'Trump Points Ignored + Game Ends (King Alone)' seçili
      final ignoreChip = tester.widget<BrandChip>(find.widgetWithText(
          BrandChip, 'Trump Points Ignored + Game Ends (King Alone)'));
      expect(ignoreChip.selected, isTrue);

      await tester.tap(find.text('Trump Points Count + Game Ends'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      final countChip = tester.widget<BrandChip>(
          find.widgetWithText(BrandChip, 'Trump Points Count + Game Ends'));
      expect(countChip.selected, isTrue);
    } finally {
      // playersProvider (Drift stream) aboneliği kapanmadan db.close()
      // FakeAsync içinde bekleyen Timer.run'ları bekler; önce ağacı sök.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });
}
