import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'session_service.dart';

class SecureSessionStore implements SessionStore {
  static const _tokenKey = 'myshop_refresh_token';

  final FlutterSecureStorage _storage;

  SecureSessionStore({FlutterSecureStorage? storage})
    : _storage = storage ?? FlutterSecureStorage();

  @override
  Future<String?> read() {
    return _storage.read(key: _tokenKey);
  }

  @override
  Future<void> write(String refreshToken) {
    return _storage.write(key: _tokenKey, value: refreshToken);
  }

  @override
  Future<void> clear() {
    return _storage.delete(key: _tokenKey);
  }
}
