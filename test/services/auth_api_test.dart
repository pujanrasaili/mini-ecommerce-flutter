import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mini_ecommerce_flutter/services/auth_api.dart';

void main() {
  final baseUrl = Uri.parse('https://example.com');

  AuthApi createApi(Future<http.Response> Function(http.Request) handler) {
    final client = MockClient(handler);
    addTearDown(client.close);

    return AuthApi(baseUrl: baseUrl, client: client);
  }

  http.Response success(Object? data, {int statusCode = 200}) {
    return http.Response(
      jsonEncode({'success': true, 'data': data}),
      statusCode,
      headers: {'content-type': 'application/json'},
    );
  }

  test('login sends email and password to backend', () async {
    final api = createApi((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/auth/login');
      expect(request.followRedirects, false);

      expect(jsonDecode(request.body), {
        'email': 'demo@example.com',
        'password': 'Example123!',
      });

      return success({
        'accessToken': 'access-test',
        'refreshToken': 'refresh-test',
      });
    });

    final result = await api.login(
      email: 'demo@example.com',
      password: 'Example123!',
    );

    expect(result['accessToken'], 'access-test');
  });

  test('registration sends name, email and password', () async {
    final api = createApi((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/auth/register');

      expect(jsonDecode(request.body), {
        'name': 'Demo User',
        'email': 'demo@example.com',
        'password': 'Example123!',
      });

      return success({
        'user': {'name': 'Demo User'},
      }, statusCode: 201);
    });

    final result = await api.register(
      name: ' Demo User ',
      email: 'demo@example.com',
      password: 'Example123!',
    );

    expect(result['user']['name'], 'Demo User');
  });

  test('profile includes bearer authorization', () async {
    final api = createApi((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/auth/profile');
      expect(request.headers['Authorization'], 'Bearer access-test');

      return success({
        'user': {'name': 'Demo User'},
      });
    });

    final result = await api.profile('access-test');

    expect(result['user']['name'], 'Demo User');
  });

  test('refresh sends refresh token', () async {
    final api = createApi((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/auth/refresh');
      expect(jsonDecode(request.body), {'refreshToken': 'old-refresh'});

      return success({
        'accessToken': 'new-access',
        'refreshToken': 'new-refresh',
      });
    });

    final result = await api.refresh('old-refresh');

    expect(result['refreshToken'], 'new-refresh');
  });

  test('logout sends both session tokens', () async {
    final api = createApi((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/auth/logout');
      expect(request.headers['Authorization'], 'Bearer access-test');
      expect(jsonDecode(request.body), {'refreshToken': 'refresh-test'});

      return success(null);
    });

    await api.logout(accessToken: 'access-test', refreshToken: 'refresh-test');
  });

  test('invalid credentials return an API exception', () async {
    final api = createApi((request) async {
      return http.Response(
        jsonEncode({'success': false, 'message': 'Invalid email or password'}),
        401,
      );
    });

    await expectLater(
      api.login(email: 'demo@example.com', password: 'wrong'),
      throwsA(
        isA<AuthApiException>()
            .having((e) => e.statusCode, 'status', 401)
            .having((e) => e.message, 'message', 'Invalid email or password'),
      ),
    );
  });

  test('malformed server response is rejected', () async {
    final api = createApi((request) async {
      return http.Response('<html>Server error</html>', 500);
    });

    await expectLater(
      api.profile('access-test'),
      throwsA(isA<AuthApiException>()),
    );
  });

  test('invalid success data is rejected', () async {
    final api = createApi((request) async {
      return success('unexpected');
    });

    await expectLater(
      api.profile('access-test'),
      throwsA(isA<AuthApiException>()),
    );
  });

  test('network failures return a readable error', () async {
    final api = createApi((request) async {
      throw http.ClientException('Connection refused');
    });

    await expectLater(
      api.profile('access-test'),
      throwsA(
        isA<AuthApiException>().having(
          (e) => e.message,
          'message',
          'Unable to connect to the server',
        ),
      ),
    );
  });

  test('registration sends explicit UTF-8 JSON', () async {
    final api = createApi((request) async {
      final contentType = request.headers.entries
          .firstWhere((entry) => entry.key.toLowerCase() == 'content-type')
          .value;

      expect(contentType, 'application/json; charset=utf-8');

      final body = jsonDecode(utf8.decode(request.bodyBytes));

      expect(body['name'], 'D\u00e9mo User');

      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'success': true,
            'data': {
              'user': {'name': 'D\u00e9mo User'},
            },
          }),
        ),
        201,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final result = await api.register(
      name: 'D\u00e9mo User',
      email: 'demo@example.com',
      password: 'Example123!',
    );

    expect(result['user']['name'], 'D\u00e9mo User');
  });

  test('multiple validation errors use actual line breaks', () async {
    final api = createApi((request) async {
      return http.Response(
        jsonEncode({
          'success': false,
          'message': 'Validation failed',
          'errors': [
            {'field': 'email', 'message': 'Invalid email'},
            {'field': 'password', 'message': 'Invalid password'},
          ],
        }),
        400,
      );
    });

    await expectLater(
      api.register(name: 'Demo', email: 'invalid', password: 'wrong'),
      throwsA(
        isA<AuthApiException>()
            .having((e) => e.statusCode, 'status', 400)
            .having(
              (e) => e.message,
              'message',
              'email: Invalid email\npassword: Invalid password',
            ),
      ),
    );
  });

  test('malformed validation errors fall back to server message', () async {
    final api = createApi((request) async {
      return http.Response(
        jsonEncode({
          'success': false,
          'message': 'Validation failed',
          'errors': [
            null,
            {'field': 123},
            'invalid',
          ],
        }),
        400,
      );
    });

    await expectLater(
      api.login(email: 'invalid', password: 'wrong'),
      throwsA(
        isA<AuthApiException>().having(
          (e) => e.message,
          'message',
          'Validation failed',
        ),
      ),
    );
  });
}
