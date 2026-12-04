import 'package:finwise/features/auth/domain/user.dart';

abstract interface class AuthRepository {
  /// Throws ClientErrorException for wrong credentials.
  Future<AuthSession> signIn({
    required String username,
    required String password,
  });

  /// Uses the stored token; a 401 here signs the user out.
  Future<AppUser> currentUser();
}
