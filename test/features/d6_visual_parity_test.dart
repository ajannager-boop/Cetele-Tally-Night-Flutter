import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/theme/app_theme.dart';
import 'package:cetele/core/widgets/brand_widgets.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/game/generic_game_screen.dart';
import 'package:cetele/features/home/home_screen.dart';
import 'package:cetele/features/result/result_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// D6 görsel parite: hap çipler (altın/yeşil, 48dp, ✓ yok), serif
/// appbar + geri dairesi, oyun seçimi alt yazıları, logo, aktif oyun
/// tarihi, toplam kartı, sonuç butonları 390dp TR taşmasız.
Widget wrap(Widget child,
        {Size size = const Size(390, 844),
        Locale locale = const Locale('tr')}) =>
    MaterialApp(
      theme: AppTheme.dark,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(body: child),
      ),
    );

void main() {
  testWidgets('BrandChip hap, min 48dp, secili altin/yesil, tik yok',
      (tester) async {
    await tester.pumpWidget(wrap(Wrap(spacing: 8, children: [
      BrandChip(label: 'Seçenek', selected: true, onSelected: () {}),
      BrandChip(
          label: 'Oyuncu',
          selected: true,
          kind: BrandChipKind.player,
          onSelected: () {}),
      BrandChip(label: 'Pasif', selected: false, onSelected: () {}),
    ])));
    await tester.pumpAndSettle();

    for (final label in ['Seçenek', 'Oyuncu', 'Pasif']) {
      final size = tester.getSize(find.widgetWithText(BrandChip, label));
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
    expect(find.byIcon(Icons.check), findsNothing);

    Color chipColor(String label) {
      final material = tester.widget<Material>(find
          .descendant(
              of: find.widgetWithText(BrandChip, label),
              matching: find.byType(Material))
          .first);
      return material.color!;
    }

    expect(chipColor('Seçenek'), BrandColors.gold);
    expect(chipColor('Oyuncu'), AppTheme.dark.colorScheme.primaryContainer);
  });

  testWidgets('BrandAppBar serif baslik + geri dairesi', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(
        extendBodyBehindAppBar: true,
        appBar: BrandAppBar(title: 'Oyun Geçmişi', backTooltip: 'Geri'),
        body: SizedBox.expand(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(BrandBackButton), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    final title = tester.widget<Text>(find.text('Oyun Geçmişi'));
    expect(title.style!.fontFamily, 'serif');
    expect(title.style!.fontSize, 21);
  });

  testWidgets('oyun secimi alt yazilar + baslik blogu + rehber hapi',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
        wrap(const GameSelectionScreen(), size: const Size(390, 1400)));
    await tester.pumpAndSettle();

    expect(find.text('Yeni Oyun'), findsOneWidget);
    expect(find.text('Oynamak istediğiniz oyunu seçin'), findsOneWidget);
    expect(find.text('Nasıl Oynanır'), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
    expect(find.byType(BrandBackButton), findsOneWidget);
    // Her oyunda alt yazı (Android game_*_sub).
    expect(find.text('Seriler ve görevler ile puan takibi'), findsOneWidget);
    expect(find.text('İhaleli, eşli ve koz maça'), findsOneWidget);
    expect(find.text('Kendi skor tablonuzu kurun'), findsOneWidget);
  });

  testWidgets('cay bardagi logosu ve aktif oyun tarihi formati',
      (tester) async {
    late String trDate;
    late String enDate;
    final date = DateTime(2026, 12, 18, 20, 30);
    await tester.pumpWidget(wrap(Builder(builder: (context) {
      trDate = formatActiveGameDate(context, date);
      return const TeaGlassLogo(size: 56);
    })));
    await tester.pumpAndSettle();
    expect(trDate, '18 Ara Cum 2026 20:30');
    final image = tester.widget<Image>(find.byType(Image));
    // cacheWidth ResizeImage sarar; içindeki asset denetlenir.
    final provider = image.image;
    final asset =
        provider is ResizeImage ? provider.imageProvider : provider;
    expect((asset as AssetImage).assetName, 'assets/images/cetele_logo.png');

    await tester.pumpWidget(wrap(Builder(builder: (context) {
      enDate = formatActiveGameDate(context, date);
      return const SizedBox.shrink();
    }), locale: const Locale('en')));
    await tester.pumpAndSettle();
    expect(enDate, 'Fri, Dec 18 2026 8:30 PM');
  });

  testWidgets('sonuc butonlari 390dp TR tasmaz, rovans gorunur',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final playerRepo = PlayerRepository(db.playerDao);
    await playerRepo.addPlayer('Ercan', 'Ilman');
    await playerRepo.addPlayer('Mehmet', 'Kaya');
    const players = [
      PlayerRecord(id: 1, firstName: 'Ercan', lastName: 'Ilman'),
      PlayerRecord(id: 2, firstName: 'Mehmet', lastName: 'Kaya'),
    ];
    final sessions = SessionRepository(db);
    final (sessionId, mapping) = await sessions.createSession(
      gameType: GameType.batak.storageKey,
      playersSeatOrder: players,
      config: const {'mode': 'ihale', 'endMode': 'hands', 'endValue': '1'},
      createdAt: 200,
    );
    final roundId =
        await sessions.createRound(sessionId: sessionId, roundIndex: 1);
    await sessions.saveScores(
        roundId: roundId,
        sessionPlayerIdByPlayerId: mapping,
        scoresByPlayerId: const {1: 80, 2: 40});
    await sessions.finishSession(sessionId);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sessionRepositoryProvider.overrideWithValue(sessions),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ResultScreen(sessionId: sessionId),
      ),
    ));
    for (var i = 0; i < 3; i++) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }

    expect(tester.takeException(), isNull);
    for (final label in ['Skoru Paylaş', 'Ana Sayfa', 'Rövanş']) {
      final finder = find.text(label);
      expect(finder, findsOneWidget, reason: label);
      final rect = tester.getRect(finder);
      expect(rect.left, greaterThanOrEqualTo(0), reason: label);
      expect(rect.right, lessThanOrEqualTo(390), reason: label);
    }
  });

  testWidgets('oyun ekrani toplam tek kart, tek harf, El X / Y solda',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final playerRepo = PlayerRepository(db.playerDao);
    await playerRepo.addPlayer('Ercan', 'Ilman');
    await playerRepo.addPlayer('Mehmet', 'Kaya');
    const players = [
      PlayerRecord(id: 1, firstName: 'Ercan', lastName: 'Ilman'),
      PlayerRecord(id: 2, firstName: 'Mehmet', lastName: 'Kaya', colorIndex: 1),
    ];
    final sessions = SessionRepository(db);
    final (sessionId, mapping) = await sessions.createSession(
      gameType: GameType.batak.storageKey,
      playersSeatOrder: players,
      config: const {'mode': 'ihale', 'endMode': 'hands', 'endValue': '11'},
      createdAt: 200,
    );
    final roundId =
        await sessions.createRound(sessionId: sessionId, roundIndex: 1);
    await sessions.saveScores(
        roundId: roundId,
        sessionPlayerIdByPlayerId: mapping,
        scoresByPlayerId: const {1: 80, 2: 40});

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sessionRepositoryProvider.overrideWithValue(sessions),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GenericGameScreen(sessionId: sessionId),
      ),
    ));
    for (var i = 0; i < 3; i++) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }

    expect(tester.takeException(), isNull);
    // El başlığı solda serif "El 2 / 11".
    final hand = find.text('El 2 / 11');
    expect(hand, findsOneWidget);
    expect(tester.getTopLeft(hand).dx, lessThan(40));
    expect(tester.widget<Text>(hand).style!.fontFamily, 'serif');
    // Toplam Puanlar tek kart, # rozeti yok, tek harf avatar.
    expect(find.text('Toplam Puanlar'), findsOneWidget);
    expect(find.text('#1'), findsNothing);
    expect(find.text('#2'), findsNothing);
    final totalsCard = find.ancestor(
        of: find.text('Toplam Puanlar'), matching: find.byType(BrandCard));
    expect(find.descendant(of: totalsCard, matching: find.text('E')),
        findsOneWidget);
    expect(find.descendant(of: totalsCard, matching: find.text('EI')),
        findsNothing);
    // Batak etiketleri Android string'leri.
    expect(find.text('İhaleyi alan (Kozcu)'), findsOneWidget);
    expect(find.text('İhale değeri'), findsOneWidget);
    // Geri dairesi var.
    expect(find.byType(BrandBackButton), findsOneWidget);
  });
}
