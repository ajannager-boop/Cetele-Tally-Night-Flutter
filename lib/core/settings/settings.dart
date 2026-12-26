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
  const AppSettings({
    required this.locale,
    required this.themeMode,
    required this.sound,
    required this.vibration,
    required this.keepScreenOn,
  });

  final Locale? locale;
  final ThemeMode themeMode;
  final bool sound;
  final bool vibration;
  final bool keepScreenOn;
}

class SettingsRepository {
  const SettingsRepository(this._preferences);

  final SharedPreferences _preferences;

  AppSettings read() {
    final language = _string('language', 'system');
    final theme = _string('theme', 'dark');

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
      sound: _boolean('sound', true),
      vibration: _boolean('vibration', true),
      keepScreenOn: _boolean('keep_screen_on', false),
    );
  }

  String _string(String key, String fallback) {
    try {
      return _preferences.getString(key) ?? fallback;
    } on TypeError {
      return fallback;
    }
  }

  bool _boolean(String key, bool fallback) {
    try {
      return _preferences.getBool(key) ?? fallback;
    } on TypeError {
      return fallback;
    }
  }
}
