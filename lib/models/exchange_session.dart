import 'app_user.dart';

enum ExchangeSessionStatus {
  active,
  expired,
  blocked,
  endedByDeletion;

  String get value {
    switch (this) {
      case ExchangeSessionStatus.active:
        return 'active';
      case ExchangeSessionStatus.expired:
        return 'expired';
      case ExchangeSessionStatus.blocked:
        return 'blocked';
      case ExchangeSessionStatus.endedByDeletion:
        return 'ended_by_deletion';
    }
  }

  static ExchangeSessionStatus fromString(String? raw) {
    switch (raw) {
      case 'active':
        return ExchangeSessionStatus.active;
      case 'blocked':
        return ExchangeSessionStatus.blocked;
      case 'ended_by_deletion':
        return ExchangeSessionStatus.endedByDeletion;
      case 'expired':
      default:
        return ExchangeSessionStatus.expired;
    }
  }
}

class ExchangeSession {
  const ExchangeSession({
    required this.id,
    required this.cycleId,
    required this.age,
    required this.userAUid,
    required this.userBUid,
    required this.userAUsername,
    required this.userBUsername,
    required this.status,
    required this.startsAt,
    required this.endsAt,
    required this.createdAt,
    required this.createdByUid,
  });

  final String id;
  final String cycleId;
  final int age;
  final String userAUid;
  final String userBUid;
  final String userAUsername;
  final String userBUsername;
  final ExchangeSessionStatus status;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime createdAt;
  final String createdByUid;

  String partnerUidFor(String myUid) => myUid == userAUid ? userBUid : userAUid;

  String partnerUsernameFor(String myUid) =>
      myUid == userAUid ? userBUsername : userAUsername;

  bool isLiveAt(DateTime utcNow) {
    final u = utcNow.toUtc();
    return status == ExchangeSessionStatus.active &&
        !u.isBefore(startsAt) &&
        u.isBefore(endsAt);
  }

  bool involves(String uid) => uid == userAUid || uid == userBUid;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cycleId': cycleId,
      'age': age,
      'userAUid': userAUid,
      'userBUid': userBUid,
      'userAUsername': userAUsername,
      'userBUsername': userBUsername,
      'status': status.value,
      'startsAt': startsAt.toUtc().toIso8601String(),
      'endsAt': endsAt.toUtc().toIso8601String(),
      'createdAt': createdAt.toUtc().toIso8601String(),
      'createdByUid': createdByUid,
    };
  }

  factory ExchangeSession.fromMap(Map<String, dynamic> map) {
    return ExchangeSession(
      id: map['id'] as String? ?? '',
      cycleId: map['cycleId'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 18,
      userAUid: map['userAUid'] as String? ?? '',
      userBUid: map['userBUid'] as String? ?? '',
      userAUsername: map['userAUsername'] as String? ?? 'stranger',
      userBUsername: map['userBUsername'] as String? ?? 'stranger',
      status: ExchangeSessionStatus.fromString(map['status'] as String?),
      startsAt: parseTimestamp(map['startsAt']) ?? DateTime.now().toUtc(),
      endsAt: parseTimestamp(map['endsAt']) ?? DateTime.now().toUtc(),
      createdAt: parseTimestamp(map['createdAt']) ?? DateTime.now().toUtc(),
      createdByUid: map['createdByUid'] as String? ?? '',
    );
  }
}
