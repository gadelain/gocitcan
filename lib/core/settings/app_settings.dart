import 'package:material_ui/material_ui.dart';

/// Immutable user settings persisted locally.
@immutable
class AppSettings {
  const AppSettings({
    this.languageCode = 'fr',
    this.province,
    this.themeMode = ThemeMode.system,
    this.includeMunicipal = false,
    this.onboardingCompleted = false,
    this.animationsEnabled = true,
    this.soundsEnabled = true,
    this.hapticsEnabled = true,
  });

  final String languageCode;
  final String? province;
  final ThemeMode themeMode;
  final bool includeMunicipal;
  final bool onboardingCompleted;
  final bool animationsEnabled;
  final bool soundsEnabled;
  final bool hapticsEnabled;

  Locale get locale => Locale(languageCode);

  AppSettings copyWith({
    String? languageCode,
    String? province,
    bool clearProvince = false,
    ThemeMode? themeMode,
    bool? includeMunicipal,
    bool? onboardingCompleted,
    bool? animationsEnabled,
    bool? soundsEnabled,
    bool? hapticsEnabled,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      province: clearProvince ? null : (province ?? this.province),
      themeMode: themeMode ?? this.themeMode,
      includeMunicipal: includeMunicipal ?? this.includeMunicipal,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      soundsEnabled: soundsEnabled ?? this.soundsEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}
