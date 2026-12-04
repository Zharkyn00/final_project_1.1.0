/// Not Flutter's ThemeMode: the domain layer does not import Flutter.
enum AppThemeMode { system, light, dark }

class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.baseCurrency = 'KZT',
    this.onboardingDone = false,
  });

  final AppThemeMode themeMode;
  final String baseCurrency;
  final bool onboardingDone;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    String? baseCurrency,
    bool? onboardingDone,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        baseCurrency: baseCurrency ?? this.baseCurrency,
        onboardingDone: onboardingDone ?? this.onboardingDone,
      );
}
