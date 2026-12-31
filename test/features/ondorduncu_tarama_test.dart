import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/features/setup/generic_setup_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// isDuplicate'i yavaşlatan repo: çift dokunma yarışı deterministik olur.
class _SlowPlayerRepository extends PlayerRepository {
  _SlowPlayerRepository(super.dao);

  @override
  Future<bool> isDuplicate(String firstName, String lastName,
      {int? excludeId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return super.isDuplicate(firstName, lastName, excludeId: excludeId);
  }
}

void main() {
  testWidgets('14. tur: kurulumda oyuncu ekle çift dokunma tek oyuncu yaratır',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    // db.close() aktif watch stream'leriyle asılır; bellek içi DB kapanmadan bırakılır.

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        playerRepositoryProvider
            .overrideWithValue(_SlowPlayerRepository(db.playerDao)),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GenericSetupScreen(type: GameType.king),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.text('Add Player'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.enterText(
        find.byKey(const ValueKey('setup-add-first-name')), 'Ada');

    // Kaydetme sürerken ikinci dokunma: düğme kilitli olmalı.
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pump();
    final addButton =
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Add'));
    expect(addButton.onPressed, isNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Add'),
        warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final players = await db.select(db.players).get();
    expect(players, hasLength(1));
    expect(players.single.firstName, 'Ada');
    // Diyalog kapandı, eklenen oyuncu seçili listede.
    expect(find.byKey(const ValueKey('setup-add-first-name')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('14. tur: kayıt sürerken diyalog kapatılamaz (iptal kilitli)',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    // db.close() aktif watch stream'leriyle asılır; bellek içi DB kapanmadan bırakılır.

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        playerRepositoryProvider
            .overrideWithValue(_SlowPlayerRepository(db.playerDao)),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GenericSetupScreen(type: GameType.king),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.text('Add Player'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.enterText(
        find.byKey(const ValueKey('setup-add-first-name')), 'Grace');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pump();

    final cancelButton =
        tester.widget<TextButton>(find.widgetWithText(TextButton, 'Cancel'));
    expect(cancelButton.onPressed, isNull);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(await db.select(db.players).get(), hasLength(1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
