import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mini_ecommerce_flutter/services/auth_api.dart';
import 'package:mini_ecommerce_flutter/services/session_service.dart';

class MemorySessionStore implements SessionStore {
  String? token;

  MemorySessionStore([this.token]);

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String refreshToken) async {
    token = refreshToken;
  }

  @override
  Future<void> clear() async {
    token = null;
  }
}

void main() {
  const user = {
    'id': 'user-123',
    'name': 'Demo User',
    'email': 'demo@example.com',
  };

  const tokens = {'accessToken': 'access-test', 'refreshToken': 'refresh-test'};

  http.Response success(Object? data) {
    return http.Response(jsonEncode({'success': true, 'data': data}), 200);
  }

  SessionService createService(
    MemorySessionStore store,
    Future<http.Response> Function(http.Request) handler,
  ) {
    final client = MockClient(handler);
    addTearDown(client.close);

    return SessionService(
      api: AuthApi(baseUrl: Uri.parse('https://example.com'), client: client),
      store: store,
    );
  }

  test('missing stored token does not contact backend', () async {
    final store = MemorySessionStore();

    final service = createService(store, (request) async {
      fail('No request expected');
    });

    expect(await service.restore(), isNull);
    expect(service.current, isNull);
  });

  test('login saves refresh token and user session', () async {
    final store = MemorySessionStore();

    final service = createService(store, (request) async {
      return success({'user': user, ...tokens});
    });

    final session = await service.login(
      email: 'demo@example.com',
      password: 'Example123!',
    );

    expect(session.userId, 'user-123');
    expect(session.name, 'Demo User');
    expect(service.current, same(session));
    expect(store.token, 'refresh-test');
  });

  test('registration creates a session', () async {
    final store = MemorySessionStore();

    final service = createService(store, (request) async {
      expect(request.url.path, '/api/auth/register');
      return success({'user': user, ...tokens});
    });

    final session = await service.register(
      name: 'Demo User',
      email: 'demo@example.com',
      password: 'Example123!',
    );

    expect(session.email, 'demo@example.com');
    expect(store.token, 'refresh-test');
  });

  test('restore rotates token before loading profile', () async {
    final store = MemorySessionStore('old-refresh');

    final service = createService(store, (request) async {
      if (request.url.path.endsWith('/refresh')) {
        expect(jsonDecode(request.body), {'refreshToken': 'old-refresh'});
        return success(tokens);
      }

      expect(request.url.path, '/api/auth/profile');
      expect(store.token, 'refresh-test');
      expect(request.headers['Authorization'], 'Bearer access-test');

      return success({'user': user});
    });

    final session = await service.restore();

    expect(session?.name, 'Demo User');
    expect(store.token, 'refresh-test');
  });

  test('rejected refresh token clears local session', () async {
    final store = MemorySessionStore('expired-token');

    final service = createService(store, (request) async {
      return http.Response(
        jsonEncode({'success': false, 'message': 'Invalid refresh token'}),
        401,
      );
    });

    expect(await service.restore(), isNull);
    expect(store.token, isNull);
  });

  test('connection failure preserves stored refresh token', () async {
    final store = MemorySessionStore('saved-token');

    final service = createService(store, (request) async {
      throw http.ClientException('Connection refused');
    });

    await expectLater(service.restore(), throwsA(isA<AuthApiException>()));

    expect(store.token, 'saved-token');
    expect(service.current, isNull);
  });

  test('invalid session response is not persisted', () async {
    final store = MemorySessionStore();

    final service = createService(store, (request) async {
      return success({'user': user, 'accessToken': 'only-access'});
    });

    await expectLater(
      service.login(email: 'demo@example.com', password: 'Example123!'),
      throwsA(isA<AuthApiException>()),
    );

    expect(store.token, isNull);
    expect(service.current, isNull);
  });

  test('successful logout clears stored session', () async {
    final store = MemorySessionStore();

    final service = createService(store, (request) async {
      if (request.url.path.endsWith('/logout')) {
        return success(null);
      }

      return success({'user': user, ...tokens});
    });

    await service.login(email: 'demo@example.com', password: 'Example123!');

    expect(await service.logout(), isTrue);
    expect(store.token, isNull);
    expect(service.current, isNull);
  });

  test('failed remote logout still clears local session', () async {
    final store = MemorySessionStore();

    final service = createService(store, (request) async {
      if (request.url.path.endsWith('/logout')) {
        throw http.ClientException('Connection refused');
      }

      return success({'user': user, ...tokens});
    });

    await service.login(email: 'demo@example.com', password: 'Example123!');

    expect(await service.logout(), isFalse);
    expect(store.token, isNull);
    expect(service.current, isNull);
  });
}
