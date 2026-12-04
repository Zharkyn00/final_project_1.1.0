import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/api/session_events.dart';

typedef TokenReader = Future<String?> Function();

/// The only place in the app that talks HTTP. It turns every failure into
/// one [ApiException] subclass, so repositories and screens never see a
/// status code or a SocketException.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? client,
    this.readToken,
    this.events,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final String baseUrl;

  /// Null for public APIs: the token is never sent to a third-party host.
  final TokenReader? readToken;
  final SessionEvents? events;
  final Duration timeout;
  final http.Client _client;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, Object body) =>
      _send('POST', path, body: body);

  Future<Object?> put(String path, Object body) =>
      _send('PUT', path, body: body);

  Future<Object?> delete(String path) => _send('DELETE', path);

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final token = await readToken?.call();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    try {
      final streamed = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed).timeout(timeout);
      return _decode(response);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on IOException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  Object? _decode(http.Response response) {
    final status = response.statusCode;
    if (status == 401) {
      events?.reportUnauthorized();
      throw const UnauthorizedException();
    }
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) {
      throw ClientErrorException(status, _serverMessage(response));
    }
    final text = utf8.decode(response.bodyBytes, allowMalformed: true);
    if (text.trim().isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      developer.log(
        'Response from ${response.request?.url} is not JSON',
        name: 'finwise.api',
      );
      throw const BadResponseException('body');
    }
  }

  String? _serverMessage(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map && decoded['message'] is String) {
        return decoded['message'] as String;
      }
      return null;
    } on FormatException {
      return null;
    }
  }
}
