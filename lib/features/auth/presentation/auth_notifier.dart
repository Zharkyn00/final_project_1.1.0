import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/api/session_events.dart';
import 'package:finwise/core/storage/token_store.dart';
import 'package:finwise/features/auth/domain/auth_repository.dart';
import 'package:finwise/features/auth/domain/user.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository, this._tokens, SessionEvents events) {
    _subscription = events.unauthorized.listen((_) => _onUnauthorized());
  }

  final AuthRepository _repository;
  final TokenStore _tokens;
  late final StreamSubscription<void> _subscription;

  AuthStatus _status = AuthStatus.unknown;
  AppUser? _user;
  bool _submitting = false;
  ApiException? _error;
  bool _sessionExpired = false;
  bool _disposed = false;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get isSubmitting => _submitting;
  ApiException? get error => _error;
  bool get sessionExpired => _sessionExpired;

  /// Called once at start-up: a stored token opens the app signed in.
  Future<void> restore() async {
    final token = await _tokens.read();
    _status = (token == null || token.isEmpty)
        ? AuthStatus.signedOut
        : AuthStatus.signedIn;
    _notify();
    if (_status == AuthStatus.signedIn) unawaited(refreshUser());
  }

  Future<void> refreshUser() async {
    try {
      _user = await _repository.currentUser();
      _notify();
    } on ApiException catch (error) {
      // A 401 is handled by the SessionEvents listener; other failures only
      // mean the profile name is missing for now.
      developer.log('Profile refresh failed: $error', name: 'finwise.auth');
    }
  }

  Future<bool> signIn(String username, String password) async {
    if (_submitting) return false;
    _submitting = true;
    _error = null;
    _sessionExpired = false;
    _notify();
    try {
      final session = await _repository.signIn(
        username: username.trim(),
        password: password,
      );
      await _tokens.write(session.token);
      _user = session.user;
      _status = AuthStatus.signedIn;
      return true;
    } on ApiException catch (error) {
      _error = error;
      return false;
    } finally {
      _submitting = false;
      _notify();
    }
  }

  Future<void> signOut({bool expired = false}) async {
    await _tokens.clear();
    _user = null;
    _sessionExpired = expired;
    _status = AuthStatus.signedOut;
    _notify();
  }

  void _onUnauthorized() {
    if (_status == AuthStatus.signedIn) unawaited(signOut(expired: true));
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
