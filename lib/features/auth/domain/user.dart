class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.displayName,
    this.email,
  });

  final String id;
  final String username;
  final String displayName;
  final String? email;
}

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AppUser user;
}

/// Shown on the login screen so a stranger can get in.
abstract final class DemoCredentials {
  /// Accepted by FakeAuthRepository (USE_FAKES=true).
  static const fakeUsername = 'student';
  static const fakePassword = 'finwise123';

  /// A public DummyJSON test user (real API).
  static const realUsername = 'emilys';
  static const realPassword = 'emilys777';
}

/// Login form rules, kept out of the widget so they are testable.
abstract final class LoginValidators {
  static String? username(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your username';
    if (text.length < 3) return 'At least 3 characters';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Enter your password';
    if (text.length < 6) return 'At least 6 characters';
    return null;
  }
}
