/// Every failure that can come out of a repository.
///
/// The hierarchy is sealed, so a `switch` over it is exhaustive: adding a new
/// subclass makes the compiler point at every screen that must handle it.
sealed class ApiException implements Exception {
  const ApiException();
}

/// No network, DNS failure, TLS failure — the request never got an answer.
final class NoConnectionException extends ApiException {
  const NoConnectionException();

  @override
  String toString() => 'NoConnectionException';
}

final class RequestTimeoutException extends ApiException {
  const RequestTimeoutException();

  @override
  String toString() => 'RequestTimeoutException';
}

/// 401 — the token is missing, wrong or expired.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException();

  @override
  String toString() => 'UnauthorizedException(401)';
}

/// 404 — the item is gone.
final class NotFoundException extends ApiException {
  const NotFoundException();

  @override
  String toString() => 'NotFoundException(404)';
}

/// 5xx — the server failed; worth a retry.
final class ServerException extends ApiException {
  const ServerException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'ServerException($statusCode)';
}

/// Any other 4xx — the request was rejected (validation, bad credentials).
final class ClientErrorException extends ApiException {
  const ClientErrorException(this.statusCode, [this.serverMessage]);

  final int statusCode;
  final String? serverMessage;

  @override
  String toString() => 'ClientErrorException($statusCode, $serverMessage)';
}

/// 2xx with a body we cannot read; [field] names what was wrong.
final class BadResponseException extends ApiException {
  const BadResponseException(this.field);

  final String field;

  @override
  String toString() => 'BadResponseException($field)';
}
