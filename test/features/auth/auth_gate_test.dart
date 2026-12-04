import 'package:finwise/app/app.dart';
import 'package:finwise/app/dependencies.dart';
import 'package:finwise/app/home_shell.dart';
import 'package:finwise/features/auth/data/fake_auth_repository.dart';
import 'package:finwise/features/auth/presentation/login_screen.dart';
import 'package:finwise/features/settings/data/fake_settings_repository.dart';
import 'package:finwise/features/settings/domain/app_settings.dart';
import 'package:finwise/features/settings/presentation/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppDependencies> start(
  WidgetTester tester, {
  String? token,
  bool onboarded = true,
}) async {
  final deps = AppDependencies.inMemory(
    token: token,
    settings: FakeSettingsRepository(AppSettings(onboardingDone: onboarded)),
  );
  await deps.settings.load();
  await deps.auth.restore();
  await tester.pumpWidget(FinWiseApp(deps: deps));
  await tester.pumpAndSettle();
  return deps;
}

void main() {
  testWidgets('first launch shows onboarding', (tester) async {
    await start(tester, onboarded: false);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('no token: login; valid form signs in and opens the app', (tester) async {
    await start(tester);
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    expect(find.text('Enter your username'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-username')), 'student');
    await tester.enterText(find.byKey(const Key('login-password')), 'finwise123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.byType(HomeShell), findsOneWidget);
  });

  testWidgets('stored token opens signed in; sign out returns to login', (tester) async {
    final deps = await start(tester, token: FakeAuthRepository.token);
    expect(find.byType(HomeShell), findsOneWidget);

    await deps.auth.signOut();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
