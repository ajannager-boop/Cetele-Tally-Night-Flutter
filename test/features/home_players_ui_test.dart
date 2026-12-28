import 'package:cetele/app.dart';
import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> mount(WidgetTester tester, AppDatabase db) async {
  SharedPreferences.setMockInitialValues({'language': 'en'});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(overrides: [
    appDatabaseProvider.overrideWithValue(db),
    sharedPreferencesProvider.overrideWithValue(preferences),
  ], child: const CeteleApp(skipSplash: true)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home active games and player create flow', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final playersRepo = PlayerRepository(db.playerDao);
    final adaId = await playersRepo.addPlayer('Ada', 'Lovelace');
    final ada = PlayerRecord(id: adaId, firstName: 'Ada', lastName: 'Lovelace');
    final sessions = SessionRepository(db);
    await sessions.createSession(
        gameType: 'KING', playersSeatOrder: [ada], config: {}, createdAt: 200);
    await sessions.createSession(
        gameType: 'KUT', playersSeatOrder: [ada], config: {}, createdAt: 100);

    await mount(tester, db);
    expect(find.text('Continue Game'), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('Other games in progress (1)'), findsOneWidget);
    await tester.tap(find.text('Other games in progress (1)'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Delete'), findsNWidgets(2));

    await tester.tap(find.text('Players'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Ada Lovelace'), findsAtLeastNWidgets(1));
    await tester.tap(find.byTooltip('Add Player'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.enterText(
        find.widgetWithText(TextField, 'First name'), 'Grace');
    await tester.enterText(
        find.widgetWithText(TextField, 'Last name (optional)'), 'Hopper');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Grace Hopper'), findsOneWidget);
    await tester.tap(find.text('Grace Hopper'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Player Profile'), findsOneWidget);
    expect(
        find.text('Head to Head'), findsNothing); // kafa kafaya yoksa bölüm yok

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
