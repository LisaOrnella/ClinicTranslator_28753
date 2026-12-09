/// Form validators. Each returns `null` when the value is valid, or a short,
/// human-readable message explaining what is wrong.
class Validators {
  Validators._();

  static final RegExp _emailPattern =
      RegExp(r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*\.[a-zA-Z]{2,}$");

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required.';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required.';
    if (!_emailPattern.hasMatch(v)) return 'Enter a valid email address, like name@clinic.rw.';
    return null;
  }

  /// At least 8 characters with at least one letter and one number.
  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required.';
    if (v.length < 8) return 'Use at least 8 characters.';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Use at least one letter and one number.';
    }
    return null;
  }

  /// Login only checks that a password was typed; strength rules apply at sign-up.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password.';
    if (value != original) return 'Passwords do not match.';
    return null;
  }

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Full name is required.';
    if (v.length < 2) return 'Name is too short.';
    if (v.length > 80) return 'Name must be 80 characters or fewer.';
    if (RegExp(r'\d').hasMatch(v)) return 'Name should not contain numbers.';
    return null;
  }

  static String? maxLength(String? value, int max, {String field = 'This field'}) {
    if (value != null && value.trim().length > max) {
      return '$field must be $max characters or fewer.';
    }
    return null;
  }

  /// Message text for the translator: not empty and not absurdly long.
  static String? message(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Type or say something first.';
    if (v.length > 1000) return 'Message is too long. Split it into shorter sentences.';
    return null;
  }
}
