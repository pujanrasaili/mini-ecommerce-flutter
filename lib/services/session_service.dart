import 'auth_api.dart';

abstract class SessionStore {
  Future<String?> read();
  Future<void> write(String refreshToken);
  Future<void> clear();
}

class AuthSession {
  final String userId;
  final String name;
  final String email;
  final String accessToken;
  final String refreshToken;

  const AuthSession({
    required this.userId,
    required this.name,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
  });
}

class SessionService {
  final AuthApi api;
  final SessionStore store;

  AuthSession? _current;
  AuthSession? get current => _current;

  SessionService({required this.api, required this.store});

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final data = await api.login(email: email, password: password);

    return _saveSession(data, data);
  }

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await api.register(
      name: name,
      email: email,
      password: password,
    );

    return _saveSession(data, data);
  }

  Future<AuthSession?> restore() async {
    _current = null;

    final savedToken = await store.read();

    if (savedToken == null || savedToken.isEmpty) {
      return null;
    }

    try {
      final tokens = await api.refresh(savedToken);

      final accessToken = _requiredString(tokens, 'accessToken');
      final refreshToken = _requiredString(tokens, 'refreshToken');

      // Save the rotated token before requesting the profile.
      await store.write(refreshToken);

      final profile = await api.profile(accessToken);

      final session = _parseSession(profile, tokens);
      _current = session;

      return session;
    } on AuthApiException catch (error) {
      if (error.statusCode == 401) {
        await store.clear();
        return null;
      }

      rethrow;
    }
  }

  Future<bool> logout() async {
    final session = _current;
    bool confirmed = false;

    try {
      if (session != null) {
        await api.logout(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
        );
        confirmed = true;
      }
    } on AuthApiException {
      // Local logout must still complete when the server is unavailable.
    } finally {
      _current = null;
      await store.clear();
    }

    return confirmed;
  }

  Future<AuthSession> _saveSession(
    Map<String, dynamic> profile,
    Map<String, dynamic> tokens,
  ) async {
    final session = _parseSession(profile, tokens);

    await store.write(session.refreshToken);

    _current = session;

    return session;
  }

  AuthSession _parseSession(
    Map<String, dynamic> profile,
    Map<String, dynamic> tokens,
  ) {
    final user = profile['user'];

    if (user is! Map<String, dynamic>) {
      throw const AuthApiException('Invalid user profile');
    }

    return AuthSession(
      userId: _requiredString(user, 'id'),
      name: _requiredString(user, 'name'),
      email: _requiredString(user, 'email'),
      accessToken: _requiredString(tokens, 'accessToken'),
      refreshToken: _requiredString(tokens, 'refreshToken'),
    );
  }

  String _requiredString(Map<String, dynamic> data, String key) {
    final value = data[key];

    if (value is! String || value.trim().isEmpty) {
      throw const AuthApiException('Incomplete session response');
    }

    return value;
  }
}
