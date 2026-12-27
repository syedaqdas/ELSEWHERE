import 'package:elsewhere/utilities/rotation_clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RotationClock (9:00 AM IST / 03:30 UTC)', () {
    test('08:59:59 IST belongs to previous day cycle', () {
      // 2026-12-27 08:59:59 IST == 2026-12-27 03:29:59 UTC
      final instant = DateTime.utc(2026, 12, 27, 3, 29, 59);
      final cycle = RotationClock.cycleFor(instant);

      expect(cycle.cycleId, '2026-12-26');
      expect(cycle.startsAtUtc, DateTime.utc(2026, 12, 26, 3, 30));
      expect(cycle.endsAtUtc, DateTime.utc(2026, 12, 27, 3, 30));
      expect(cycle.remainingAt(instant), const Duration(seconds: 1));
      expect(cycle.contains(instant), isTrue);
      expect(cycle.isExpiredAt(instant), isFalse);
    });

    test('09:00:00 IST exactly opens the new day cycle', () {
      // 2026-12-27 09:00:00 IST == 2026-12-27 03:30:00 UTC
      final instant = DateTime.utc(2026, 12, 27, 3, 30, 0);
      final cycle = RotationClock.cycleFor(instant);

      expect(cycle.cycleId, '2026-12-27');
      expect(cycle.startsAtUtc, DateTime.utc(2026, 12, 27, 3, 30));
      expect(cycle.endsAtUtc, DateTime.utc(2026, 12, 28, 3, 30));
      expect(cycle.remainingAt(instant), const Duration(hours: 24));
      expect(cycle.progressAt(instant), closeTo(0.0, 0.0001));
    });

    test('previous cycle is strictly expired at exact boundary', () {
      final oldCycle = RotationClock.fromCycleId('2026-12-26');
      final boundary = DateTime.utc(2026, 12, 27, 3, 30, 0);
      expect(oldCycle.isExpiredAt(boundary), isTrue);
      expect(oldCycle.contains(boundary), isFalse);
      expect(oldCycle.remainingAt(boundary), Duration.zero);
    });

    test(
      'IST midnight belongs to the cycle started at 9 AM previous IST day',
      () {
        // 2026-12-28 00:00:00 IST == 2026-12-27 18:30:00 UTC
        final midnightIst = DateTime.utc(2026, 12, 27, 18, 30);
        final cycle = RotationClock.cycleFor(midnightIst);
        expect(cycle.cycleId, '2026-12-27');
        expect(cycle.remainingAt(midnightIst), const Duration(hours: 9));
      },
    );

    test('year rollover handled cleanly', () {
      final before = DateTime.utc(2027, 1, 1, 3, 29);
      final after = DateTime.utc(2027, 1, 1, 3, 30);
      expect(RotationClock.cycleFor(before).cycleId, '2026-12-31');
      expect(RotationClock.cycleFor(after).cycleId, '2027-01-01');
    });

    test('leap day cycle handled cleanly', () {
      final leap = DateTime.utc(2024, 2, 29, 3, 30);
      final cycle = RotationClock.cycleFor(leap);
      expect(cycle.cycleId, '2024-02-29');
      expect(cycle.endsAtUtc, DateTime.utc(2024, 3, 1, 3, 30));
    });

    test('countdown formats HH:MM:SS cleanly and clamps negatives to zero', () {
      expect(
        RotationClock.formatCountdown(
          const Duration(hours: 5, minutes: 7, seconds: 9),
        ),
        '05:07:09',
      );
      expect(
        RotationClock.formatCountdown(const Duration(seconds: -12)),
        '00:00:00',
      );
    });
  });
}
