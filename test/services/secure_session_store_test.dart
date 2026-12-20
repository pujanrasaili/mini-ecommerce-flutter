import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mini_ecommerce_flutter/services/secure_session_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('empty storage has no session token', () async {
    final store = SecureSessionStore();

    expect(await store.read(), isNull);
  });

  test('refresh token can be stored and retrieved', () async {
    final store = SecureSessionStore();

    await store.write('test-refresh-token');

    expect(await store.read(), 'test-refresh-token');
  });

  test('rotated refresh token replaces previous token', () async {
    final store = SecureSessionStore();

    await store.write('old-token');
    await store.write('new-token');

    expect(await store.read(), 'new-token');
  });

  test('logout removes only the session token', () async {
    final storage = FlutterSecureStorage();
    final store = SecureSessionStore(storage: storage);

    await storage.write(key: 'other_setting', value: 'preserved');
    await store.write('test-token');
    await store.clear();

    expect(await store.read(), isNull);
    expect(await storage.read(key: 'other_setting'), 'preserved');
  });
}
