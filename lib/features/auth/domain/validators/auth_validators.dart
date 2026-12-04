/// Pure-Dart validation rules from docs/specs/auth-profile.md.
/// Each method returns an error message, or `null` when the value is valid.
class AuthValidators {
  const AuthValidators._();

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? name(String value) {
    final length = value.trim().length;
    if (length < 2 || length > 40) {
      return 'Name must be 2 to 40 characters';
    }
    return null;
  }

  static String? email(String value) {
    if (!_email.hasMatch(normalizeEmail(value))) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? password(String value) {
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  static String? confirmPassword(String password, String confirmation) {
    if (password != confirmation) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Emails are trimmed and lowercased before being sent (spec § 7).
  static String normalizeEmail(String value) => value.trim().toLowerCase();
}
