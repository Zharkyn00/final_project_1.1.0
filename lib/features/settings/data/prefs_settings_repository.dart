import 'package:finwise/core/storage/key_value_store.dart';
import 'package:finwise/features/settings/domain/app_settings.dart';
import 'package:finwise/features/settings/domain/settings_repository.dart';

/// Preferences are small and not secret, so SharedPreferences.
class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._store);

  final KeyValueStore _store;

  static const _theme = 'settings.theme';
  static const _base = 'settings.base_currency';
  static const _onboarding = 'settings.onboarding_done';

  @override
  Future<AppSettings> load() async {
    final themeName = _store.getString(_theme);
    final theme = AppThemeMode.values.firstWhere(
      (m) => m.name == themeName,
      orElse: () => AppThemeMode.system,
    );
    return AppSettings(
      themeMode: theme,
      baseCurrency: _store.getString(_base) ?? 'KZT',
      onboardingDone: _store.getBool(_onboarding) ?? false,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _store.setString(_theme, settings.themeMode.name);
    await _store.setString(_base, settings.baseCurrency);
    await _store.setBool(_onboarding, settings.onboardingDone);
  }
}
