import 'dart:convert';

abstract final class AccountValidation {
  static String? name(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty || text.length > 100
        ? 'Enter a name (up to 100 characters)'
        : null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    return text.length > 254 ||
            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)
        ? 'Enter a valid email'
        : null;
  }

  static String? password(String? value, {bool creating = false}) {
    final text = value ?? '';
    if (text.isEmpty) return 'Enter your password';
    if (utf8.encode(text).length > 72) {
      return 'Password must be at most 72 bytes';
    }
    if (creating && text.runes.length < 12) return 'Use at least 12 characters';
    return null;
  }

  static String? confirmation(String? value, String password) =>
      value == password && password.isNotEmpty
      ? null
      : 'Passwords do not match';
}
