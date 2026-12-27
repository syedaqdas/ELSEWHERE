import 'app_user.dart';

enum MatchTicketStatus {
  waiting,
  matched,
  cancelled;

  static MatchTicketStatus fromString(String? raw) {
    switch (raw) {
      case 'matched':
        return MatchTicketStatus.matched;
      case 'cancelled':
        return MatchTicketStatus.cancelled;
      case 'waiting':
      default:
        return MatchTicketStatus.waiting;
    }
  }
}

class MatchTicket {
  const MatchTicket({
    required this.uid,
    required this.username,
    required this.age,
    required this.cycleId,
    required this.status,
    required this.randomSortKey,
    required this.startsAt,
    required this.endsAt,
    required this.createdAt,
    this.matchedWithUid,
    this.sessionId,
    this.matchedAt,
  });

  final String uid;
  final String username;
  final int age;
  final String cycleId;
  final MatchTicketStatus status;
  final double randomSortKey;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime createdAt;
  final String? matchedWithUid;
  final String? sessionId;
  final DateTime? matchedAt;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'age': age,
      'cycleId': cycleId,
      'status': status.name,
      'randomSortKey': randomSortKey,
      'startsAt': startsAt.toUtc().toIso8601String(),
      'endsAt': endsAt.toUtc().toIso8601String(),
      'createdAt': createdAt.toUtc().toIso8601String(),
      'matchedWithUid': matchedWithUid,
      'sessionId': sessionId,
      'matchedAt': matchedAt?.toUtc().toIso8601String(),
    };
  }

  factory MatchTicket.fromMap(Map<String, dynamic> map) {
    return MatchTicket(
      uid: map['uid'] as String? ?? '',
      username: map['username'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 18,
      cycleId: map['cycleId'] as String? ?? '',
      status: MatchTicketStatus.fromString(map['status'] as String?),
      randomSortKey: (map['randomSortKey'] as num?)?.toDouble() ?? 0.5,
      startsAt: parseTimestamp(map['startsAt']) ?? DateTime.now().toUtc(),
      endsAt: parseTimestamp(map['endsAt']) ?? DateTime.now().toUtc(),
      createdAt: parseTimestamp(map['createdAt']) ?? DateTime.now().toUtc(),
      matchedWithUid: map['matchedWithUid'] as String?,
      sessionId: map['sessionId'] as String?,
      matchedAt: parseTimestamp(map['matchedAt']),
    );
  }
}
