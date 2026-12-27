import 'package:elsewhere/utilities/age_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AgeCalculator', () {
    test('calculates exact age day before and day of birthday in IST', () {
      final dob = DateTime.utc(2008, 12, 27);
      // 2026-12-26 23:59 IST == 2026-12-26 18:29 UTC
      final dayBeforeIst = DateTime.utc(2026, 12, 26, 18, 29);
      // 2026-12-27 00:01 IST == 2026-12-26 18:31 UTC
      final birthdayIst = DateTime.utc(2026, 12, 26, 18, 31);

      expect(
        AgeCalculator.calculateAge(
          dateOfBirth: dob,
          referenceUtc: dayBeforeIst,
        ),
        17,
      );
      expect(
        AgeCalculator.isAdult(dateOfBirth: dob, referenceUtc: dayBeforeIst),
        isFalse,
      );

      expect(
        AgeCalculator.calculateAge(dateOfBirth: dob, referenceUtc: birthdayIst),
        18,
      );
      expect(
        AgeCalculator.isAdult(dateOfBirth: dob, referenceUtc: birthdayIst),
        isTrue,
      );
    });

    test('Feb 29 birthday turns older on March 1 in non-leap year', () {
      final dob = DateTime.utc(2004, 2, 29);
      final feb28 = DateTime.utc(2026, 2, 28, 10, 0);
      final mar1 = DateTime.utc(2026, 3, 1, 10, 0);

      expect(
        AgeCalculator.calculateAge(dateOfBirth: dob, referenceUtc: feb28),
        21,
      );
      expect(
        AgeCalculator.calculateAge(dateOfBirth: dob, referenceUtc: mar1),
        22,
      );
    });

    test('ISO date round trip rejects invalid calendar dates', () {
      expect(
        AgeCalculator.formatIsoDate(DateTime.utc(2002, 4, 7)),
        '2002-04-07',
      );
      expect(
        AgeCalculator.parseIsoDate('2002-04-07'),
        DateTime.utc(2002, 4, 7),
      );
      expect(AgeCalculator.parseIsoDate('2002-02-30'), isNull);
      expect(AgeCalculator.parseIsoDate('not-a-date'), isNull);
    });
  });
}
