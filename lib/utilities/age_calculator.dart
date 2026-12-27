import 'rotation_clock.dart';

/// Computes age strictly using IST calendar dates so matching cohorts align
/// consistently with the 9:00 AM IST rotation boundary.
abstract final class AgeCalculator {
  static const int minAdultAge = 18;
  static const int maxSupportedAge = 120;

  /// Calculates full completed years between [dateOfBirth] and [referenceUtc].
  /// For Feb 29 birthdays in non-leap years, the birthday is observed on Mar 1.
  static int calculateAge({
    required DateTime dateOfBirth,
    required DateTime referenceUtc,
  }) {
    final refIst = RotationClock.istDateOf(referenceUtc);
    int age = refIst.year - dateOfBirth.year;
    final hasHadBirthdayThisYear =
        (refIst.month > dateOfBirth.month) ||
        (refIst.month == dateOfBirth.month && refIst.day >= dateOfBirth.day);
    if (!hasHadBirthdayThisYear) {
      age -= 1;
    }
    return age;
  }

  static bool isAdult({
    required DateTime dateOfBirth,
    required DateTime referenceUtc,
  }) {
    final age = calculateAge(
      dateOfBirth: dateOfBirth,
      referenceUtc: referenceUtc,
    );
    return age >= minAdultAge && age <= maxSupportedAge;
  }

  /// Stores DOB as canonical `YYYY-MM-DD` inside `private_profiles/{uid}` only.
  static String formatIsoDate(DateTime dob) {
    final y = dob.year.toString().padLeft(4, '0');
    final m = dob.month.toString().padLeft(2, '0');
    final d = dob.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? parseIsoDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    final dt = DateTime.utc(y, m, d);
    if (dt.year != y || dt.month != m || dt.day != d) return null;
    return dt;
  }

  static String formatBirthMonthDay(DateTime dob) {
    final m = dob.month.toString().padLeft(2, '0');
    final d = dob.day.toString().padLeft(2, '0');
    return '$m-$d';
  }
}
