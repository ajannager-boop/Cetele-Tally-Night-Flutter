import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cetele/core/theme/app_theme.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/core/widgets/game_name.dart';
import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';

Widget localized(Widget child) => MaterialApp(
      locale: const Locale('tr'),
      theme: AppTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('D9 ortak: BrandCard 16, avatar 48/16 kalın, geri çerçevesiz',
      (tester) async {
    await tester.pumpWidget(localized(const Column(children: [
      BrandCard(child: Text('kart')),
      PlayerAvatar(label: 'AB', colorIndex: 0),
      BrandBackButton(),
    ])));
    await tester.pump();
    final paddings = tester
        .widgetList<Padding>(find.descendant(
            of: find.byType(BrandCard), matching: find.byType(Padding)))
        .map((p) => p.padding);
    expect(paddings, contains(const EdgeInsets.all(16)));
    expect(tester.getSize(find.byType(PlayerAvatar)), const Size(48, 48));
    final initials = tester.widget<Text>(find.text('AB'));
    expect(initials.style?.fontSize, 16);
    expect(initials.style?.fontWeight, FontWeight.w700);
    final back = tester.widget<Container>(find
        .descendant(
            of: find.byType(BrandBackButton), matching: find.byType(Container))
        .first);
    expect((back.decoration as BoxDecoration).border, isNull);
  });

  testWidgets('D9 EmptyState 88 rozet + headlineSmall, BrandLoading metni',
      (tester) async {
    await tester.pumpWidget(localized(const EmptyState(
        icon: Icons.history_rounded, message: 'Boş', subtitle: 'alt')));
    await tester.pump();
    expect(find.byIcon(Icons.history_rounded), findsOneWidget);
    final icon = tester.widget<Icon>(find.byIcon(Icons.history_rounded));
    expect(icon.size, 44);
    expect(icon.color, BrandColors.gold);

    await tester.pumpWidget(localized(const BrandLoading()));
    await tester.pump();
    expect(find.text('Çetele yükleniyor'), findsOneWidget);
    final spinner = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator));
    expect(spinner.color, BrandColors.gold);
  });

  testWidgets('D9 stepper −/+ metni, sınırda soluk değil', (tester) async {
    var value = 0;
    await tester.pumpWidget(localized(StatefulBuilder(
      builder: (context, setState) => IntStepper(
        value: value,
        min: 0,
        max: 2,
        onChanged: (v) => setState(() => value = v),
      ),
    )));
    await tester.pump();
    expect(find.text('−'), findsOneWidget);
    expect(find.text('+'), findsOneWidget);
    expect(find.byType(Opacity), findsNothing);
    await tester.tap(find.text('−')); // sınırda kalır, çökmez
    await tester.pump();
    expect(value, 0);
    await tester.tap(find.text('+'));
    await tester.pump();
    expect(value, 1);
  });

  test('D9 TextField tema çerçeveli radius 14', () {
    final border = AppTheme.dark.inputDecorationTheme.border;
    expect(border, isA<OutlineInputBorder>());
    expect(
        (border as OutlineInputBorder).borderRadius, BorderRadius.circular(14));
  });

  test('D9 özel oyun adı başlıkta kendi adı', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(gameTitleOf(l10n, GameType.custom, const {'name': 'Benim Oyunum'}),
        'Benim Oyunum');
    expect(gameTitleOf(l10n, GameType.custom, const {}), 'Özel oyun');
    expect(gameTitleOf(l10n, GameType.batak, const {'name': 'X'}), 'Batak');
  });
}
