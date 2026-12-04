import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/fake/fake_network.dart';
import 'package:finwise/features/auth/domain/auth_repository.dart';
import 'package:finwise/features/auth/domain/user.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._network);

  static const token = 'fake-token-student';
  static const user = AppUser(
    id: '1',
    username: DemoCredentials.fakeUsername,
    displayName: 'Demo Student',
    email: 'student@example.com',
  );

  final FakeNetwork _network;

  @override
  Future<AuthSession> signIn({
    required String username,
    required String password,
  }) async {
    await _network.roundTrip();
    if (username.trim().toLowerCase() != DemoCredentials.fakeUsername ||
        password != DemoCredentials.fakePassword) {
      throw const ClientErrorException(400, 'Invalid username or password');
    }
    return const AuthSession(token: token, user: user);
  }

  @override
  Future<AppUser> currentUser() async {
    await _network.roundTrip();
    return user;
  }
}
