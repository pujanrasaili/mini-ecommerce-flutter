import 'package:flutter/foundation.dart';

class ApiConfig {
  static Uri fromEnvironment() {
    const value = String.fromEnvironment('API_BASE_URL');

    return parse(value, allowLocalHttp: kDebugMode);
  }

  static Uri parse(String value, {required bool allowLocalHttp}) {
    final uri = Uri.tryParse(value.trim());

    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        (uri.hasPort && (uri.port < 1 || uri.port > 65535))) {
      throw const FormatException('Invalid API base URL');
    }

    if (uri.scheme == 'https') {
      return uri;
    }

    const localHosts = {'localhost', '127.0.0.1', '10.0.2.2', '::1'};

    if (uri.scheme == 'http' &&
        allowLocalHttp &&
        localHosts.contains(uri.host)) {
      return uri;
    }

    throw const FormatException('HTTPS is required');
  }
}
