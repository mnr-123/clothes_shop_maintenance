/// Form validation rules. Each function returns an error message,
/// or null when the value is valid.
class Validators {
  Validators._();

  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    final RegExp pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != original) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// A price must be a number above 0.
  static String? price(String? value) {
    final double? number = double.tryParse((value ?? '').trim());
    if (number == null || number <= 0) {
      return 'Enter a price above 0';
    }
    return null;
  }

  /// A whole number that is 0 or more (for example stock).
  static String? wholeNumber(String? value) {
    final int? number = int.tryParse((value ?? '').trim());
    if (number == null || number < 0) {
      return 'Enter a whole number (0 or more)';
    }
    return null;
  }

  /// A whole number that is 1 or more (for example a quantity).
  static String? positiveWholeNumber(String? value) {
    final int? number = int.tryParse((value ?? '').trim());
    if (number == null || number < 1) {
      return 'Enter a whole number above 0';
    }
    return null;
  }

  /// An optional money amount. Empty is allowed.
  static String? optionalAmount(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final double? number = double.tryParse(text);
    if (number == null || number < 0) {
      return 'Enter an amount of 0 or more';
    }
    return null;
  }
}
