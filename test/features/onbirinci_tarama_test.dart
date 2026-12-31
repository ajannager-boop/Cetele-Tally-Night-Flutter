// 11. kalite taraması: duyarlı tasarım + erişilebilirlik + tablet.
//
// Ana ekranlar gerçek font metriğiyle (Roboto + serif) sınanır; test
// fontu (Ahem) her glifi kare yaptığı için taşmaları şişirir ve uydurma
// bulgu üretir. Matris: 320/360/412dp telefon, 800/1280dp tablet,
// yatay telefon, textScale 1.0/1.3/2.0, TR/EN, açık/koyu tema, uzun
// oyuncu isimleri. Beklenti: taşma (RenderFlex overflow) yok, buton ve
// çip dokunma hedefleri en az 48dp.
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/db/session_repository.dart';
import 'package:cetele/core/model/game_definitions.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';
import 'package:cetele/core/settings/settings.dart';
import 'package:cetele/core/theme/app_theme.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/account/account_screen.dart';
import 'package:cetele/features/feedback/feedback_screen.dart';
import 'package:cetele/features/game/generic_game_screen.dart';
import 'package:cetele/features/guide/guide_screen.dart';
import 'package:cetele/features/history/history_detail_screen.dart';
import 'package:cetele/features/history/history_screen.dart';
import 'package:cetele/features/home/home_screen.dart';
import 'package:cetele/features/home/splash_screen.dart';
import 'package:cetele/features/kut/kut_setup_screen.dart';
import 'package:cetele/features/players/players_screen.dart';
import 'package:cetele/features/profile/player_profile_screen.dart';
import 'package:cetele/features/result/result_screen.dart';
import 'package:cetele/features/settings/settings_screen.dart';
import 'package:cetele/features/setup/custom_games_screen.dart';
import 'package:cetele/features/setup/generic_setup_screen.dart';
import 'package:cetele/features/sharing/shared_game_screen.dart';
import 'package:cetele/features/sharing/sharing_models.dart';
import 'package:cetele/features/sharing/sharing_service.dart';
import 'package:cetele/features/sharing/tags_screen.dart';
import 'package:cetele/features/statistics/statistics_screen.dart';
import 'package:cetele/features/tools/tools_screen.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

const longNames = [
  'Abdülkadirhan',
  'Meryem Şehrazat',
  'Christopher Alexander',
  'Zeynep Nurhayat',
];

/// Gerçek metrik: Roboto Flutter SDK'sından, serif sistemden (yoksa
/// Roboto serif yerine de yüklenir; başlık genişlikleri yaklaşık olur
/// ama Ahem'den çok daha gerçektir).
Future<void> loadRealFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final robotoDir = root == null
      ? null
      : '$root/bin/cache/dart-sdk/bin/resources/devtools/assets/fonts/Roboto';
  Future<ByteData> bytes(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());
  if (robotoDir == null ||
      !File('$robotoDir/Roboto-Regular.ttf').existsSync()) {
    fail('Roboto test fontu bulunamadı (FLUTTER_ROOT=$root); '
        'taşma testi gerçek metrik olmadan anlamsız.');
  }
  await (FontLoader('Roboto')
        ..addFont(bytes('$robotoDir/Roboto-Regular.ttf'))
        ..addFont(bytes('$robotoDir/Roboto-Medium.ttf'))
        ..addFont(bytes('$robotoDir/Roboto-Bold.ttf')))
      .load();
  const notoSerif = '/usr/share/fonts/truetype/noto/NotoSerif-Regular.ttf';
  const notoSerifBold = '/usr/share/fonts/truetype/noto/NotoSerif-Bold.ttf';
  if (File(notoSerif).existsSync()) {
    await (FontLoader('serif')
          ..addFont(bytes(notoSerif))
          ..addFont(bytes(notoSerifBold)))
        .load();
  } else {
    await (FontLoader('serif')
          ..addFont(bytes('$robotoDir/Roboto-Regular.ttf'))
          ..addFont(bytes('$robotoDir/Roboto-Bold.ttf')))
        .load();
  }
}

/// Uygulama teması + gövde fontu Roboto (cihazda varsayılan sans budur);
/// serif başlıklar korunur.
ThemeData realTheme(Brightness brightness) {
  final base = brightness == Brightness.dark ? AppTheme.dark : AppTheme.light;
  final tt = base.textTheme;
  return base.copyWith(
    textTheme: tt.apply(fontFamily: 'Roboto').copyWith(
          displayLarge: tt.displayLarge,
          displayMedium: tt.displayMedium,
          displaySmall: tt.displaySmall,
          headlineLarge: tt.headlineLarge,
          headlineMedium: tt.headlineMedium,
          headlineSmall: tt.headlineSmall,
        ),
  );
}

class Harness {
  Harness(this.db, this.prefs, this.sessionIds, this.finishedId);
  final AppDatabase db;
  final SharedPreferences prefs;
  final Map<GameType, int> sessionIds;
  final int finishedId;
}

Future<Harness> seed() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final playerRepo = PlayerRepository(db.playerDao);
  for (final name in longNames) {
    await playerRepo.addPlayer(name, '');
  }
  final sessions = SessionRepository(db);
  final players = [
    for (var i = 0; i < 4; i++)
      PlayerRecord(id: i + 1, firstName: longNames[i]),
  ];
  const kutConfig = {
    'mode': 'SELECTABLE',
    'series': '1',
    'firstSpeaker': '1',
    'islerPenalty': '25',
    'speakerBonus': 'false',
    'speakerBonusPoints': '50',
  };
  final ids = <GameType, int>{};
  for (final type in GameType.values) {
    final count = (type == GameType.pisti || type == GameType.tavla) ? 2 : 4;
    final config = type == GameType.kut
        ? kutConfig
        : {
            ...GameDefinitions.defaultsFor(type),
            if (type == GameType.custom) ...{
              'name': 'Özel Oyun Adı Uzun',
              'target': '500',
              'winCondition': 'highest',
            },
          };
    final (id, members) = await sessions.createSession(
      gameType: type.storageKey,
      playersSeatOrder: players.sublist(0, count),
      config: config,
      createdAt: 1000 + type.index,
    );
    for (var round = 1; round <= 3; round++) {
      final roundId = await sessions.createRound(
          sessionId: id, roundIndex: round, createdAt: 2000 + round);
      await sessions.saveScores(
        roundId: roundId,
        sessionPlayerIdByPlayerId: members,
        scoresByPlayerId: {
          for (var i = 0; i < count; i++) i + 1: 120 * round - 30 * i,
        },
        timestamp: 3000 + round,
      );
    }
    ids[type] = id;
  }
  final finishedId = ids[GameType.pisti]!;
  await sessions.finishSession(finishedId, timestamp: 9999);
  return Harness(db, prefs, ids, finishedId);
}

GameTag tag(String id, TagStatus status, {String gameType = 'OKEY_101'}) =>
    GameTag(
      id: id,
      sessionId: 'session-$id',
      ownerUid: 'owner-$id',
      taggedUid: 'me',
      gameType: gameType,
      status: status,
      createdAt: 1700000000000,
      updatedAt: 1700000000000,
      ownerName: 'Christopher Alexander',
      ownerUsername: 'christopher.alexander',
    );

void main() {
  setUpAll(loadRealFonts);

  // (etiket, boyut, textScale, dil, parlaklık)
  final combos = <(String, Size, double, String, Brightness)>[
    ('320 ts2 tr koyu', const Size(320, 640), 2.0, 'tr', Brightness.dark),
    ('320 ts1.3 en açık', const Size(320, 640), 1.3, 'en', Brightness.light),
    ('360 ts1.3 tr koyu', const Size(360, 800), 1.3, 'tr', Brightness.dark),
    ('412 ts1 en koyu', const Size(412, 915), 1.0, 'en', Brightness.dark),
    (
      'tablet800 ts1.3 tr koyu',
      const Size(800, 1280),
      1.3,
      'tr',
      Brightness.dark
    ),
    (
      'tablet1280 ts1 en açık',
      const Size(1280, 800),
      1.0,
      'en',
      Brightness.light
    ),
    (
      'yatay915 ts1.3 tr koyu',
      const Size(915, 412),
      1.3,
      'tr',
      Brightness.dark
    ),
    ('yatay640 ts2 en açık', const Size(640, 320), 2.0, 'en', Brightness.light),
  ];

  Map<String, Widget Function(Harness)> screens() => {
        'ana ekran': (_) => const HomeScreen(),
        'oyun seçimi': (_) => const GameSelectionScreen(),
        'splash': (_) => const SplashScreen(),
        'kurulum batak': (_) => const GenericSetupScreen(type: GameType.batak),
        'kurulum 101': (_) => const GenericSetupScreen(type: GameType.okey101),
        'kurulum tavla': (_) => const GenericSetupScreen(type: GameType.tavla),
        'kurulum king': (_) => const GenericSetupScreen(type: GameType.king),
        'kurulum pişti': (_) => const GenericSetupScreen(type: GameType.pisti),
        'kurulum klasik': (_) =>
            const GenericSetupScreen(type: GameType.okeyClassic),
        'küt kurulum': (_) => const KutSetupScreen(),
        'küt özel seri': (_) => const KutCustomSeriesCreateScreen(),
        'geçmiş': (_) => const HistoryScreen(),
        'geçmiş detay': (h) => HistoryDetailScreen(sessionId: h.finishedId),
        'sonuç': (h) => ResultScreen(sessionId: h.finishedId),
        'etiketler boş': (_) => const TagsScreen(),
        'ayarlar': (_) => const SettingsScreen(),
        'hesap': (_) => const AccountScreen(),
        'araçlar': (_) => const ToolsScreen(),
        'oyuncular': (_) => const PlayersScreen(),
        'oyuncu profili': (_) => const PlayerProfileScreen(
            player: PlayerRecord(id: 1, firstName: 'Abdülkadirhan')),
        'istatistik': (_) => const StatisticsScreen(),
        'rehber': (_) => const GuideScreen(),
        'geri bildirim': (_) => const FeedbackScreen(),
        'özel oyunlar': (_) => const CustomGamesScreen(),
        'özel oyun oluştur': (_) => const CreateCustomGameScreen(),
        for (final type in GameType.values)
          'oyun ${type.name}': (h) =>
              GenericGameScreen(sessionId: h.sessionIds[type]!),
      };

  for (final entry in screens().entries) {
    testWidgets('taşma yok: ${entry.key}', (tester) async {
      final h = await seed();
      // Bellek DB kapatılmaz: açık drift akışları kapanışı kilitliyor.
      for (final (label, size, textScale, lang, brightness) in combos) {
        await pumpScreen(tester, h, entry.value(h),
            size: size,
            textScale: textScale,
            lang: lang,
            brightness: brightness);
        await expectNoOverflow(tester, '${entry.key} [$label]');
        expectTapTargets(tester, '${entry.key} [$label]');

        // Kurulum sihirbazlarının sonraki adımları da sınanır.
        if (entry.key.startsWith('kurulum')) {
          for (final name in longNames) {
            await tapText(tester, name);
          }
          final next = find.byKey(const ValueKey('setup-next'));
          if (next.evaluate().isNotEmpty) {
            await tester.tap(next, warnIfMissed: false);
            await expectNoOverflow(tester, '${entry.key} adım2 [$label]');
            expectTapTargets(tester, '${entry.key} adım2 [$label]');
            await tapText(
                tester, lang == 'tr' ? 'Puan ayarları' : 'Point settings');
            await expectNoOverflow(tester, '${entry.key} adım2 puan [$label]');
          }
        } else if (entry.key == 'küt kurulum') {
          for (final name in longNames) {
            await tapText(tester, name);
          }
          for (var step = 1; step <= 4; step++) {
            final buttons = find.byType(FilledButton);
            if (buttons.evaluate().isEmpty) break;
            await tester.tap(buttons.last, warnIfMissed: false);
            await expectNoOverflow(tester, 'küt kurulum adım$step [$label]');
            expectTapTargets(tester, 'küt kurulum adım$step [$label]');
          }
        } else if (entry.key == 'rehber') {
          await tapText(tester, 'Küt');
          await expectNoOverflow(tester, 'rehber detay [$label]');
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
        drainExceptions(tester);
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('etiketler dolu + paylaşılan oyun taşmaz', (tester) async {
    final h = await seed();
    // Bellek DB kapatılmaz: açık drift akışları kapanışı kilitliyor.
    final tags = [
      tag('1', TagStatus.pending),
      tag('2', TagStatus.accepted, gameType: 'BATAK'),
      tag('3', TagStatus.rejected, gameType: 'KING'),
    ];
    for (final (label, size, textScale, lang, brightness) in combos) {
      await pumpScreen(tester, h, const TagsScreen(),
          size: size,
          textScale: textScale,
          lang: lang,
          brightness: brightness,
          wrap: (child) => ProviderScope(overrides: [
                myTagsProvider.overrideWith((ref) => Stream.value(tags)),
                sharedSessionProvider
                    .overrideWith((ref, sessionId) => Stream.value(null)),
                sharedRoundsProvider
                    .overrideWith((ref, sessionId) => Stream.value(const [])),
              ], child: child));
      await expectNoOverflow(tester, 'etiketler dolu [$label]');
      expectTapTargets(tester, 'etiketler dolu [$label]');

      final view = SharedSessionView(
        id: 'session-2',
        ownerUid: 'owner-2',
        ownerName: 'Christopher Alexander',
        ownerUsername: 'christopher.alexander',
        gameType: 'BATAK',
        status: 'ACTIVE',
        participants: const [
          SharedParticipant(
              name: 'Christopher Alexander',
              colorIndex: 0,
              seatOrder: 0,
              total: 120),
          SharedParticipant(
              name: 'Abdülkadirhan', colorIndex: 1, seatOrder: 1, total: -40),
          SharedParticipant(
              name: 'Meryem Şehrazat', colorIndex: 2, seatOrder: 2, total: 85),
          SharedParticipant(
              name: 'Zeynep Nurhayat', colorIndex: 3, seatOrder: 3, total: 0),
        ],
        roundCount: 3,
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
      );
      await pumpScreen(tester, h, SharedGameScreen(tag: tags[1]),
          size: size,
          textScale: textScale,
          lang: lang,
          brightness: brightness,
          wrap: (child) => ProviderScope(overrides: [
                myTagsProvider.overrideWith((ref) => Stream.value(tags)),
                sharedSessionProvider
                    .overrideWith((ref, sessionId) => Stream.value(view)),
                sharedRoundsProvider
                    .overrideWith((ref, sessionId) => Stream.value(const [])),
              ], child: child));
      await expectNoOverflow(tester, 'paylaşılan oyun [$label]');
      expectTapTargets(tester, 'paylaşılan oyun [$label]');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      drainExceptions(tester);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('dialoglar dar ekran + büyük yazıda taşmaz', (tester) async {
    final h = await seed();
    // Bellek DB kapatılmaz: açık drift akışları kapanışı kilitliyor.
    for (final (size, textScale, lang) in [
      (const Size(320, 640), 2.0, 'tr'),
      (const Size(412, 915), 1.0, 'en'),
      (const Size(640, 320), 2.0, 'en'),
    ]) {
      // Oyuncu ekleme dialogu
      await pumpScreen(tester, h, const PlayersScreen(),
          size: size,
          textScale: textScale,
          lang: lang,
          brightness: Brightness.dark);
      await expectNoOverflow(tester, 'oyuncular dialog öncesi');
      final addButtons = find.byType(FloatingActionButton);
      if (addButtons.evaluate().isNotEmpty) {
        await tester.tap(addButtons.first, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 400));
        await expectNoOverflow(
            tester, 'oyuncu ekle dialogu $size ts$textScale');
        expectTapTargets(tester, 'oyuncu ekle dialogu');
        await tester.tapAt(const Offset(5, 5));
        await tester.pump(const Duration(milliseconds: 300));
        drainExceptions(tester);
      }
      // Aktif oyun silme onayı
      await pumpScreen(tester, h, const HomeScreen(),
          size: size,
          textScale: textScale,
          lang: lang,
          brightness: Brightness.dark);
      await expectNoOverflow(tester, 'ana ekran dialog öncesi');
      final deleteButtons = find.byIcon(Icons.delete_rounded);
      if (deleteButtons.evaluate().isNotEmpty) {
        await tester.ensureVisible(deleteButtons.first);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(deleteButtons.first, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 400));
        await expectNoOverflow(tester, 'silme dialogu $size ts$textScale');
        expectTapTargets(tester, 'silme dialogu');
        await tester.tapAt(const Offset(5, 5));
        await tester.pump(const Duration(milliseconds: 300));
        drainExceptions(tester);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      drainExceptions(tester);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('tablet: içerik genişliği sınırlı, oyun paneli yan yana',
      (tester) async {
    final h = await seed();
    // Bellek DB kapatılmaz: açık drift akışları kapanışı kilitliyor.
    // Kurulum içeriği 840dp'yi aşmaz.
    await pumpScreen(tester, h, const GenericSetupScreen(type: GameType.batak),
        size: const Size(1280, 800),
        textScale: 1,
        lang: 'tr',
        brightness: Brightness.dark);
    await expectNoOverflow(tester, 'tablet kurulum');
    final nextSize = tester.getSize(find.byKey(const ValueKey('setup-next')));
    expect(nextSize.width, lessThanOrEqualTo(840 - 32 + 0.5),
        reason: 'kurulum alt butonu tablet genişliğine yayılmamalı');
    // Ana ekran içeriği 1080dp'yi aşmaz: ayarlar kartı üzerinden ölç.
    await pumpScreen(tester, h, const HomeScreen(),
        size: const Size(1280, 800),
        textScale: 1,
        lang: 'tr',
        brightness: Brightness.dark);
    await expectNoOverflow(tester, 'tablet ana ekran');
    final hero = find.byType(Card).first;
    expect(tester.getSize(hero).width, lessThanOrEqualTo(1080 - 40 + 0.5));
    // Geniş ekranda oyun: giriş paneli skor tablosunun yanında (sağda).
    await pumpScreen(
        tester, h, GenericGameScreen(sessionId: h.sessionIds[GameType.batak]!),
        size: const Size(1280, 800),
        textScale: 1,
        lang: 'tr',
        brightness: Brightness.dark);
    await expectNoOverflow(tester, 'tablet oyun');
    final saveButtons = find.byType(FilledButton);
    expect(saveButtons, findsWidgets);
    final saveCenter = tester.getCenter(saveButtons.first);
    expect(saveCenter.dx, greaterThan(640),
        reason: 'geniş ekranda giriş paneli sağ sütunda olmalı');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    drainExceptions(tester);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  test('tema metin kontrastları WCAG AA (4.5) üstünde', () {
    double luminance(Color c) {
      double channel(double v) => v <= 0.03928
          ? v / 12.92
          : math.pow((v + 0.055) / 1.055, 2.4) as double;
      return 0.2126 * channel(c.r) +
          0.7152 * channel(c.g) +
          0.0722 * channel(c.b);
    }

    double ratio(Color a, Color b) {
      final la = luminance(a);
      final lb = luminance(b);
      final hi = math.max(la, lb);
      final lo = math.min(la, lb);
      return (hi + 0.05) / (lo + 0.05);
    }

    for (final theme in [AppTheme.dark, AppTheme.light]) {
      final scheme = theme.colorScheme;
      final pairs = <(String, Color, Color)>[
        ('onSurface/surface', scheme.onSurface, scheme.surface),
        ('onSurfaceVariant/surface', scheme.onSurfaceVariant, scheme.surface),
        ('primary/surface', scheme.primary, scheme.surface),
        ('secondary/surface', scheme.secondary, scheme.surface),
        ('error/surface', scheme.error, scheme.surface),
        ('onPrimary/primary', scheme.onPrimary, scheme.primary),
        (
          'onPrimaryContainer/primaryContainer',
          scheme.onPrimaryContainer,
          scheme.primaryContainer
        ),
        (
          'onSecondaryContainer/secondaryContainer',
          scheme.onSecondaryContainer,
          scheme.secondaryContainer
        ),
        (
          'onErrorContainer/errorContainer',
          scheme.onErrorContainer,
          scheme.errorContainer
        ),
      ];
      for (final (name, fg, bg) in pairs) {
        expect(ratio(fg, bg), greaterThanOrEqualTo(4.5),
            reason: '${theme.brightness} $name kontrastı düşük');
      }
    }
  });
}

Future<void> pumpScreen(
  WidgetTester tester,
  Harness h,
  Widget screen, {
  required Size size,
  required double textScale,
  required String lang,
  required Brightness brightness,
  Widget Function(Widget child)? wrap,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  final app = ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(h.prefs),
      appDatabaseProvider.overrideWithValue(h.db),
    ],
    child: MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: realTheme(brightness),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: screen,
    ),
  );
  await tester.pumpWidget(wrap == null ? app : wrap(app));
}

void drainExceptions(WidgetTester tester) {
  while (tester.takeException() != null) {}
}

/// Ekranı pompalayıp kaydırılabilirleri sonuna kadar kaydırır; arada
/// oluşan her istisna (özellikle RenderFlex overflow) testi düşürür.
Future<void> expectNoOverflow(WidgetTester tester, String label) async {
  final errors = <Object>[];
  void collect() {
    Object? e;
    while ((e = tester.takeException()) != null) {
      errors.add(e!);
    }
  }

  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 350));
    collect();
  }
  final scrollables = find.byType(Scrollable);
  if (scrollables.evaluate().isNotEmpty) {
    for (var i = 0; i < 4; i++) {
      try {
        await tester.drag(scrollables.first, const Offset(0, -900),
            warnIfMissed: false);
      } catch (_) {
        break;
      }
      await tester.pump(const Duration(milliseconds: 300));
      collect();
    }
  }
  expect(errors, isEmpty, reason: '$label taşma/hata: $errors');
}

/// Buton/çip dokunma hedefleri en az 48dp olmalı. Switch'in iç alanı
/// sayılmaz: SwitchListTile satırının tamamı hedeftir.
void expectTapTargets(WidgetTester tester, String label) {
  for (final type in [
    IconButton,
    FilledButton,
    OutlinedButton,
    TextButton,
    BrandChip,
  ]) {
    for (final element in find.byType(type).evaluate()) {
      final renderObject = element.renderObject;
      if (renderObject is! RenderBox || !renderObject.hasSize) continue;
      final size = renderObject.size;
      expect(size.height, greaterThanOrEqualTo(47.5),
          reason: '$label: $type yüksekliği ${size.height} < 48');
      expect(size.width, greaterThanOrEqualTo(47.5),
          reason: '$label: $type genişliği ${size.width} < 48');
    }
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) return;
  try {
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(finder.first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
  } catch (_) {
    // Öğe kaydırma sonrası görünür değilse adım atlanır; taşma
    // beklentisi yine de ana durumda sınanmış olur.
  }
  drainExceptions(tester);
}
