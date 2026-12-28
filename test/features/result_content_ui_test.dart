import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/features/result/result_content.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget localized(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('beraberlik: iki oyuncunun toplamı eşit → "Tie game" başlığı',
      (tester) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final players = [
      PlayerRecord(id: 1, firstName: 'Ada'),
      PlayerRecord(id: 2, firstName: 'Bora'),
    ];

    await tester.pumpWidget(localized(
      ResultContent(
        type: GameType.pisti,
        config: GameDefinitions.defaultsFor(GameType.pisti),
        players: players,
        totals: {1: 50, 2: 50},
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tie'), findsOneWidget);
    expect(find.text('Ada'), findsOneWidget);
  });

  testWidgets('kazanan: tek oyuncunun toplamı yüksek → "Winner" başlığı',
      (tester) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final players = [
      PlayerRecord(id: 1, firstName: 'Ada'),
      PlayerRecord(id: 2, firstName: 'Bora'),
    ];

    await tester.pumpWidget(localized(
      ResultContent(
        type: GameType.pisti,
        config: GameDefinitions.defaultsFor(GameType.pisti),
        players: players,
        totals: {1: 80, 2: 50},
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Winner'), findsOneWidget);
  });
}
