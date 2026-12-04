/// Build-time configuration, read from `--dart-define`.
///
/// flutter run --dart-define=USE_FAKES=true
/// flutter build apk --dart-define=ENV=prod --dart-define=GOALS_API=https://<id>.mockapi.io/api/v1
class Env {
  const Env({
    required this.useFakes,
    required this.environment,
    required this.authBaseUrl,
    required this.ratesBaseUrl,
    required this.goalsBaseUrl,
  });

  factory Env.fromEnvironment() => const Env(
        useFakes: bool.fromEnvironment('USE_FAKES'),
        environment: String.fromEnvironment('ENV', defaultValue: 'dev'),
        authBaseUrl: String.fromEnvironment(
          'AUTH_API',
          defaultValue: 'https://dummyjson.com',
        ),
        ratesBaseUrl: String.fromEnvironment(
          'RATES_API',
          defaultValue: 'https://open.er-api.com/v6',
        ),
        goalsBaseUrl: String.fromEnvironment(
          'GOALS_API',
          defaultValue: 'https://example.mockapi.io/api/v1',
        ),
      );

  /// Used by widget tests.
  static const Env test = Env(
    useFakes: true,
    environment: 'test',
    authBaseUrl: 'https://auth.test',
    ratesBaseUrl: 'https://rates.test',
    goalsBaseUrl: 'https://goals.test',
  );

  final bool useFakes;
  final String environment;
  final String authBaseUrl;
  final String ratesBaseUrl;
  final String goalsBaseUrl;

  String get modeLabel => useFakes ? 'Fakes (offline demo)' : 'Real API';

  static String hostOf(String url) {
    final host = Uri.tryParse(url)?.host ?? '';
    return host.isEmpty ? url : host;
  }
}
