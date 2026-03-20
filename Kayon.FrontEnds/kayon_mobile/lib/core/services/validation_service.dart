/// Service de validation des entrées utilisateur
library;

class ValidationService {
  /// Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Email validation
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) return 'Email required';
    if (email.length > 254) return 'Email must be less than 254 characters';

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) return 'Please enter a valid email';

    return null;
  }

  // Password validation
  static String? validatePassword(String? password, {bool strict = false}) {
    if (password == null || password.isEmpty) return 'Password required';
    if (password.length < 8) return 'Password must be at least 8 characters';
    if (password.length > 128) {
      return 'Password must be less than 128 characters';
    }

    if (strict) {
      if (!RegExp(r'[A-Z]').hasMatch(password)) {
        return 'Password must contain at least one uppercase letter';
      }
      if (!RegExp(r'[a-z]').hasMatch(password)) {
        return 'Password must contain at least one lowercase letter';
      }
      if (!RegExp(r'[0-9]').hasMatch(password)) {
        return 'Password must contain at least one number';
      }
      if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
        return 'Password must contain at least one special character';
      }
    }

    return null;
  }

  // Phone validation
  static String? validatePhone(String? phone) {
    if (phone == null || phone.isEmpty) return 'Phone number required';

    final digitsOnly = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length < 10) return 'Phone number too short';
    if (digitsOnly.length > 15) return 'Phone number too long';

    return null;
  }

  // Number validation
  static String? validateNumber(String? value, {double? min, double? max}) {
    if (value == null || value.isEmpty) return 'Number required';

    final number = double.tryParse(value);
    if (number == null) return 'Please enter a valid number';

    if (min != null && number < min) return 'Must be at least $min';
    if (max != null && number > max) return 'Must be at most $max';

    return null;
  }

  // URL validation
  static String? validateUrl(String? url) {
    if (url == null || url.isEmpty) return 'URL required';

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );

    if (!urlRegex.hasMatch(url)) return 'Please enter a valid URL';

    return null;
  }

  // Text length validation
  static String? validateLength(
    String? text,
    int min,
    int max,
    String fieldName,
  ) {
    if (text == null || text.isEmpty) return '$fieldName required';
    if (text.length < min) return '$fieldName must be at least $min characters';
    if (text.length > max) return '$fieldName must be at most $max characters';

    return null;
  }

  /// Validate that confirmPassword matches password
  static String? validateConfirmPassword(
    String password,
    String confirmPassword,
  ) {
    if (confirmPassword.isEmpty) {
      return 'Confirm password is required';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  // SQL injection detection
  static bool isSuspiciousInput(String input) {
    final suspiciousPatterns = [
      r'drop\s+table',
      r'select\s+.*\s+from',
      r'insert\s+into',
      r'delete\s+from',
      r'update\s+.*\s+set',
      r'union\s+select',
      r'or\s+1\s*=\s*1',
      r'and\s+1\s*=\s*1',
      r'--',
      r'/\*.*\*/',
    ];

    final lowerInput = input.toLowerCase();
    return suspiciousPatterns.any(
      (pattern) => RegExp(pattern, caseSensitive: false).hasMatch(lowerInput),
    );
  }

  // HTML sanitization
  static String sanitizeInput(String input) {
    return input
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('&', '&amp;');
  }
}
