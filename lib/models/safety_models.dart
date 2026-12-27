import 'app_user.dart';

class UserReport {
  const UserReport({
    required this.id,
    required this.reporterUid,
    required this.reportedUid,
    required this.reason,
    required this.details,
    required this.createdAt,
    this.sessionId,
    this.feedItemId,
    this.cycleId,
    this.status = 'open',
  });

  final String id;
  final String reporterUid;
  final String reportedUid;
  final String reason;
  final String details;
  final String? sessionId;
  final String? feedItemId;
  final String? cycleId;
  final String status;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reporterUid': reporterUid,
      'reportedUid': reportedUid,
      'reason': reason,
      'details': details,
      'sessionId': sessionId,
      'feedItemId': feedItemId,
      'cycleId': cycleId,
      'status': status,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }
}

class BlockedEntry {
  const BlockedEntry({
    required this.blockedUid,
    required this.blockedUsername,
    required this.pairId,
    required this.createdAt,
    this.reason,
  });

  final String blockedUid;
  final String blockedUsername;
  final String pairId;
  final String? reason;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'blockedUid': blockedUid,
      'blockedUsername': blockedUsername,
      'pairId': pairId,
      'reason': reason,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  factory BlockedEntry.fromMap(Map<String, dynamic> map) {
    return BlockedEntry(
      blockedUid: map['blockedUid'] as String? ?? '',
      blockedUsername: map['blockedUsername'] as String? ?? 'stranger',
      pairId: map['pairId'] as String? ?? '',
      reason: map['reason'] as String?,
      createdAt: parseTimestamp(map['createdAt']) ?? DateTime.now().toUtc(),
    );
  }
}
