import 'app_user.dart';

/// Reserved domain model for future backend-paired exchange sessions.
/// Never populated with fabricated users in standalone offline mode.
class ActivePair {
  const ActivePair({
    required this.cycleId,
    required this.sessionId,
    required this.partnerUid,
    required this.partnerUsername,
    required this.age,
    required this.status,
    required this.startsAt,
    required this.endsAt,
    required this.updatedAt,
  });

  final String cycleId;
  final String sessionId;
  final String partnerUid;
  final String partnerUsername;
  final int age;
  final String status;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime updatedAt;

  bool isLiveAt(DateTime utcNow) {
    final u = utcNow.toUtc();
    return status == 'active' && !u.isBefore(startsAt) && u.isBefore(endsAt);
  }

  Map<String, dynamic> toMap() {
    return {
      'cycleId': cycleId,
      'sessionId': sessionId,
      'partnerUid': partnerUid,
      'partnerUsername': partnerUsername,
      'age': age,
      'status': status,
      'startsAt': startsAt.toUtc().toIso8601String(),
      'endsAt': endsAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory ActivePair.fromMap(Map<String, dynamic> map) {
    return ActivePair(
      cycleId: map['cycleId'] as String? ?? '',
      sessionId: map['sessionId'] as String? ?? '',
      partnerUid: map['partnerUid'] as String? ?? '',
      partnerUsername: map['partnerUsername'] as String? ?? 'stranger',
      age: (map['age'] as num?)?.toInt() ?? 18,
      status: map['status'] as String? ?? 'expired',
      startsAt: parseTimestamp(map['startsAt']) ?? DateTime.now().toUtc(),
      endsAt: parseTimestamp(map['endsAt']) ?? DateTime.now().toUtc(),
      updatedAt: parseTimestamp(map['updatedAt']) ?? DateTime.now().toUtc(),
    );
  }
}
