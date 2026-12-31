import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/app.dart';
import 'package:cetele/core/backup/backup_file_service.dart';
import 'package:cetele/core/backup/backup_manager.dart';
import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/features/feedback/feedback_screen.dart';
import 'package:cetele/features/settings/settings_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

import '../core/backup_fixtures.dart';

Widget localized(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

Future<void> settle(WidgetTester tester, [int repetitions = 4]) async {
  for (var i = 0; i < repetitions; i++) {
    // Yedek ayrıştırması compute isolate'inde; gerçek async'e izin ver.
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }
}

class _FakeBackupFileService implements BackupFileService {
  String? pickText;
  String? savedFileName;
  String? savedText;

  @override
  Future<bool> save({required String fileName, required String text}) async {
    savedFileName = fileName;
    savedText = text;
    return true;
  }

  @override
  Future<String?> pick() async => pickText;
}

void main() {
  testWidgets('ayarlar: dil, tema ve anahtarlar tercihlere yazılır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          appDatabaseProvider.overrideWithValue(db),
          backupFileServiceProvider.overrideWithValue(_FakeBackupFileService()),
        ],
        child: localized(const SettingsScreen()),
      ));
      await settle(tester);

      // Varsayılanlar: dil sistem, tema koyu
      expect(preferences.getString('language'), isNull);
      expect(preferences.getString('theme'), isNull);
      // Android paritesi: dil/tema çip değil radyo satırı.
      expect(find.widgetWithText(BrandChip, 'Dark'), findsNothing);
      expect(find.byIcon(Icons.radio_button_checked_rounded), findsWidgets);

      await tester.tap(find.text('Türkçe'));
      await settle(tester);
      expect(preferences.getString('language'), 'tr');

      await tester.tap(find.text('Light'));
      await settle(tester);
      expect(preferences.getString('theme'), 'light');

      await tester.tap(find.text('Sound'));
      await settle(tester);
      expect(preferences.getBool('sound'), isFalse);

      await tester.tap(find.text('Keep Screen On'));
      await settle(tester);
      expect(preferences.getBool('keep_screen_on'), isTrue);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });

  testWidgets('ayarlar: dil değişince uygulama anında yerelleşir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'language': 'en'});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const CeteleApp(skipSplash: true),
      ));
      await settle(tester);

      // İngilizce ana sayfa → ayarlar
      await tester.tap(find.byTooltip('Settings'));
      await settle(tester);
      expect(find.text('Settings'), findsOneWidget);

      // Türkçe seç → ekran anında Türkçe
      await tester.tap(find.text('Türkçe'));
      await settle(tester);
      expect(find.text('Ayarlar'), findsOneWidget);
      expect(preferences.getString('language'), 'tr');

      // Tema açık → uygulama açık temaya geçer
      await tester.tap(find.text('Açık'));
      await settle(tester);
      expect(preferences.getString('theme'), 'light');
      final context = tester.element(find.byType(SettingsScreen));
      expect(Theme.of(context).brightness, Brightness.light);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });

  testWidgets('yedek dışa aktarma cetele-yedek.json adıyla kaydeder', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final fake = _FakeBackupFileService();

    try {
      await BackupManager.importJson(db, backupJson());
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          appDatabaseProvider.overrideWithValue(db),
          backupFileServiceProvider.overrideWithValue(fake),
        ],
        child: localized(const SettingsScreen()),
      ));
      await settle(tester);

      await tester.tap(find.text('Export'));
      await settle(tester);

      expect(fake.savedFileName, 'cetele-yedek.json');
      expect(fake.savedText, contains('"app": "cetele"'));
      expect(fake.savedText, contains('"firstName": "Ali"'));
      expect(find.text('Backup saved.'), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });

  testWidgets('yedek içe aktarma: önizleme sayıları + onaylı geri yükleme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final fake = _FakeBackupFileService()..pickText = backupJson();

    try {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          appDatabaseProvider.overrideWithValue(db),
          backupFileServiceProvider.overrideWithValue(fake),
        ],
        child: localized(const SettingsScreen()),
      ));
      await settle(tester);

      await tester.tap(find.text('Import'));
      await settle(tester);

      // Önizleme diyaloğu sayıları + üzerine yazma uyarısı
      expect(
        find.text(
            'Backup contains 2 players, 1 game (0 in progress), and 1 round record.'),
        findsOneWidget,
      );
      expect(
        find.text(
            'Current data will be deleted and the backup loaded. Are you sure?'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(TextButton, 'OK'));
      await settle(tester);
      expect(find.text('Backup restored.'), findsOneWidget);

      final players = await db.select(db.players).get();
      expect(players, hasLength(2));
      expect(players.map((p) => p.firstName), containsAll(['Ali', 'Veli']));
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });

  testWidgets('bozuk yedek: hata mesajı, veri korunur', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final fake = _FakeBackupFileService()..pickText = '{broken';
    addTearDown(db.close);

    await BackupManager.importJson(db, backupJson());
    final before = await BackupManager.exportJson(db);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        appDatabaseProvider.overrideWithValue(db),
        backupFileServiceProvider.overrideWithValue(fake),
      ],
      child: localized(const SettingsScreen()),
    ));
    await settle(tester);

    await tester.tap(find.text('Import'));
    await settle(tester);

    expect(
      find.text('This file is not a valid Çetele backup, or it was '
          'created by a newer version. Your data was not changed.'),
      findsOneWidget,
    );
    expect(find.text('Backup restored.'), findsNothing);
    expect(await BackupManager.exportJson(db), before);
  });

  testWidgets('10 MB üstü yedek reddedilir', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final fake = _FakeBackupFileService()
      ..pickText = 'x' * (maxBackupBytes + 1);
    addTearDown(db.close);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        appDatabaseProvider.overrideWithValue(db),
        backupFileServiceProvider.overrideWithValue(fake),
      ],
      child: localized(const SettingsScreen()),
    ));
    await settle(tester);

    await tester.tap(find.text('Import'));
    await settle(tester);

    expect(find.text('File is too large (max 10 MB).'), findsOneWidget);
  });

  testWidgets('geri bildirim: Formspree alanlarıyla gönderilir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    http.Request? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response('{"ok":true}', 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        feedbackClientProvider.overrideWithValue(client),
        feedbackDeviceBuilderProvider.overrideWithValue(
            (locale) async => 'Çetele 1.0.0 · TestOS · $locale'),
      ],
      child: localized(const FeedbackScreen()),
    ));
    await settle(tester);

    // Varsayılan kategori Öneri
    final suggestion =
        tester.widget<BrandChip>(find.widgetWithText(BrandChip, 'Suggestion'));
    expect(suggestion.selected, isTrue);

    // Mesaj zorunlu: boşken gönderilmez
    await tester.tap(find.text('Send'));
    await tester.pump();
    expect(find.text('Please write a message'), findsOneWidget);
    expect(captured, isNull);

    await tester.tap(find.widgetWithText(BrandChip, 'Complaint'));
    await tester.pump();
    await tester.enterText(
        find.widgetWithText(TextField, 'Your name (optional)'), 'Ada');
    await tester.enterText(
        find.widgetWithText(TextField, 'Your message'), 'Harika uygulama');
    await tester.tap(find.text('Send'));
    await settle(tester);

    // Başarı ekranı
    expect(find.text('Message received'), findsOneWidget);
    expect(captured, isNotNull);
    expect(captured!.method, 'POST');
    expect(captured!.url.toString(), 'https://formspree.io/f/mljnblzk');
    expect(captured!.headers['content-type'],
        contains('application/x-www-form-urlencoded'));
    final body = Uri.splitQueryString(captured!.body);
    expect(body['category'], 'Complaint'); // ham anahtar değil
    expect(body['name'], 'Ada');
    expect(body['message'], 'Harika uygulama');
    expect(body['device'], isNotEmpty);
    expect(body['_subject'], contains('Complaint'));
  });

  testWidgets('geri bildirim hatası: Tekrar dene + E-postayla gönder', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async => http.Response('err', 500));
    addTearDown(client.close);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        feedbackClientProvider.overrideWithValue(client),
        feedbackDeviceBuilderProvider.overrideWithValue(
            (locale) async => 'Çetele 1.0.0 · TestOS · $locale'),
      ],
      child: localized(const FeedbackScreen()),
    ));
    await settle(tester);

    await tester.enterText(
        find.widgetWithText(TextField, 'Your message'), 'Bir sorun var');
    await tester.tap(find.text('Send'));
    await settle(tester);

    expect(
        find.text(
            'Could not send the message. Check your connection and try again.'),
        findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Try again'), findsOneWidget);
    expect(
        find.widgetWithText(OutlinedButton, 'Send via email'), findsOneWidget);
  });
}
