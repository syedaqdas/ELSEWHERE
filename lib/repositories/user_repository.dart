import 'dart:async';

import 'package:uuid/uuid.dart';

import '../models/app_user.dart';
import '../models/feed_metadata.dart';
import '../models/private_profile.dart';
import '../services/local_preferences_service.dart';
import '../utilities/age_calculator.dart';
import '../utilities/validators.dart';

abstract class UserRepository {
  Future<AppUser?> fetchUser();
  Stream<AppUser?> watchUser();
  Future<PrivateProfile?> fetchPrivateProfile();

  Future<AppUser> createLocalProfile({
    required String username,
    required DateTime dateOfBirth,
    required List<String> interests,
    required List<String> contentPreferences,
    required DateTime nowUtc,
  });

  Future<void> syncAgeIfChanged({required DateTime nowUtc});

  Future<void> updateUsername(String username);

  Future<void> updateInterests({
    required List<String> interests,
    required List<String> contentPreferences,
  });

  Future<void> updateNotificationPreferences({
    required bool notificationsEnabled,
    required bool dailyReminderEnabled,
    required bool exchangeAlertsEnabled,
  });

  Future<void> updatePrivacyPauseMatching({required bool paused});

  Future<void> syncFeedSummary({
    required bool feedPublished,
    required int itemCount,
  });

  Future<void> clearLocalProfile();

  void dispose();
}

class LocalUserRepository implements UserRepository {
  LocalUserRepository(this._prefs) {
    _controller = StreamController<AppUser?>.broadcast(
      onListen: () => _controller.add(_readCurrent()),
    );
  }

  final LocalPreferencesService _prefs;
  static const _uuid = Uuid();
  late final StreamController<AppUser?> _controller;

  AppUser? _readCurrent() {
    final map = _prefs.userMap;
    if (map == null) return null;
    return AppUser.fromMap(map);
  }

  Future<void> _save(AppUser user) async {
    await _prefs.saveUserMap(user.toMap());
    if (!_controller.isClosed) _controller.add(user);
  }

  @override
  Future<AppUser?> fetchUser() async => _readCurrent();

  @override
  Stream<AppUser?> watchUser() async* {
    yield _readCurrent();
    yield* _controller.stream;
  }

  @override
  Future<PrivateProfile?> fetchPrivateProfile() async {
    final map = _prefs.privateProfileMap;
    if (map == null) return null;
    return PrivateProfile.fromMap(map);
  }

  @override
  Future<AppUser> createLocalProfile({
    required String username,
    required DateTime dateOfBirth,
    required List<String> interests,
    required List<String> contentPreferences,
    required DateTime nowUtc,
  }) async {
    final normalized = Validators.normalizeUsername(username);
    final usernameErr = Validators.username(normalized);
    if (usernameErr != null) {
      throw FormatException(usernameErr);
    }

    final age = AgeCalculator.calculateAge(
      dateOfBirth: dateOfBirth,
      referenceUtc: nowUtc,
    );
    if (age < AgeCalculator.minAdultAge) {
      throw StateError('ELSEWHERE is strictly for adults aged 18 and older.');
    }

    final localId = 'local_${_uuid.v4()}';
    final user = AppUser(
      uid: localId,
      username: normalized,
      age: age,
      interests: interests,
      contentPreferences: contentPreferences,
      onboardingComplete: true,
      feedPublished: false,
      publishedItemCount: 0,
      notificationsEnabled: true,
      dailyReminderEnabled: true,
      exchangeAlertsEnabled: true,
      privacyPauseMatching: false,
      recentPartnerIds: const [],
      totalExchanges: 0,
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

    final privateProfile = PrivateProfile(
      uid: localId,
      email: '',
      dateOfBirthIso: AgeCalculator.formatIsoDate(dateOfBirth),
      birthMonthDay: AgeCalculator.formatBirthMonthDay(dateOfBirth),
      adultConfirmed: true,
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

    final feedMeta = FeedMetadata(
      ownerUid: localId,
      ownerUsername: normalized,
      ownerAge: age,
      title: "$normalized's world",
      bio: '',
      moodTag: 'Curious',
      interests: interests,
      isPublished: false,
      itemCount: 0,
      updatedAt: nowUtc,
    );

    await _prefs.savePrivateProfileMap(privateProfile.toMap());
    await _prefs.saveFeedMetaMap(feedMeta.toMap());
    await _prefs.saveFeedItemsList(const []);
    await _save(user);
    return user;
  }

  @override
  Future<void> syncAgeIfChanged({required DateTime nowUtc}) async {
    final user = _readCurrent();
    final privateProfile = await fetchPrivateProfile();
    if (user == null || privateProfile == null) return;
    final dob = AgeCalculator.parseIsoDate(privateProfile.dateOfBirthIso);
    if (dob == null) return;
    final latestAge = AgeCalculator.calculateAge(
      dateOfBirth: dob,
      referenceUtc: nowUtc,
    );
    if (latestAge != user.age && latestAge >= AgeCalculator.minAdultAge) {
      await _save(user.copyWith(age: latestAge, updatedAt: nowUtc));
      final metaMap = _prefs.feedMetaMap;
      if (metaMap != null) {
        final meta = FeedMetadata.fromMap(metaMap);
        await _prefs.saveFeedMetaMap(
          meta.copyWith(ownerAge: latestAge, updatedAt: nowUtc).toMap(),
        );
      }
    }
  }

  @override
  Future<void> updateUsername(String username) async {
    final user = _readCurrent();
    if (user == null) return;
    final normalized = Validators.normalizeUsername(username);
    final err = Validators.username(normalized);
    if (err != null) throw FormatException(err);
    final now = DateTime.now().toUtc();
    await _save(user.copyWith(username: normalized, updatedAt: now));
  }

  @override
  Future<void> updateInterests({
    required List<String> interests,
    required List<String> contentPreferences,
  }) async {
    final user = _readCurrent();
    if (user == null) return;
    final now = DateTime.now().toUtc();
    await _save(
      user.copyWith(
        interests: interests,
        contentPreferences: contentPreferences,
        updatedAt: now,
      ),
    );
  }

  @override
  Future<void> updateNotificationPreferences({
    required bool notificationsEnabled,
    required bool dailyReminderEnabled,
    required bool exchangeAlertsEnabled,
  }) async {
    final user = _readCurrent();
    if (user == null) return;
    await _prefs.setNotificationPrefs(
      enabled: notificationsEnabled,
      dailyReminder: dailyReminderEnabled,
      exchangeAlerts: exchangeAlertsEnabled,
    );
    await _save(
      user.copyWith(
        notificationsEnabled: notificationsEnabled,
        dailyReminderEnabled: dailyReminderEnabled,
        exchangeAlertsEnabled: exchangeAlertsEnabled,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  Future<void> updatePrivacyPauseMatching({required bool paused}) async {
    final user = _readCurrent();
    if (user == null) return;
    await _save(
      user.copyWith(
        privacyPauseMatching: paused,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  Future<void> syncFeedSummary({
    required bool feedPublished,
    required int itemCount,
  }) async {
    final user = _readCurrent();
    if (user == null) return;
    await _save(
      user.copyWith(
        feedPublished: feedPublished,
        publishedItemCount: itemCount,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  Future<void> clearLocalProfile() async {
    await _prefs.eraseAllLocalData();
    if (!_controller.isClosed) _controller.add(null);
  }

  @override
  void dispose() {
    _controller.close();
  }
}
