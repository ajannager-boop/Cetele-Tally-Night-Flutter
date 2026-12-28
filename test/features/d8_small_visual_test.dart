import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/features/game/panels/kut_panel.dart';
import 'package:cetele/features/history/history_detail_screen.dart';
import 'package:cetele/features/kut/kut_setup_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

Widget localized(Widget child) => MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

void main() {
  testWidgets('konuşan: ilk el en baştaki, sonra otomatik sıradaki',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final players = [
      const PlayerRecord(id: 1, firstName: 'Ali'),
      const PlayerRecord(id: 2, firstName: 'Veli'),
      const PlayerRecord(id: 3, firstName: 'Can'),
    ];
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));

    Widget panel(int roundIndex) => localized(Scaffold(
          body: SingleChildScrollView(
            child: KutPanel(
              key: ValueKey(roundIndex),
              players: players,
              config: const {
                'mode': 'SELECTABLE',
                'series': '1',
                'firstSpeaker': '1',
                'speakerBonus': 'false',
              },
              l: l10n,
              roundIndex: roundIndex,
              playedMetas: const [],
              totalsByPlayerId: const {},
              onSave: (_, __) {},
            ),
          ),
        ));

    await tester.pumpWidget(panel(0));
    await tester.pump();
    expect(find.textContaining('Konuşmacı: Ali'), findsOneWidget);

    await tester.pumpWidget(panel(1));
    await tester.pump();
    expect(find.textContaining('Konuşmacı: Veli'), findsOneWidget);

    await tester.pumpWidget(panel(2));
    await tester.pump();
    expect(find.textContaining('Konuşmacı: Can'), findsOneWidget);

    await tester.pumpWidget(panel(3));
    await tester.pump();
    expect(find.textContaining('Konuşmacı: Ali'), findsOneWidget);
  });

  testWidgets('özel seri ayrı ekran: kaydet isim+görevle aktifleşir',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: localized(const KutCustomSeriesCreateScreen()),
    ));
    await tester.pump();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Özel Seri Oluştur'), findsOneWidget);
    final save = tester.widget<FilledButton>(
        find.byKey(const ValueKey('kut-custom-series-save')));
    expect(save.onPressed, isNull);

    await tester.enterText(
        find.byKey(const ValueKey('kut-custom-series-name')), 'Benim Serim');
    await tester.pump();
    // Görev ekle (ilk uygun görev satırı)
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump();

    final save2 = tester.widget<FilledButton>(
        find.byKey(const ValueKey('kut-custom-series-save')));
    expect(save2.onPressed, isNotNull);
    expect(find.textContaining('1 görev seçildi'), findsOneWidget);
  });

  test('geçmiş grafik renkleri Android paleti', () {
    expect(historyChartColors, const [
      Color(0xFF0C6B4F),
      Color(0xFFB5502E),
      Color(0xFF3366CC),
      Color(0xFF8F6B14),
    ]);
  });
}
