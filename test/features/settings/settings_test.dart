import 'package:finwise/app/app.dart';
import 'package:finwise/app/dependencies.dart';
import 'package:finwise/core/storage/key_value_store.dart';
import 'package:finwise/features/auth/data/fake_auth_repository.dart';
import 'package:finwise/features/auth/presentation/auth_notifier.dart';
import 'package:finwise/features/settings/data/fake_settings_repository.dart';
import 'package:finwise/features/settings/data/prefs_settings_repository.dart';
import 'package:finwise/features/settings/domain/app_settings.dart';
import 'package:finwise/features/settings/presentation/settings_notifier.dart';
import 'package:finwise/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('theme and base currency survive a restart', () async {
    final store = MemoryKeyValueStore();
    final first = SettingsNotifier(PrefsSettingsRepository(store));
    await first.load();
    await first.setThemeMode(AppThemeMode.dark);
    await first.setBaseCurrency('USD');

    final second = SettingsNotifier(PrefsSettingsRepository(store));
    await second.load();
    expect(second.settings.themeMode, AppThemeMode.dark);
    expect(second.settings.baseCurrency, 'USD');
  });

  test('completeOnboarding is saved through the repository', () async {
    final repo = FakeSettingsRepository();
    final notifier = SettingsNotifier(repo);
    await notifier.completeOnboarding();
    expect(notifier.settings.onboardingDone, isTrue);
    expect(repo.stored.onboardingDone, isTrue);
  });

  testWidgets('sign out asks first; Cancel keeps the user signed in', (tester) async {
    final deps = AppDependencies.inMemory(token: FakeAuthRepository.token);
    await deps.auth.restore();
    await tester.pumpWidget(
      AppProviders(deps: deps, child: const MaterialApp(home: SettingsScreen())),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('settings-sign-out')));
    await tester.tap(find.byKey(const Key('settings-sign-out')));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(deps.auth.status, AuthStatus.signedIn);
  });
}
