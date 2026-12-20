import 'package:flutter_test/flutter_test.dart';
import 'package:mini_ecommerce_flutter/utils/auth_validators.dart';

String repeat(String value, int count) => List.filled(count, value).join();

void main() {
  test('name is required', () {
    expect(AuthValidators.name(null), isNotNull);
    expect(AuthValidators.name('   '), isNotNull);
  });

  test('name accepts minimum and maximum lengths', () {
    expect(AuthValidators.name(' AB '), isNull);
    expect(AuthValidators.name(repeat('a', 50)), isNull);
  });

  test('name rejects invalid lengths', () {
    expect(AuthValidators.name('A'), isNotNull);
    expect(AuthValidators.name(repeat('a', 51)), isNotNull);
  });

  test('email is required', () {
    expect(AuthValidators.email(null), isNotNull);
    expect(AuthValidators.email(' '), isNotNull);
  });

  test('email accepts common valid addresses', () {
    expect(AuthValidators.email(' demo@example.com '), isNull);
    expect(AuthValidators.email('user+shop@example.co.uk'), isNull);
  });

  test('email rejects invalid formats', () {
    for (final email in [
      'demo',
      '@example.com',
      'demo@',
      'demo@example',
      'demo@@example.com',
      'demo @example.com',
      'demo@example..com',
    ]) {
      expect(AuthValidators.email(email), isNotNull);
    }
  });

  test('oversized email is rejected', () {
    expect(
      AuthValidators.email('${repeat('a', 255)}@example.com'),
      'Email address is too long',
    );
  });

  test('login password is required', () {
    expect(AuthValidators.loginPassword(null), isNotNull);
    expect(AuthValidators.loginPassword(''), isNotNull);
  });

  test('login does not require registration password complexity', () {
    expect(AuthValidators.loginPassword('legacy'), isNull);
    expect(AuthValidators.loginPassword('a'), isNull);
  });

  test('password limit is measured in UTF-8 bytes', () {
    expect(AuthValidators.loginPassword(repeat('a', 72)), isNull);
    expect(AuthValidators.loginPassword(repeat('a', 73)), isNotNull);
    expect(AuthValidators.loginPassword(repeat('\u00e9', 36)), isNull);
    expect(AuthValidators.loginPassword(repeat('\u00e9', 37)), isNotNull);
  });

  test('registration rejects short passwords', () {
    expect(AuthValidators.registrationPassword('Ab1!'), isNotNull);
  });

  test('registration requires all password categories', () {
    for (final password in [
      'example123!',
      'EXAMPLE123!',
      'Example!abc',
      'Example123',
      'Example123#',
    ]) {
      expect(AuthValidators.registrationPassword(password), isNotNull);
    }
  });

  test('registration rejects unsupported leading characters', () {
    expect(AuthValidators.registrationPassword('#Example123!'), isNotNull);
  });

  test('registration accepts passwords matching backend rules', () {
    expect(AuthValidators.registrationPassword('Example123!'), isNull);
    expect(AuthValidators.registrationPassword('Abcdef1@'), isNull);
    expect(
      AuthValidators.registrationPassword('Ab1!${repeat('a', 68)}'),
      isNull,
    );
  });

  test('confirmation requires an exact password match', () {
    expect(AuthValidators.confirmPassword('', 'Example123!'), isNotNull);
    expect(AuthValidators.confirmPassword('wrong', 'Example123!'), isNotNull);
    expect(
      AuthValidators.confirmPassword('Example123!', 'Example123!'),
      isNull,
    );
  });
}
