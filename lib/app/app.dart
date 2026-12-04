import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:finwise/app/dependencies.dart';
import 'package:finwise/app/home_shell.dart';
import 'package:finwise/core/config/env.dart';
import 'package:finwise/core/fake/fake_network.dart';
import 'package:finwise/core/ui/state_views.dart';
import 'package:finwise/core/ui/theme.dart';
import 'package:finwise/features/auth/presentation/auth_notifier.dart';
import 'package:finwise/features/auth/presentation/login_screen.dart';
import 'package:finwise/features/goals/presentation/goals_notifier.dart';
import 'package:finwise/features/lessons/presentation/lessons_notifier.dart';
import 'package:finwise/features/rates/presentation/rates_notifier.dart';
import 'package:finwise/features/settings/domain/app_settings.dart';
import 'package:finwise/features/settings/presentation/onboarding_screen.dart';
import 'package:finwise/features/settings/presentation/settings_notifier.dart';

/// Puts every notifier above the navigator, so screens can come and go
/// while their data and in-flight requests stay.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.deps, required this.child});

  final AppDependencies deps;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<Env>.value(value: deps.env),
        ChangeNotifierProvider<FakeNetwork>.value(value: deps.network),
        ChangeNotifierProvider<AuthNotifier>.value(value: deps.auth),
        ChangeNotifierProvider<SettingsNotifier>.value(value: deps.settings),
        ChangeNotifierProvider<RatesNotifier>.value(value: deps.rates),
        ChangeNotifierProvider<GoalsNotifier>.value(value: deps.goals),
        ChangeNotifierProvider<LessonsNotifier>.value(value: deps.lessons),
      ],
      child: child,
    );
  }
}

class FinWiseApp extends StatefulWidget {
  const FinWiseApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<FinWiseApp> createState() => _FinWiseAppState();
}

class _FinWiseAppState extends State<FinWiseApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.deps.auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    widget.deps.auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  /// Sign-out or a 401 deep inside the app: drop every pushed route so the
  /// gate's login screen is what the user sees.
  void _onAuthChanged() {
    if (widget.deps.auth.status != AuthStatus.signedIn) {
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      deps: widget.deps,
      child: Consumer<SettingsNotifier>(
        builder: (context, settings, _) => MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'FinWise',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: switch (settings.settings.themeMode) {
            AppThemeMode.system => ThemeMode.system,
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
          },
          home: const AuthGate(),
        ),
      ),
    );
  }
}

/// Signed out -> onboarding (first launch) or login. Signed in -> the app.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select((AuthNotifier a) => a.status);
    final onboarded =
        context.select((SettingsNotifier s) => s.settings.onboardingDone);
    return switch (status) {
      AuthStatus.unknown => const Scaffold(body: LoadingView()),
      AuthStatus.signedOut =>
        onboarded ? const LoginScreen() : const OnboardingScreen(),
      AuthStatus.signedIn => const HomeShell(),
    };
  }
}
