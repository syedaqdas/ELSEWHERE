import 'age_calculator.dart';

abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _usernameRegex = RegExp(r'^[a-z0-9._]{3,20}$');

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter your email address.';
    if (!_emailRegex.hasMatch(trimmed)) return 'Enter a valid email address.';
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Enter a password.';
    if (raw.length < 8) return 'Password must be at least 8 characters.';
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(raw);
    final hasDigit = RegExp(r'[0-9]').hasMatch(raw);
    if (!hasLetter || !hasDigit) {
      return 'Use both letters and numbers for security.';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if ((value ?? '').isEmpty) return 'Enter your password.';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Confirm your password.';
    if (value != original) return 'Passwords do not match.';
    return null;
  }

  static String normalizeUsername(String raw) =>
      raw.trim().toLowerCase().replaceAll(RegExp(r'^@+'), '');

  static String? username(String? value) {
    final clean = normalizeUsername(value ?? '');
    if (clean.isEmpty) return 'Choose an anonymous username.';
    if (clean.length < 3) return 'At least 3 characters.';
    if (clean.length > 20) return 'Maximum 20 characters.';
    if (!_usernameRegex.hasMatch(clean)) {
      return 'Only lowercase letters, numbers, dots, and underscores.';
    }
    if (clean.startsWith('.') || clean.endsWith('.') || clean.contains('..')) {
      return 'Avoid leading, trailing, or repeated dots.';
    }
    const reserved = {
      'admin',
      'elsewhere',
      'support',
      'moderator',
      'system',
      'null',
      'stranger',
    };
    if (reserved.contains(clean)) {
      return 'That username is reserved.';
    }
    return null;
  }

  static String? dateOfBirth(DateTime? dob, DateTime referenceUtc) {
    if (dob == null) return 'Select your date of birth.';
    final age = AgeCalculator.calculateAge(
      dateOfBirth: dob,
      referenceUtc: referenceUtc,
    );
    if (age < 0 || age > AgeCalculator.maxSupportedAge) {
      return 'Enter a valid date of birth.';
    }
    if (age < AgeCalculator.minAdultAge) {
      return 'ELSEWHERE is strictly for adults aged 18 and older.';
    }
    return null;
  }

  static String? requiredText(
    String? value, {
    required String label,
    int minLength = 1,
    int maxLength = 500,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length < minLength) {
      return minLength == 1
          ? '$label is required.'
          : '$label must be at least $minLength characters.';
    }
    if (trimmed.length > maxLength) {
      return '$label must be $maxLength characters or fewer.';
    }
    return null;
  }

  static String? httpsUrl(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Enter a valid https:// link.' : null;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.host.isEmpty ||
        !uri.host.contains('.') ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return 'Enter a full web URL starting with https://';
    }
    if (uri.scheme == 'http') {
      return 'For safety, only https:// links are allowed.';
    }
    return null;
  }

  static String? imageUrl(String? value, {bool required = true}) {
    final urlErr = httpsUrl(value, required: required);
    if (urlErr != null) return urlErr;
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.parse(trimmed);
    final lowerPath = uri.path.toLowerCase();
    // Reject obvious executable/non-image extensions while still allowing CDN query-param image URLs.
    const blockedExt = ['.html', '.htm', '.php', '.exe', '.zip', '.pdf', '.js'];
    if (blockedExt.any(lowerPath.endsWith)) {
      return 'URL must point directly to an image, not a webpage or file.';
    }
    return null;
  }
}
