import 'dart:convert';

class AuthValidators {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$');

  static final _passwordPattern = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]',
  );

  static String? name(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) return 'Enter name';

    if (name.runes.length < 2 || name.runes.length > 50) {
      return 'Name must be between 2 and 50 characters';
    }

    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) return 'Enter email';

    if (email.runes.length > 254) {
      return 'Email address is too long';
    }

    if (!_emailPattern.hasMatch(email)) {
      return 'Enter a valid email';
    }

    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter password';
    }

    if (utf8.encode(value).length > 72) {
      return 'Password must not exceed 72 UTF-8 bytes';
    }

    return null;
  }

  static String? registrationPassword(String? value) {
    final error = loginPassword(value);
    if (error != null) return error;

    final password = value!;

    if (password.runes.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (!RegExp(r'^[A-Za-z\d@$!%*?&]').hasMatch(password)) {
      return 'Start with a letter, number or supported symbol';
    }

    if (!_passwordPattern.hasMatch(password)) {
      return r'Use uppercase, lowercase, a number and one of @$!%*?&';
    }

    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirm password';
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }
}
