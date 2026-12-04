import 'package:finwise/core/api/api_client.dart';
import 'package:finwise/core/api/json.dart';
import 'package:finwise/features/auth/domain/auth_repository.dart';
import 'package:finwise/features/auth/domain/user.dart';

/// DummyJSON auth: POST /auth/login, GET /auth/me.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<AuthSession> signIn({
    required String username,
    required String password,
  }) async {
    final json = asJsonMap(
      await _api.post('/auth/login', {
        'username': username,
        'password': password,
        'expiresInMins': 60,
      }),
    );
    final token =
        readOptionalString(json, 'accessToken') ?? readString(json, 'token');
    return AuthSession(token: token, user: _userFrom(json));
  }

  @override
  Future<AppUser> currentUser() async =>
      _userFrom(asJsonMap(await _api.get('/auth/me')));

  AppUser _userFrom(Map<String, Object?> json) {
    final username = readString(json, 'username');
    final name = [
      readOptionalString(json, 'firstName'),
      readOptionalString(json, 'lastName'),
    ].whereType<String>().join(' ');
    return AppUser(
      id: readString(json, 'id'),
      username: username,
      displayName: name.isEmpty ? username : name,
      email: readOptionalString(json, 'email'),
    );
  }
}
