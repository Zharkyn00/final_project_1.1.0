import 'package:flutter/services.dart';

import 'package:finwise/core/api/api_client.dart';
import 'package:finwise/core/api/session_events.dart';
import 'package:finwise/core/config/env.dart';
import 'package:finwise/core/fake/fake_network.dart';
import 'package:finwise/core/storage/file_cache.dart';
import 'package:finwise/core/storage/key_value_store.dart';
import 'package:finwise/core/storage/token_store.dart';
import 'package:finwise/features/auth/data/fake_auth_repository.dart';
import 'package:finwise/features/auth/data/http_auth_repository.dart';
import 'package:finwise/features/auth/domain/auth_repository.dart';
import 'package:finwise/features/auth/presentation/auth_notifier.dart';
import 'package:finwise/features/goals/data/fake_goals_repository.dart';
import 'package:finwise/features/goals/data/http_goals_repository.dart';
import 'package:finwise/features/goals/domain/goals_repository.dart';
import 'package:finwise/features/goals/presentation/goals_notifier.dart';
import 'package:finwise/features/lessons/data/asset_lessons_repository.dart';
import 'package:finwise/features/lessons/data/fake_lessons_repository.dart';
import 'package:finwise/features/lessons/domain/lessons_repository.dart';
import 'package:finwise/features/lessons/presentation/lessons_notifier.dart';
import 'package:finwise/features/rates/data/fake_rates_repository.dart';
import 'package:finwise/features/rates/data/file_rates_cache.dart';
import 'package:finwise/features/rates/data/http_rates_repository.dart';
import 'package:finwise/features/rates/domain/rates_repository.dart';
import 'package:finwise/features/rates/presentation/rates_notifier.dart';
import 'package:finwise/features/settings/data/fake_settings_repository.dart';
import 'package:finwise/features/settings/data/prefs_settings_repository.dart';
import 'package:finwise/features/settings/domain/settings_repository.dart';
import 'package:finwise/features/settings/presentation/settings_notifier.dart';

/// The composition root: the only file that knows which implementation of
/// each repository is used. USE_FAKES swaps every network repository.
class AppDependencies {
  AppDependencies({
    required this.env,
    required this.events,
    required this.network,
    required this.auth,
    required this.settings,
    required this.rates,
    required this.goals,
    required this.lessons,
  }) {
    auth.addListener(_onAuthChanged);
  }

  final Env env;
  final SessionEvents events;

  /// Present in every build; only the fakes read it.
  final FakeNetwork network;
  final AuthNotifier auth;
  final SettingsNotifier settings;
  final RatesNotifier rates;
  final GoalsNotifier goals;
  final LessonsNotifier lessons;

  AuthStatus _lastStatus = AuthStatus.unknown;

  static Future<AppDependencies> create(Env env) async {
    final prefs = await PrefsKeyValueStore.create();
    final tokens = SecureTokenStore();
    final events = SessionEvents();
    final network = FakeNetwork(latency: const Duration(milliseconds: 400));

    final AuthRepository authRepository;
    final RatesRepository ratesRepository;
    final GoalsRepository goalsRepository;
    if (env.useFakes) {
      authRepository = FakeAuthRepository(network);
      ratesRepository = FakeRatesRepository(network);
      goalsRepository = FakeGoalsRepository(network);
    } else {
      authRepository = HttpAuthRepository(
        ApiClient(baseUrl: env.authBaseUrl, readToken: tokens.read, events: events),
      );
      ratesRepository = HttpRatesRepository(ApiClient(baseUrl: env.ratesBaseUrl));
      goalsRepository = HttpGoalsRepository(
        ApiClient(baseUrl: env.goalsBaseUrl, readToken: tokens.read, events: events),
      );
    }

    final deps = AppDependencies(
      env: env,
      events: events,
      network: network,
      auth: AuthNotifier(authRepository, tokens, events),
      settings: SettingsNotifier(PrefsSettingsRepository(prefs)),
      rates: RatesNotifier(
        ratesRepository,
        FileRatesCache(FileCacheStore.appSupport()),
      ),
      goals: GoalsNotifier(goalsRepository),
      lessons: LessonsNotifier(AssetLessonsRepository(rootBundle, prefs)),
    );
    await deps.settings.load();
    await deps.auth.restore();
    return deps;
  }

  /// Everything in memory, deterministic, zero latency — for widget tests.
  /// Call [AuthNotifier.restore] and [SettingsNotifier.load] yourself.
  factory AppDependencies.inMemory({
    String? token,
    AuthRepository? auth,
    RatesRepository? rates,
    RatesCache? ratesCache,
    GoalsRepository? goals,
    LessonsRepository? lessons,
    SettingsRepository? settings,
  }) {
    final network = FakeNetwork();
    final events = SessionEvents();
    return AppDependencies(
      env: Env.test,
      events: events,
      network: network,
      auth: AuthNotifier(
        auth ?? FakeAuthRepository(network),
        MemoryTokenStore(token),
        events,
      ),
      settings: SettingsNotifier(settings ?? FakeSettingsRepository()),
      rates: RatesNotifier(
        rates ?? FakeRatesRepository(network),
        ratesCache ?? FileRatesCache(MemoryCacheStore()),
      ),
      goals: GoalsNotifier(goals ?? FakeGoalsRepository(network)),
      lessons: LessonsNotifier(lessons ?? FakeLessonsRepository(network)),
    );
  }

  void _onAuthChanged() {
    final status = auth.status;
    if (_lastStatus == AuthStatus.signedIn && status == AuthStatus.signedOut) {
      goals.reset();
    }
    _lastStatus = status;
  }
}
