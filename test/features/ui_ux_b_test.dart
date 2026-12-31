import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/theme/app_theme.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/batak/batak_engine.dart';
import 'package:cetele/features/game/panels/batak_panel.dart';
import 'package:cetele/features/home/home_screen.dart';
import 'package:cetele/features/tools/tools_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Görev B UI/UX: Backgammon kartı tek satır, Tools sıkı yerleşim,
/// oyun panellerinde gizli yatay çip listesi yok.
Widget wrap(Widget child, Size size, {Locale locale = const Locale('en')}) =>
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.dark,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: child,
        ),
      ),
    );

void setView(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Finder cardOf(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(BrandCard));

void main() {
  testWidgets('Backgammon basligi her genislikte tek satir, kartlar esit',
      (tester) async {
    for (final size in const [
      Size(1280, 900),
      Size(900, 1100),
      Size(700, 1100),
      Size(390, 1400),
      Size(320, 1400),
    ]) {
      setView(tester, size);
      await tester.pumpWidget(wrap(const GameSelectionScreen(), size));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
      final rect = tester.getRect(find.text('Backgammon'));
      // titleLarge tek satır ~28dp; bölünseydi iki satır olurdu.
      expect(rect.height, lessThan(34), reason: '$size $rect');
      expect(rect.right, lessThanOrEqualTo(size.width), reason: '$size');
      if (size.width >= 1200) {
        final heights = [
          for (final name in ['Americano', 'King', '101 Okey', 'Classic Okey'])
            tester.getSize(cardOf(name)).height,
        ];
        expect(heights.toSet(), hasLength(1), reason: 'satır eşit: $heights');
      }
    }
  });

  testWidgets('Tools masaustu: sutunlar sikı, bosluk yok, baslik tek',
      (tester) async {
    const size = Size(1280, 1000);
    setView(tester, size);
    await tester.pumpWidget(wrap(const ToolsScreen(), size));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Yinelenen iç "Timer" etiketi kaldırıldı.
    expect(find.text('Timer'), findsOneWidget);
    final coin = tester.getRect(cardOf('Coin Flip'));
    final names = tester.getRect(cardOf('Name Picker'));
    final dice = tester.getRect(cardOf('Dice'));
    final timer = tester.getRect(cardOf('Timer'));
    // Kısa kartın altında büyük boşluk yok: aralık tam 16.
    expect(names.top - coin.bottom, closeTo(16, 0.1));
    expect(timer.top - dice.bottom, closeTo(16, 0.1));
    // İki sütun yan yana.
    expect(coin.left, greaterThan(dice.right));
    expect(names.left, coin.left);
    expect(timer.left, dice.left);
  });

  testWidgets('Tools telefonda zar ve sure cipleri dengeli, 48dp alti yok',
      (tester) async {
    for (final size in const [Size(360, 1400), Size(320, 1400)]) {
      setView(tester, size);
      await tester.pumpWidget(wrap(const ToolsScreen(), size));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
      final diceChips = [
        for (var i = 1; i <= 6; i++)
          tester.getRect(find.widgetWithText(BrandChip, '$i')),
      ];
      // Dar ekranda 3+3 dengeli iki satır (5+1 sarma yok).
      expect(diceChips.map((r) => r.top).toSet(), hasLength(2),
          reason: 'zar çipleri dengeli $size');
      for (final r in diceChips) {
        expect(r.width, greaterThanOrEqualTo(48), reason: 'dokunma $r');
        expect(r.height, greaterThanOrEqualTo(48), reason: 'dokunma $r');
      }
      final widths = diceChips.map((r) => r.width.round()).toSet();
      expect(widths, hasLength(1), reason: 'eşit genişlik $widths');
      expect(diceChips.last.right, lessThanOrEqualTo(size.width - 16));
      final timerChips = [
        for (final m in [1, 5, 10, 15, 30])
          tester.getRect(find.widgetWithText(BrandChip, '$m min')),
      ];
      expect(timerChips.map((r) => r.top).toSet().length, lessThanOrEqualTo(2),
          reason: 'süre çipleri dengeli $size');
      for (final r in timerChips) {
        expect(r.width, greaterThanOrEqualTo(48), reason: 'dokunma $r');
      }
    }
  });

  testWidgets('Batak ihale cipleri gizlenmeden tumu gorunur', (tester) async {
    const size = Size(360, 1400);
    setView(tester, size);
    const players = [
      PlayerRecord(id: 1, firstName: 'Ada'),
      PlayerRecord(id: 2, firstName: 'Ece'),
      PlayerRecord(id: 3, firstName: 'Can'),
      PlayerRecord(id: 4, firstName: 'Deniz'),
    ];
    await tester.pumpWidget(wrap(
      Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Builder(
            builder: (context) => BatakPanel(
              players: players,
              config: const {},
              l: AppLocalizations.of(context)!,
              onSave: (_, __) {},
            ),
          ),
        ),
      ),
      size,
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Yatay kaydırılabilir alan yok; her ihale seçeneği ekran içinde.
    final horizontal = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.right);
    expect(horizontal, findsNothing);
    for (final bid in BatakEngine.bidOptions(BatakEngine.modeAuction)) {
      final rect = tester.getRect(find.widgetWithText(BrandChip, '$bid'));
      expect(rect.right, lessThanOrEqualTo(size.width), reason: 'ihale $bid');
      expect(rect.left, greaterThanOrEqualTo(0), reason: 'ihale $bid');
    }
  });
}
