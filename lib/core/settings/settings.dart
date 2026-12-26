import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('SharedPreferences must be initialized in main.'),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

final appSettingsProvider = Provider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).read(),
);

class AppSettings {
  const AppSettings({required this.locale, required this.themeMode});

  final Locale? locale;
  final ThemeMode themeMode;
}

class SettingsRepository {
  const SettingsRepository(this._preferences);

  final SharedPreferences _preferences;

  AppSettings read() {
    final language = _preferences.getString('language') ?? 'system';
    final theme = _preferences.getString('theme') ?? 'dark';

    return AppSettings(
      locale: switch (language) {
        'tr' => const Locale('tr'),
        'en' => const Locale('en'),
        _ => null,
      },
      themeMode: switch (theme) {
        'system' => ThemeMode.system,
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.dark,
      },
    );
  }
}
