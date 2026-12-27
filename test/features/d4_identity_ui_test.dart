import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/theme/app_theme.dart';
import 'package:cetele/core/widgets/adaptive.dart';
import 'package:cetele/core/widgets/brand_widgets.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/home/home_screen.dart';
import 'package:cetele/features/result/share_card.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget wrap(Widget child, {Size size = const Size(400, 800)}) => MaterialApp(
      theme: AppTheme.dark,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(body: child),
      ),
    );

void main() {
  test('game accents and avatar gradients match Android Brand.kt', () {
    expect(gameAccent(GameType.king).$2, BrandColors.gold);
    expect(gameAccent(GameType.tavla).$2, const Color(0xFFD98E4A));
    expect(gameAccent(GameType.king), isNot(gameAccent(GameType.tavla)));
    expect(avatarGradients.length, 8);
    expect(avatarGradients[2].$1, BrandColors.tea);
  });

  testWidgets('every game has its own glyph painter', (tester) async {
    await tester.pumpWidget(wrap(Row(children: [
      for (final type in GameType.values) GameGlyph(type: type),
    ])));
    final painters = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter.runtimeType)
        .toList();
    expect(find.byType(GameGlyph), findsNWidgets(GameType.values.length));
    expect(painters.length, greaterThanOrEqualTo(GameType.values.length));
  });

  testWidgets('player avatar is a gradient squircle with cream initials',
      (tester) async {
    await tester.pumpWidget(
        wrap(const PlayerAvatar(label: 'AL', colorIndex: 9, radius: 24)));
    final container = tester.widget<Container>(find
        .descendant(
            of: find.byType(PlayerAvatar), matching: find.byType(Container))
        .first);
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.gradient, isA<LinearGradient>());
    expect(decoration.shape, BoxShape.rectangle);
    final text = tester.widget<Text>(find.text('AL'));
    expect(text.style!.color, BrandColors.cream);
  });

  testWidgets('adaptive breakpoints 600/840 and dialog cap 560',
      (tester) async {
    for (final (width, wide, expanded) in [
      (599.0, false, false),
      (600.0, true, false),
      (839.0, true, false),
      (840.0, true, true),
    ]) {
      late bool w, e;
      await tester.pumpWidget(wrap(Builder(builder: (context) {
        w = Adaptive.isWide(context);
        e = Adaptive.isExpanded(context);
        return const SizedBox.shrink();
      }), size: Size(width, 800)));
      expect((w, e), (wide, expanded), reason: 'width $width');
    }
    expect(AppTheme.dark.dialogTheme.constraints!.maxWidth, 560);
    expect(AppTheme.light.dialogTheme.constraints!.maxWidth, 560);
  });

  testWidgets('share card renders and captures a 1080px PNG', (tester) async {
    final key = GlobalKey();
    const players = [
      PlayerRecord(id: 1, firstName: 'Ada', lastName: 'Lovelace'),
      PlayerRecord(id: 2, firstName: 'Grace', lastName: 'Hopper'),
    ];
    await tester.pumpWidget(wrap(
      FittedBox(
        child: RepaintBoundary(
          key: key,
          child: const ScoreShareCard(
            type: GameType.king,
            config: {},
            players: players,
            totals: {1: 120, 2: 80},
            dateText: '27 Ara 2026',
          ),
        ),
      ),
      size: const Size(600, 900),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kazanan:'), findsOneWidget);
    expect(find.text('OYUNCU'), findsOneWidget);
    final png = await tester.runAsync(() => captureShareCardPng(key));
    expect(png, isNotNull);
    // PNG IHDR genişliği: bayt 16-19 big-endian.
    final width = (png![16] << 24) | (png[17] << 16) | (png[18] << 8) | png[19];
    expect(width, 1080);
  });

  testWidgets('game selection uses gradient badges with glyphs',
      (tester) async {
    await tester.pumpWidget(
        wrap(const GameSelectionScreen(), size: const Size(500, 1000)));
    await tester.pumpAndSettle();
    expect(find.byType(GradientBadge), findsAtLeastNWidgets(4));
    expect(find.byType(GameGlyph), findsAtLeastNWidgets(4));
  });
}
