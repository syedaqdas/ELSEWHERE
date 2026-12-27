import 'package:intl/intl.dart';

/// Represents a single 24-hour ELSEWHERE exchange cycle anchored to 9:00 AM IST.
class ExchangeCycle {
  const ExchangeCycle({
    required this.cycleId,
    required this.startsAtUtc,
    required this.endsAtUtc,
  });

  /// IST start date formatted as `YYYY-MM-DD`.
  final String cycleId;

  /// Exact UTC start instant (`03:30:00 UTC` on [cycleId]).
  final DateTime startsAtUtc;

  /// Exact UTC end instant (24 hours after [startsAtUtc]).
  final DateTime endsAtUtc;

  bool contains(DateTime utcInstant) {
    final u = utcInstant.toUtc();
    return !u.isBefore(startsAtUtc) && u.isBefore(endsAtUtc);
  }

  bool isExpiredAt(DateTime utcInstant) =>
      !utcInstant.toUtc().isBefore(endsAtUtc);

  Duration remainingAt(DateTime utcInstant) {
    final diff = endsAtUtc.difference(utcInstant.toUtc());
    return diff.isNegative ? Duration.zero : diff;
  }

  double progressAt(DateTime utcInstant) {
    final totalMs = endsAtUtc.difference(startsAtUtc).inMilliseconds;
    final elapsedMs = utcInstant.toUtc().difference(startsAtUtc).inMilliseconds;
    return (elapsedMs / totalMs).clamp(0.0, 1.0);
  }

  @override
  bool operator ==(Object other) =>
      other is ExchangeCycle &&
      other.cycleId == cycleId &&
      other.startsAtUtc == startsAtUtc &&
      other.endsAtUtc == endsAtUtc;

  @override
  int get hashCode => Object.hash(cycleId, startsAtUtc, endsAtUtc);

  @override
  String toString() => 'ExchangeCycle($cycleId, $startsAtUtc -> $endsAtUtc)';
}

/// Deterministic 9:00 AM IST rotation clock.
/// IST is strictly UTC+05:30 with no Daylight Saving Time.
abstract final class RotationClock {
  static const Duration istOffset = Duration(hours: 5, minutes: 30);
  static const int rotationHourIst = 9;
  static const int rotationMinuteIst = 0;

  /// 9:00 AM IST equals 03:30 AM UTC.
  static const int rotationHourUtc = 3;
  static const int rotationMinuteUtc = 30;

  static final DateFormat _shortDateFormat = DateFormat('d MMM');

  /// Converts any [DateTime] into a wall-clock UTC [DateTime] shifted by +05:30.
  static DateTime toIstWall(DateTime instant) => instant.toUtc().add(istOffset);

  /// Returns the IST calendar date (year, month, day) for [instant].
  static DateTime istDateOf(DateTime instant) {
    final ist = toIstWall(instant);
    return DateTime.utc(ist.year, ist.month, ist.day);
  }

  /// Returns the active 24-hour exchange cycle containing [instant].
  static ExchangeCycle cycleFor(DateTime instant) {
    final ist = toIstWall(instant);
    final beforeRotation =
        ist.hour < rotationHourIst ||
        (ist.hour == rotationHourIst && ist.minute < rotationMinuteIst);

    final startIstDate = beforeRotation
        ? DateTime.utc(ist.year, ist.month, ist.day - 1)
        : DateTime.utc(ist.year, ist.month, ist.day);

    final startsAtUtc = DateTime.utc(
      startIstDate.year,
      startIstDate.month,
      startIstDate.day,
      rotationHourUtc,
      rotationMinuteUtc,
    );
    final endsAtUtc = startsAtUtc.add(const Duration(hours: 24));

    return ExchangeCycle(
      cycleId: formatCycleId(startIstDate),
      startsAtUtc: startsAtUtc,
      endsAtUtc: endsAtUtc,
    );
  }

  /// Parses a `YYYY-MM-DD` [cycleId] back into an [ExchangeCycle].
  static ExchangeCycle fromCycleId(String cycleId) {
    final parts = cycleId.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid cycleId: $cycleId');
    }
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final day = int.parse(parts[2]);
    final startsAtUtc = DateTime.utc(
      year,
      month,
      day,
      rotationHourUtc,
      rotationMinuteUtc,
    );
    return ExchangeCycle(
      cycleId: formatCycleId(DateTime.utc(year, month, day)),
      startsAtUtc: startsAtUtc,
      endsAtUtc: startsAtUtc.add(const Duration(hours: 24)),
    );
  }

  static String formatCycleId(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatCountdown(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final hours = safe.inHours.toString().padLeft(2, '0');
    final minutes = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  static String formatCompactRemaining(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final h = safe.inHours;
    final m = safe.inMinutes % 60;
    if (h > 0) return '${h}h ${m}m left';
    if (m > 0) return '${m}m left';
    return '${safe.inSeconds}s left';
  }

  static String formatCycleWindow(ExchangeCycle cycle) {
    final startIst = toIstWall(cycle.startsAtUtc);
    final endIst = toIstWall(cycle.endsAtUtc);
    final startLabel = _shortDateFormat.format(startIst);
    final endLabel = _shortDateFormat.format(endIst);
    return '$startLabel, 9:00 AM – $endLabel, 9:00 AM IST';
  }

  static String formatFriendlyCycleDate(String cycleId) {
    try {
      final cycle = fromCycleId(cycleId);
      return DateFormat('EEE, d MMM').format(toIstWall(cycle.startsAtUtc));
    } catch (_) {
      return cycleId;
    }
  }
}
