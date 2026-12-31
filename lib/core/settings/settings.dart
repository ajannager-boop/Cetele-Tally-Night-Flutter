import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('SharedPreferences must be initialized in main.'),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

/// Ayarlar (§3.5): dil, tema, ses, titreşim, ekranı açık tut.
/// [NotifierProvider] — ayar değişince [CeteleApp] locale/tema ile birlikte
/// yeniden kurulur.
final appSettingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).read();

  Future<void> setLanguage(String value) async {
    await ref.read(settingsRepositoryProvider).setLanguage(value);
    state = ref.read(settingsRepositoryProvider).read();
  }

  Future<void> setTheme(String value) async {
    await ref.read(settingsRepositoryProvider).setTheme(value);
    state = ref.read(settingsRepositoryProvider).read();
  }

  Future<void> setSound(bool value) async {
    await ref.read(settingsRepositoryProvider).setSound(value);
    state = ref.read(settingsRepositoryProvider).read();
  }

  Future<void> setVibration(bool value) async {
    await ref.read(settingsRepositoryProvider).setVibration(value);
    state = ref.read(settingsRepositoryProvider).read();
  }

  Future<void> setKeepScreenOn(bool value) async {
    await ref.read(settingsRepositoryProvider).setKeepScreenOn(value);
    state = ref.read(settingsRepositoryProvider).read();
  }
}

class AppSettings {
  const AppSettings({
    required this.locale,
    required this.themeMode,
    required this.language,
    required this.theme,
    required this.sound,
    required this.vibration,
    required this.keepScreenOn,
  });

  final Locale? locale;
  final ThemeMode themeMode;

  /// Ham tercih: `system` / `tr` / `en` (bilinmeyen → `system`).
  final String language;

  /// Ham tercih: `system` / `light` / `dark` (bilinmeyen → `dark`).
  final String theme;

  final bool sound;
  final bool vibration;
  final bool keepScreenOn;
}

class SettingsRepository {
  const SettingsRepository(this._preferences);

  final SharedPreferences _preferences;

  AppSettings read() {
    // Android paritesi: seçim yoksa sistem dili (desteklenmezse TR).
    final language = _string('language', 'system');
    final theme = _string('theme', 'dark');
    final normalizedLanguage =
        (language == 'tr' || language == 'en' || language == 'system')
            ? language
            : 'system';
    final normalizedTheme =
        (theme == 'system' || theme == 'light' || theme == 'dark')
            ? theme
            : 'dark';

    return AppSettings(
      locale: switch (normalizedLanguage) {
        'tr' => const Locale('tr'),
        'en' => const Locale('en'),
        _ => null,
      },
      themeMode: switch (normalizedTheme) {
        'system' => ThemeMode.system,
        'light' => ThemeMode.light,
        _ => ThemeMode.dark,
      },
      language: normalizedLanguage,
      theme: normalizedTheme,
      sound: _boolean('sound', true),
      vibration: _boolean('vibration', true),
      keepScreenOn: _boolean('keep_screen_on', false),
    );
  }

  Future<void> setLanguage(String value) async {
    await _preferences.setString('language', value);
  }

  Future<void> setTheme(String value) async {
    await _preferences.setString('theme', value);
  }

  Future<void> setSound(bool value) async {
    await _preferences.setBool('sound', value);
  }

  Future<void> setVibration(bool value) async {
    await _preferences.setBool('vibration', value);
  }

  Future<void> setKeepScreenOn(bool value) async {
    await _preferences.setBool('keep_screen_on', value);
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
