class AuthValidators {
  static const _minPasswordLength = 8;
  static const _minNameLength = 2;
  static const _minPhoneDigits = 7;
  static const _maxPhoneDigits = 15;

  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static final _hasLower = RegExp(r'[a-z]');
  static final _hasUpper = RegExp(r'[A-Z]');
  static final _hasDigit = RegExp(r'[0-9]');
  static final _hasSpecial = RegExp(r'[^A-Za-z0-9]');
  static final _hasLetter =
      RegExp(r'[A-Za-z\u00C0-\u024F\u0400-\u04FF\u0600-\u06FF]');
  static final _phoneStripped = RegExp(r'^(\+|0)\d{6,14}$');

  // ─── Email ───────────────────────────────────────────────────────
  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  // ─── Password — LOGIN (permissive) ───────────────────────────────
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    return null;
  }

  // ─── Password — REGISTER (strict) ────────────────────────────────
  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < _minPasswordLength) {
      return 'Password must be at least $_minPasswordLength characters';
    }
    if (!_hasLower.hasMatch(value)) return 'Must include a lowercase letter';
    if (!_hasUpper.hasMatch(value)) return 'Must include an uppercase letter';
    if (!_hasDigit.hasMatch(value)) return 'Must include a digit';
    if (!_hasSpecial.hasMatch(value)) return 'Must include a special character';
    return null;
  }

  // ─── Confirm password (register only) ────────────────────────────
  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != originalPassword) return 'Passwords do not match';
    return null;
  }

  // ─── Full name (register only) ───────────────────────────────────
  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Full name is required';
    if (v.length < _minNameLength) {
      return 'Name must be at least $_minNameLength characters';
    }
    if (_hasDigit.hasMatch(v)) return 'Name cannot contain numbers';
    if (!_hasLetter.hasMatch(v)) return 'Name must contain letters';
    return null;
  }

  // ─── Phone number (register only) ───────────────────────────────
  static String? phoneNumber(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Phone number is required';

    final cleaned = v.replaceAll(RegExp(r'[\s\-().]'), '');
    if (!_phoneStripped.hasMatch(cleaned)) {
      return 'Phone must start with + or 0 and contain only digits';
    }

    final digits = cleaned.replaceAll('+', '');
    if (RegExp(r'^0+$').hasMatch(digits)) return 'Enter a valid phone number';

    if (digits.length < _minPhoneDigits || digits.length > _maxPhoneDigits) {
      return 'Phone must be $_minPhoneDigits–$_maxPhoneDigits digits';
    }
    return null;
  }
}