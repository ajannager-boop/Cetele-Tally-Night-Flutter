import 'dart:io';

import 'package:cetele/core/model/game_type.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/core/widgets/game_name.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('kurallar: etiket aynanın sahibine bağlı, users listelenemez', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('hasAcceptedTag(id, resource.data.ownerUid)'));
    expect(rules, contains('get(tagPath).data.ownerUid == ownerUid'));
    expect(rules, contains('allow list: if false;'));
    // Etiket gerçek aynaya ve katılımcıya bağlı.
    expect(rules, contains('data.participantUids'));
    // Engeli yalnız engelleyen kaldırır.
    expect(
        rules,
        contains(
            'allow delete: if signedIn()\n        && resource.data.blockerUid == request.auth.uid;'));
  });

  testWidgets('üst bar içeriği örtmez, özel oyun boş adı başlık olmaz',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            final l = AppLocalizations.of(context)!;
            return Scaffold(
              extendBodyBehindAppBar: true,
              appBar: const BrandAppBar(title: 'Başlık'),
              body: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(top: 64),
                child: Column(children: [
                  Text(
                    gameTitleOf(l, GameType.custom, const {'name': '   '}),
                    key: const ValueKey('first-content'),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final contentTop =
        tester.getTopLeft(find.byKey(const ValueKey('first-content'))).dy;
    expect(contentTop, greaterThanOrEqualTo(64));
    expect(find.text('Özel oyun'), findsOneWidget);
  });
}
