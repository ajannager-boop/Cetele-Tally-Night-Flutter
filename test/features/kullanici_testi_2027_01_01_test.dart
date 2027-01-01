import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/theme/app_theme.dart';
import 'package:cetele/core/theme/brand_background.dart';
import 'package:cetele/core/widgets/app_navigator.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/game/panels/okey101_panel.dart';
import 'package:cetele/features/game/panels/tavla_panel.dart';
import 'package:cetele/features/home/home_screen.dart';
import 'package:cetele/features/result/result_content.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 2027-01-01 Android kullanıcı testi bulgularının regresyonları:
/// snackbar kuyruğu, AppBar çakışması, tam genişlik çipler,
/// semantics clickable, tehlikeli varsayılanlar, sonuç başlığı.
/// Aynı ekranlar web genişliğinde (1280) de denetlenir.
Widget wrap(Widget child, {Size size = const Size(390, 844)}) => MaterialApp(
      theme: AppTheme.dark,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorObservers: [appNavigationObserver],
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(body: child),
      ),
    );

const players = [
  PlayerRecord(id: 1, firstName: 'Ali'),
  PlayerRecord(id: 2, firstName: 'Veli'),
  PlayerRecord(id: 3, firstName: 'Ayşe'),
  PlayerRecord(id: 4, firstName: 'Fatma'),
];

void main() {
  testWidgets('BrandChip Wrap içinde tam genişliğe yayılmaz, yan yana dizilir',
      (tester) async {
    await tester.pumpWidget(wrap(
      Align(
        alignment: Alignment.topLeft,
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          BrandChip(label: 'Tümü', selected: true, onSelected: () {}),
          BrandChip(label: 'King', selected: false, onSelected: () {}),
          BrandChip(label: 'Batak', selected: false, onSelected: () {}),
        ]),
      ),
    ));
    await tester.pumpAndSettle();
    final tumu = tester.getRect(find.widgetWithText(BrandChip, 'Tümü'));
    final king = tester.getRect(find.widgetWithText(BrandChip, 'King'));
    expect(tumu.width, lessThan(200));
    expect(king.top, tumu.top, reason: 'aynı satırda olmalı');
    expect(king.left, greaterThan(tumu.right));
  });

  testWidgets('BrandChip ve IntStepper semantics dokunma eylemi taşır',
      (tester) async {
    final handle = tester.ensureSemantics();
    var chipTaps = 0;
    var stepperValue = 0;
    await tester.pumpWidget(wrap(Column(children: [
      BrandChip(
          label: 'Seçenek', selected: true, onSelected: () => chipTaps++),
      IntStepper(
          value: 0,
          min: 0,
          max: 13,
          onChanged: (v) => stepperValue = v),
    ])));
    await tester.pumpAndSettle();

    final chipNode = tester.getSemantics(find.text('Seçenek'));
    expect(chipNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(chipNode.getSemanticsData().flagsCollection.isSelected,
        ui.Tristate.isTrue);
    tester.semantics.performAction(
        find.semantics.byLabel('Seçenek'), SemanticsAction.tap);
    expect(chipTaps, 1);

    final plusNode = tester.getSemantics(find.text('+'));
    expect(plusNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    tester.semantics.performAction(
        find.semantics.byLabel('Artır'), SemanticsAction.tap);
    expect(stepperValue, 1);
    handle.dispose();
  });

  testWidgets('AppBar içerikle çakışmaz (durum çubuğu payı dahil)',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: const BrandAppBar(title: 'Oyuncu Seçimi'),
        body: BrandBackground(
          child: SafeArea(
            minimum: const EdgeInsets.only(top: 64),
            child: ListView(children: const [
              BrandCard(
                  key: ValueKey('first-card'), child: Text('İlk kart')),
            ]),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final appBar = tester.getRect(find.byType(BrandAppBar));
    final card = tester.getRect(find.byKey(const ValueKey('first-card')));
    expect(card.top, greaterThanOrEqualTo(appBar.bottom - 0.5));
  });

  testWidgets('snackbar kuyruğa girmez ve sayfa değişince temizlenir',
      (tester) async {
    await tester.pumpWidget(wrap(Builder(builder: (context) {
      return Column(children: [
        FilledButton(
          onPressed: () => showBrandSnackBar(context, 'Birinci'),
          child: const Text('göster1'),
        ),
        FilledButton(
          onPressed: () => showBrandSnackBar(context, 'İkinci'),
          child: const Text('göster2'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('Yeni sayfa')))),
          child: const Text('git'),
        ),
      ]);
    })));
    await tester.tap(find.text('göster1'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Birinci'), findsOneWidget);
    await tester.tap(find.text('göster2'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Birinci'), findsNothing);
    expect(find.text('İkinci'), findsOneWidget);
    await tester.tap(find.text('git'));
    await tester.pumpAndSettle();
    expect(find.text('Yeni sayfa'), findsOneWidget);
    expect(find.text('İkinci'), findsNothing);
  });

  testWidgets('101: bitiren ve durumlar seçilmeden kaydet pasif + ipucu',
      (tester) async {
    Map<int, int>? saved;
    await tester.pumpWidget(wrap(
      SingleChildScrollView(
        child: Builder(builder: (context) {
          final l = AppLocalizations.of(context)!;
          return Okey101Panel(
            players: players,
            config: const {},
            l: l,
            onSave: (scores, meta) => saved = scores,
          );
        }),
      ),
      size: const Size(390, 1200),
    ));
    await tester.pumpAndSettle();
    final saveButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Eli Kaydet'));
    expect(saveButton.onPressed, isNull);
    expect(find.textContaining('bitireni seçin'), findsOneWidget);

    await tester.tap(find.text('Bitiren yok (taşlar bitti)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('durumu seçilmeyen'), findsOneWidget);

    // Her oyuncu için "Açamadı" durumu açıkça seçilir.
    final notOpen = find.text('Açamadı');
    expect(notOpen, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      await tester.ensureVisible(notOpen.at(i));
      await tester.tap(notOpen.at(i));
      await tester.pumpAndSettle();
    }
    final enabledButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Eli Kaydet'));
    expect(enabledButton.onPressed, isNotNull);
    await tester.ensureVisible(find.text('Eli Kaydet'));
    await tester.tap(find.text('Eli Kaydet'));
    await tester.pumpAndSettle();
    expect(saved, isNotNull);
  });

  testWidgets('Tavla: kazanan seçilmeden ipucu görünür', (tester) async {
    await tester.pumpWidget(wrap(Builder(builder: (context) {
      final l = AppLocalizations.of(context)!;
      return TavlaPanel(
        players: players.sublist(0, 2),
        config: const {},
        l: l,
        onSave: (scores, meta) {},
      );
    })));
    await tester.pumpAndSettle();
    expect(find.text('Kaydetmek için kazananı seçin.'), findsOneWidget);
    await tester.tap(find.text('Ali'));
    await tester.pumpAndSettle();
    expect(find.text('Kaydetmek için kazananı seçin.'), findsNothing);
  });

  testWidgets('King erken bitirme: iç doğrulama sızmaz, kazanan adı görünür',
      (tester) async {
    await tester.pumpWidget(wrap(
      const SingleChildScrollView(
        child: ResultContent(
          type: GameType.king,
          config: {},
          players: players,
          totals: {1: -390, 2: 100, 3: 50, 4: 0},
          earlyFinish: true,
        ),
      ),
      size: const Size(390, 1200),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('beklenenle uyuşmuyor'), findsNothing);
    expect(find.text('Kazanan'), findsOneWidget);
    // Başlık altında kazanan adı (en yüksek toplam: beraberlikte ilk).
    expect(find.textContaining('Veli'), findsWidgets);
  });

  testWidgets('sonuç: kaybeden işaretlenir, el dökümü görünür',
      (tester) async {
    await tester.pumpWidget(wrap(
      const SingleChildScrollView(
        child: ResultContent(
          type: GameType.okey101,
          config: {},
          players: players,
          totals: {1: 10, 2: 50, 3: 90, 4: 300},
          handScores: [
            (roundIndex: 1, scores: {1: 10, 2: 50, 3: 90, 4: 300}),
          ],
        ),
      ),
      size: const Size(390, 1400),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Ali'), findsWidgets);
    expect(find.text('Kaybeden'), findsOneWidget);
    expect(find.text('El el puanlar'), findsOneWidget);
  });

  testWidgets('oyun seçici telefonda tüm oyunlar kaydırılmadan görünür',
      (tester) async {
    tester.view.physicalSize = const Size(411, 914);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const GameSelectionScreen(),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final custom = find.text('Özel oyun');
    expect(custom, findsOneWidget);
    expect(tester.getRect(custom).bottom, lessThanOrEqualTo(914));
  });

  testWidgets('web genişliği 1280: oyun seçici ve çipler taşmasız',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const GameSelectionScreen(),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Özel oyun'), findsOneWidget);
  });
}
