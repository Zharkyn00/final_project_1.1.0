import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/api/session_events.dart';
import 'package:finwise/core/fake/fake_network.dart';
import 'package:finwise/core/storage/token_store.dart';
import 'package:finwise/features/auth/data/fake_auth_repository.dart';
import 'package:finwise/features/auth/domain/user.dart';
import 'package:finwise/features/auth/presentation/auth_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryTokenStore tokens;
  late SessionEvents events;
  late AuthNotifier auth;

  setUp(() {
    tokens = MemoryTokenStore();
    events = SessionEvents();
    auth = AuthNotifier(FakeAuthRepository(FakeNetwork()), tokens, events);
  });

  test('sign in stores the token in the token store', () async {
    await auth.restore();
    expect(auth.status, AuthStatus.signedOut);
    final ok = await auth.signIn(DemoCredentials.fakeUsername, DemoCredentials.fakePassword);
    expect(ok, isTrue);
    expect(auth.status, AuthStatus.signedIn);
    expect(await tokens.read(), FakeAuthRepository.token);
  });

  test('wrong password keeps the user out with the server message', () async {
    await auth.restore();
    final ok = await auth.signIn('student', 'wrong-pass');
    expect(ok, isFalse);
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.error, isA<ClientErrorException>());
    expect(await tokens.read(), isNull);
    expect(auth.isSubmitting, isFalse);
  });

  test('sign out clears the token', () async {
    await auth.signIn(DemoCredentials.fakeUsername, DemoCredentials.fakePassword);
    await auth.signOut();
    expect(auth.status, AuthStatus.signedOut);
    expect(await tokens.read(), isNull);
  });

  test('a 401 reported by any client signs the user out as expired', () async {
    await auth.signIn(DemoCredentials.fakeUsername, DemoCredentials.fakePassword);
    events.reportUnauthorized();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.sessionExpired, isTrue);
    expect(await tokens.read(), isNull);
  });

  test('login validators', () {
    expect(LoginValidators.username(''), 'Enter your username');
    expect(LoginValidators.password('123'), 'At least 6 characters');
    expect(LoginValidators.password('123456'), isNull);
  });
}
