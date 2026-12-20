import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;

import 'config/api_config.dart';
import 'screens/auth_gate.dart';
import 'services/auth_api.dart';
import 'services/secure_session_store.dart';
import 'services/session_service.dart';
import 'theme/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SessionService? service;

  try {
    final baseUrl = ApiConfig.fromEnvironment();

    service = SessionService(
      api: AuthApi(baseUrl: baseUrl, client: http.Client()),
      store: SecureSessionStore(),
    );
  } on FormatException {
    // The UI reports missing or invalid configuration.
  }

  runApp(MyShopApp(sessionService: service));
}

class MyShopApp extends StatelessWidget {
  const MyShopApp({super.key, this.sessionService});

  final SessionService? sessionService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyShop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.light(
          primary: AppColors.ink,
          onPrimary: Colors.white,
          secondary: AppColors.accent,
          surface: AppColors.card,
          primaryContainer: Color(0xFFFFF1C2),
          onPrimaryContainer: AppColors.ink,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          foregroundColor: AppColors.ink,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.ink,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: AppColors.ink,
          contentTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: sessionService == null
          ? const Scaffold(
              body: Center(
                child: Text('Configure API_BASE_URL to connect MyShop.'),
              ),
            )
          : AuthGate(service: sessionService!),
    );
  }
}
