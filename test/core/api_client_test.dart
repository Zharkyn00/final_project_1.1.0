import 'package:finwise/core/api/api_client.dart';
import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/api/session_events.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiClient clientReturning(
  int status,
  String body, {
  SessionEvents? events,
  Future<String?> Function()? token,
}) =>
    ApiClient(
      baseUrl: 'https://api.test',
      events: events,
      readToken: token,
      client: MockClient((request) async => http.Response(body, status)),
    );

void main() {
  group('ApiClient maps every outcome to one type', () {
    test('200 decodes JSON and sends the bearer token', () async {
      late http.Request seen;
      final client = ApiClient(
        baseUrl: 'https://api.test',
        readToken: () async => 'abc',
        client: MockClient((request) async {
          seen = request;
          return http.Response('{"ok": true}', 200);
        }),
      );
      final body = await client.get('/x', query: {'page': '2'});
      expect(body, {'ok': true});
      expect(seen.headers['Authorization'], 'Bearer abc');
      expect(seen.url.queryParameters['page'], '2');
    });

    test('401 throws UnauthorizedException and reports it', () async {
      final events = SessionEvents();
      var reported = 0;
      final sub = events.unauthorized.listen((_) => reported++);
      final client = clientReturning(401, '{}', events: events);
      await expectLater(client.get('/me'), throwsA(isA<UnauthorizedException>()));
      await Future<void>.delayed(Duration.zero);
      expect(reported, 1);
      await sub.cancel();
    });

    test('404 throws NotFoundException', () async {
      await expectLater(
        clientReturning(404, 'Not found').get('/goals/9'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('503 throws ServerException with the status', () async {
      await expectLater(
        clientReturning(503, '').get('/goals'),
        throwsA(isA<ServerException>().having((e) => e.statusCode, 'status', 503)),
      );
    });

    test('400 keeps the server message', () async {
      await expectLater(
        clientReturning(400, '{"message":"Invalid credentials"}').post('/auth/login', {}),
        throwsA(
          isA<ClientErrorException>()
              .having((e) => e.serverMessage, 'message', 'Invalid credentials'),
        ),
      );
    });

    test('a connection failure becomes NoConnectionException', () async {
      final client = ApiClient(
        baseUrl: 'https://api.test',
        client: MockClient((_) async => throw http.ClientException('no route')),
      );
      await expectLater(client.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a body that is not JSON becomes BadResponseException', () async {
      await expectLater(
        clientReturning(200, '<html>').get('/x'),
        throwsA(isA<BadResponseException>()),
      );
    });
  });
}
