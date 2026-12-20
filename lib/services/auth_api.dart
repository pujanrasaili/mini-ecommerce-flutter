import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthApiException implements Exception {
  final String message;
  final int? statusCode;

  const AuthApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class AuthApi {
  final Uri baseUrl;
  final http.Client client;
  final Duration timeout;

  AuthApi({
    required this.baseUrl,
    required this.client,
    this.timeout = const Duration(seconds: 15),
  }) {
    if (!['http', 'https'].contains(baseUrl.scheme) ||
        baseUrl.host.isEmpty ||
        baseUrl.userInfo.isNotEmpty ||
        baseUrl.hasQuery ||
        baseUrl.hasFragment ||
        (baseUrl.path.isNotEmpty && baseUrl.path != '/')) {
      throw ArgumentError('Invalid API base URL');
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _request(
      'POST',
      'register',
      body: {'name': name.trim(), 'email': email.trim(), 'password': password},
    );
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) {
    return _request(
      'POST',
      'login',
      body: {'email': email.trim(), 'password': password},
    );
  }

  Future<Map<String, dynamic>> refresh(String refreshToken) {
    return _request('POST', 'refresh', body: {'refreshToken': refreshToken});
  }

  Future<Map<String, dynamic>> profile(String accessToken) {
    return _request('GET', 'profile', accessToken: accessToken);
  }

  Future<void> logout({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _request(
      'POST',
      'logout',
      accessToken: accessToken,
      body: {'refreshToken': refreshToken},
      allowNullData: true,
    );
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    String? accessToken,
    bool allowNullData = false,
  }) async {
    final request = http.Request(
      method,
      baseUrl.resolve('/api/auth/$endpoint'),
    );

    request.followRedirects = false;
    request.headers['Accept'] = 'application/json';

    if (body != null) {
      request.bodyBytes = utf8.encode(jsonEncode(body));
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
    }

    if (accessToken != null) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }

    final http.Response response;

    try {
      response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on TimeoutException {
      throw const AuthApiException('Connection timed out');
    } on http.ClientException {
      throw const AuthApiException('Unable to connect to the server');
    }

    dynamic decoded;

    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw AuthApiException(
        'Invalid server response',
        statusCode: response.statusCode,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw AuthApiException(
        'Invalid server response',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw AuthApiException(
        _errorMessage(decoded),
        statusCode: response.statusCode,
      );
    }

    final data = decoded['data'];

    if (data == null && allowNullData) {
      return {};
    }

    if (data is! Map<String, dynamic>) {
      throw AuthApiException(
        'Invalid response data',
        statusCode: response.statusCode,
      );
    }

    return data;
  }
}

String _errorMessage(Map<String, dynamic> response) {
  final errors = response['errors'];

  if (errors is List) {
    final messages = <String>[];

    for (final error in errors) {
      if (error is Map &&
          error['field'] is String &&
          error['message'] is String) {
        messages.add('${error['field']}: ${error['message']}');
      }
    }

    if (messages.isNotEmpty) {
      return messages.take(3).join('\\n');
    }
  }

  final message = response['message'];

  return message is String && message.isNotEmpty ? message : 'Request failed';
}
