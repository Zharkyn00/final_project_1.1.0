import 'package:finwise/core/api/api_exception.dart';

/// One sentence per failure. The switch is exhaustive over the sealed
/// hierarchy: a new ApiException subclass does not compile until it has a
/// message here.
String describeApiError(ApiException error) => switch (error) {
      NoConnectionException() =>
        'You are offline. Check the connection and try again.',
      RequestTimeoutException() =>
        'The server took too long to answer. Try again.',
      UnauthorizedException() =>
        'Your session has expired. Please sign in again.',
      NotFoundException() => 'This item is gone. Go back to the list.',
      ServerException(:final statusCode) =>
        'The server failed (status $statusCode). Try again in a moment.',
      ClientErrorException(:final statusCode, :final serverMessage) =>
        serverMessage ?? 'The request was rejected (status $statusCode).',
      BadResponseException() =>
        'The server sent something we could not read.',
    };

/// Whether a Retry button makes sense for this failure.
bool isRetryable(ApiException error) => switch (error) {
      NoConnectionException() ||
      RequestTimeoutException() ||
      ServerException() ||
      BadResponseException() =>
        true,
      UnauthorizedException() ||
      NotFoundException() ||
      ClientErrorException() =>
        false,
    };
