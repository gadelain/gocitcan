import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';

/// Must be overridden in `ProviderScope` at startup (and in tests).
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  );
});

class SettingsNotifier extends Notifier<AppSettings> {
  static const _keyLanguage = 'settings_language';
  static const _keyProvince = 'settings_province';
  static const _keyThemeMode = 'settings_theme_mode';
  static const _keyIncludeMunicipal = 'settings_include_municipal';
  static const _keyOnboardingCompleted = 'settings_onboarding_completed';
  static const _keyAnimationsEnabled = 'settings_animations_enabled';
  static const _keySoundsEnabled = 'settings_sounds_enabled';
  static const _keyHapticsEnabled = 'settings_haptics_enabled';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final lang = prefs.getString(_keyLanguage) ?? 'fr';
    final province = prefs.getString(_keyProvince);
    final themeStr = prefs.getString(_keyThemeMode);
    final includeMunicipal = prefs.getBool(_keyIncludeMunicipal) ?? false;
    final onboardingCompleted = prefs.getBool(_keyOnboardingCompleted) ?? false;
    final animationsEnabled = prefs.getBool(_keyAnimationsEnabled) ?? true;
    final soundsEnabled = prefs.getBool(_keySoundsEnabled) ?? true;
    final hapticsEnabled = prefs.getBool(_keyHapticsEnabled) ?? true;

    return AppSettings(
      languageCode: (lang == 'en' || lang == 'fr') ? lang : 'fr',
      province: (province == null || province.isEmpty) ? null : province,
      themeMode: _parseThemeMode(themeStr),
      includeMunicipal: includeMunicipal,
      onboardingCompleted: onboardingCompleted,
      animationsEnabled: animationsEnabled,
      soundsEnabled: soundsEnabled,
      hapticsEnabled: hapticsEnabled,
    );
  }

  static ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'fr' && languageCode != 'en') return;
    state = state.copyWith(languageCode: languageCode);
    await _prefs.setString(_keyLanguage, languageCode);
  }

  Future<void> setProvince(String? province) async {
    if (province == null || province.isEmpty) {
      state = state.copyWith(clearProvince: true);
      await _prefs.remove(_keyProvince);
    } else {
      state = state.copyWith(province: province);
      await _prefs.setString(_keyProvince, province);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(_keyThemeMode, _themeModeToString(mode));
  }

  Future<void> setIncludeMunicipal(bool value) async {
    state = state.copyWith(includeMunicipal: value);
    await _prefs.setBool(_keyIncludeMunicipal, value);
  }

  Future<void> setAnimationsEnabled(bool value) async {
    state = state.copyWith(animationsEnabled: value);
    await _prefs.setBool(_keyAnimationsEnabled, value);
  }

  Future<void> setSoundsEnabled(bool value) async {
    state = state.copyWith(soundsEnabled: value);
    await _prefs.setBool(_keySoundsEnabled, value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    state = state.copyWith(hapticsEnabled: value);
    await _prefs.setBool(_keyHapticsEnabled, value);
  }

  Future<void> completeOnboarding({
    required String languageCode,
    required String? province,
  }) async {
    await setLanguage(languageCode);
    await setProvince(province);
    state = state.copyWith(onboardingCompleted: true);
    await _prefs.setBool(_keyOnboardingCompleted, true);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
