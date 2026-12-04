import 'package:flutter/foundation.dart';

import 'package:finwise/features/settings/domain/app_settings.dart';
import 'package:finwise/features/settings/domain/settings_repository.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._repository);

  final SettingsRepository _repository;
  AppSettings _settings = const AppSettings();
  bool _disposed = false;

  AppSettings get settings => _settings;

  Future<void> load() async {
    _settings = await _repository.load();
    _notify();
  }

  Future<void> setThemeMode(AppThemeMode mode) =>
      _update(_settings.copyWith(themeMode: mode));

  Future<void> setBaseCurrency(String code) =>
      _update(_settings.copyWith(baseCurrency: code));

  Future<void> completeOnboarding() =>
      _update(_settings.copyWith(onboardingDone: true));

  Future<void> _update(AppSettings next) async {
    _settings = next;
    _notify();
    await _repository.save(next);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
