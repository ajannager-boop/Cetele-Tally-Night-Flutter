import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';

import 'package:cetele/app.dart';
import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/db/providers.dart';
import 'package:cetele/core/settings/settings.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Map<String, Object> initialValues = const {},
  bool skipSplash = false,
}) async {
  SharedPreferences.setMockInitialValues(initialValues);
  final preferences = await SharedPreferences.getInstance();
  final database = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await database.close();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        appDatabaseProvider.overrideWithValue(database),
      ],
      child: CeteleApp(skipSplash: skipSplash),
    ),
  );
}

void main() {
  testWidgets('home screen shows the localized title', (tester) async {
    await pumpApp(tester, initialValues: {'language': 'tr'}, skipSplash: true);

    expect(find.text('Çetele'), findsOneWidget);
  });

  testWidgets('dark theme is the default', (tester) async {
    await pumpApp(tester, skipSplash: true);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('splash advances after three seconds', (tester) async {
    await pumpApp(tester, initialValues: {'language': 'tr'});
    final splashImage = tester.widget<Image>(find.byType(Image));
    expect(splashImage.fit, kIsWeb ? BoxFit.fill : BoxFit.cover);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    expect(find.text('Çetele'), findsOneWidget);
  });

  testWidgets('splash can be skipped with a tap', (tester) async {
    await pumpApp(tester, initialValues: {'language': 'tr'});
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.byType(Image));
    await tester.pump();

    expect(find.text('Çetele'), findsOneWidget);
  });
}
