/// Owner-only local profile persisted strictly on this device.
/// No email, password, or server account data is collected in standalone mode.
class AppUser {
  const AppUser({
    required this.uid,
    required this.username,
    required this.age,
    required this.interests,
    required this.contentPreferences,
    required this.onboardingComplete,
    required this.feedPublished,
    required this.publishedItemCount,
    required this.notificationsEnabled,
    required this.dailyReminderEnabled,
    required this.exchangeAlertsEnabled,
    required this.privacyPauseMatching,
    required this.recentPartnerIds,
    required this.totalExchanges,
    required this.createdAt,
    required this.updatedAt,
    this.activeCycleId,
    this.activeSessionId,
    this.lastServerSyncAt,
  });

  final String uid;
  final String username;
  final int age;
  final List<String> interests;
  final List<String> contentPreferences;
  final bool onboardingComplete;
  final bool feedPublished;
  final int publishedItemCount;
  final bool notificationsEnabled;
  final bool dailyReminderEnabled;
  final bool exchangeAlertsEnabled;
  final bool privacyPauseMatching;
  final List<String> recentPartnerIds;
  final int totalExchanges;
  final String? activeCycleId;
  final String? activeSessionId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastServerSyncAt;

  AppUser copyWith({
    String? username,
    int? age,
    List<String>? interests,
    List<String>? contentPreferences,
    bool? onboardingComplete,
    bool? feedPublished,
    int? publishedItemCount,
    bool? notificationsEnabled,
    bool? dailyReminderEnabled,
    bool? exchangeAlertsEnabled,
    bool? privacyPauseMatching,
    List<String>? recentPartnerIds,
    int? totalExchanges,
    String? activeCycleId,
    String? activeSessionId,
    DateTime? updatedAt,
    DateTime? lastServerSyncAt,
  }) {
    return AppUser(
      uid: uid,
      username: username ?? this.username,
      age: age ?? this.age,
      interests: interests ?? this.interests,
      contentPreferences: contentPreferences ?? this.contentPreferences,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      feedPublished: feedPublished ?? this.feedPublished,
      publishedItemCount: publishedItemCount ?? this.publishedItemCount,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      exchangeAlertsEnabled:
          exchangeAlertsEnabled ?? this.exchangeAlertsEnabled,
      privacyPauseMatching: privacyPauseMatching ?? this.privacyPauseMatching,
      recentPartnerIds: recentPartnerIds ?? this.recentPartnerIds,
      totalExchanges: totalExchanges ?? this.totalExchanges,
      activeCycleId: activeCycleId ?? this.activeCycleId,
      activeSessionId: activeSessionId ?? this.activeSessionId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastServerSyncAt: lastServerSyncAt ?? this.lastServerSyncAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'age': age,
      'interests': interests,
      'contentPreferences': contentPreferences,
      'onboardingComplete': onboardingComplete,
      'feedPublished': feedPublished,
      'publishedItemCount': publishedItemCount,
      'notificationsEnabled': notificationsEnabled,
      'dailyReminderEnabled': dailyReminderEnabled,
      'exchangeAlertsEnabled': exchangeAlertsEnabled,
      'privacyPauseMatching': privacyPauseMatching,
      'recentPartnerIds': recentPartnerIds,
      'totalExchanges': totalExchanges,
      'activeCycleId': activeCycleId,
      'activeSessionId': activeSessionId,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'lastServerSyncAt': lastServerSyncAt?.toUtc().toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] as String? ?? '',
      username: map['username'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 18,
      interests: List<String>.from(map['interests'] as List? ?? const []),
      contentPreferences: List<String>.from(
        map['contentPreferences'] as List? ?? const [],
      ),
      onboardingComplete: map['onboardingComplete'] as bool? ?? false,
      feedPublished: map['feedPublished'] as bool? ?? false,
      publishedItemCount: (map['publishedItemCount'] as num?)?.toInt() ?? 0,
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      dailyReminderEnabled: map['dailyReminderEnabled'] as bool? ?? true,
      exchangeAlertsEnabled: map['exchangeAlertsEnabled'] as bool? ?? true,
      privacyPauseMatching: map['privacyPauseMatching'] as bool? ?? false,
      recentPartnerIds: List<String>.from(
        map['recentPartnerIds'] as List? ?? const [],
      ),
      totalExchanges: (map['totalExchanges'] as num?)?.toInt() ?? 0,
      activeCycleId: map['activeCycleId'] as String?,
      activeSessionId: map['activeSessionId'] as String?,
      createdAt: parseTimestamp(map['createdAt']) ?? DateTime.now().toUtc(),
      updatedAt: parseTimestamp(map['updatedAt']) ?? DateTime.now().toUtc(),
      lastServerSyncAt: parseTimestamp(map['lastServerSyncAt']),
    );
  }
}

DateTime? parseTimestamp(dynamic raw) {
  if (raw == null) return null;
  if (raw is DateTime) return raw.toUtc();
  if (raw is String) return DateTime.tryParse(raw)?.toUtc();
  if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw, isUtc: true);
  return null;
}
