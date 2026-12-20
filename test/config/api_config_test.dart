import 'package:flutter_test/flutter_test.dart';
import 'package:mini_ecommerce_flutter/config/api_config.dart';

void main() {
  test('accepts HTTPS API URL', () {
    expect(
      ApiConfig.parse('https://api.example.com', allowLocalHttp: false).scheme,
      'https',
    );
  });

  test('accepts local Android development URL', () {
    expect(
      ApiConfig.parse('http://10.0.2.2:5000', allowLocalHttp: true).host,
      '10.0.2.2',
    );
  });

  test('rejects HTTP outside development', () {
    expect(
      () => ApiConfig.parse('http://localhost:5000', allowLocalHttp: false),
      throwsFormatException,
    );
  });

  test('rejects remote HTTP even in development', () {
    expect(
      () => ApiConfig.parse('http://example.com', allowLocalHttp: true),
      throwsFormatException,
    );
  });

  test('rejects missing API URL', () {
    expect(
      () => ApiConfig.parse('', allowLocalHttp: true),
      throwsFormatException,
    );
  });

  test('rejects embedded credentials', () {
    expect(
      () => ApiConfig.parse(
        'https://user:password@example.com',
        allowLocalHttp: false,
      ),
      throwsFormatException,
    );
  });
}
