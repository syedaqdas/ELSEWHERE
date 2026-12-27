import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists ELSEWHERE's local standalone profile, feed, and preferences on-device.
/// Zero cloud sync, zero analytics, zero credentials stored.
class LocalPreferencesService {
  LocalPreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _kUserJson = 'elsewhere_local_user_v1';
  static const _kPrivateProfileJson = 'elsewhere_local_private_v1';
  static const _kFeedMetaJson = 'elsewhere_local_feed_meta_v1';
  static const _kFeedItemsJson = 'elsewhere_local_feed_items_v1';
  static const _kLastSeenCycleId = 'elsewhere_last_seen_cycle_id';
  static const _kNotificationsEnabled = 'elsewhere_notifications_enabled';
  static const _kDailyReminderEnabled = 'elsewhere_daily_reminder_enabled';
  static const _kExchangeAlertsEnabled = 'elsewhere_exchange_alerts_enabled';

  Map<String, dynamic>? readJsonMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  List<Map<String, dynamic>> readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeJsonMap(String key, Map<String, dynamic> value) =>
      _prefs.setString(key, jsonEncode(value));

  Future<void> writeJsonList(String key, List<Map<String, dynamic>> value) =>
      _prefs.setString(key, jsonEncode(value));

  Map<String, dynamic>? get userMap => readJsonMap(_kUserJson);
  Future<void> saveUserMap(Map<String, dynamic> map) =>
      writeJsonMap(_kUserJson, map);

  Map<String, dynamic>? get privateProfileMap =>
      readJsonMap(_kPrivateProfileJson);
  Future<void> savePrivateProfileMap(Map<String, dynamic> map) =>
      writeJsonMap(_kPrivateProfileJson, map);

  Map<String, dynamic>? get feedMetaMap => readJsonMap(_kFeedMetaJson);
  Future<void> saveFeedMetaMap(Map<String, dynamic> map) =>
      writeJsonMap(_kFeedMetaJson, map);

  List<Map<String, dynamic>> get feedItemsList => readJsonList(_kFeedItemsJson);
  Future<void> saveFeedItemsList(List<Map<String, dynamic>> list) =>
      writeJsonList(_kFeedItemsJson, list);

  String? get lastSeenCycleId => _prefs.getString(_kLastSeenCycleId);

  Future<void> setLastSeenCycleId(String cycleId) =>
      _prefs.setString(_kLastSeenCycleId, cycleId);

  bool get notificationsEnabled =>
      _prefs.getBool(_kNotificationsEnabled) ?? true;

  bool get dailyReminderEnabled =>
      _prefs.getBool(_kDailyReminderEnabled) ?? true;

  bool get exchangeAlertsEnabled =>
      _prefs.getBool(_kExchangeAlertsEnabled) ?? true;

  Future<void> setNotificationPrefs({
    required bool enabled,
    required bool dailyReminder,
    required bool exchangeAlerts,
  }) async {
    await _prefs.setBool(_kNotificationsEnabled, enabled);
    await _prefs.setBool(_kDailyReminderEnabled, dailyReminder);
    await _prefs.setBool(_kExchangeAlertsEnabled, exchangeAlerts);
  }

  Future<void> eraseAllLocalData() async {
    await _prefs.remove(_kUserJson);
    await _prefs.remove(_kPrivateProfileJson);
    await _prefs.remove(_kFeedMetaJson);
    await _prefs.remove(_kFeedItemsJson);
    await _prefs.remove(_kLastSeenCycleId);
    await _prefs.remove(_kNotificationsEnabled);
    await _prefs.remove(_kDailyReminderEnabled);
    await _prefs.remove(_kExchangeAlertsEnabled);
  }
}
