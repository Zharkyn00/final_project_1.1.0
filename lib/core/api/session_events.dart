import 'dart:async';

/// A bus that any [ApiClient] uses to report a 401; the auth feature listens
/// and sends the user back to login.
class SessionEvents {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get unauthorized => _controller.stream;

  void reportUnauthorized() => _controller.add(null);

  Future<void> dispose() => _controller.close();
}
