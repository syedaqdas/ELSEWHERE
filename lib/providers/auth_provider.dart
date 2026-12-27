import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../models/private_profile.dart';
import '../utilities/error_mapper.dart';
import 'service_providers.dart';

final appUserStreamProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(userRepositoryProvider).watchUser();
});

final privateProfileProvider = FutureProvider<PrivateProfile?>((ref) async {
  return ref.watch(userRepositoryProvider).fetchPrivateProfile();
});

class ProfileActionState {
  const ProfileActionState({this.isLoading = false, this.error});

  final bool isLoading;
  final String? error;
}

class LocalProfileController extends StateNotifier<ProfileActionState> {
  LocalProfileController(this._ref) : super(const ProfileActionState());

  final Ref _ref;

  void clearError() => state = const ProfileActionState();

  Future<bool> completeLocalSetup({
    required String username,
    required DateTime dateOfBirth,
    required List<String> interests,
    required List<String> contentPreferences,
  }) async {
    state = const ProfileActionState(isLoading: true);
    try {
      final nowUtc = _ref.read(serverTimeServiceProvider).nowUtc();
      await _ref
          .read(userRepositoryProvider)
          .createLocalProfile(
            username: username,
            dateOfBirth: dateOfBirth,
            interests: interests,
            contentPreferences: contentPreferences,
            nowUtc: nowUtc,
          );
      _ref.read(feedRepositoryProvider).refreshFromStorage();
      state = const ProfileActionState();
      return true;
    } catch (e) {
      state = ProfileActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }

  Future<bool> updateUsername(String newUsername) async {
    state = const ProfileActionState(isLoading: true);
    try {
      await _ref.read(userRepositoryProvider).updateUsername(newUsername);
      final user = await _ref.read(userRepositoryProvider).fetchUser();
      final meta = await _ref.read(feedRepositoryProvider).fetchFeedMetadata();
      if (user != null && meta != null) {
        await _ref
            .read(feedRepositoryProvider)
            .updateFeedMetadata(
              title: meta.title,
              bio: meta.bio,
              moodTag: meta.moodTag,
              regionHint: meta.regionHint,
              ownerUsername: user.username,
            );
      }
      state = const ProfileActionState();
      return true;
    } catch (e) {
      state = ProfileActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }

  Future<bool> updateInterests({
    required List<String> interests,
    required List<String> contentPreferences,
  }) async {
    state = const ProfileActionState(isLoading: true);
    try {
      await _ref
          .read(userRepositoryProvider)
          .updateInterests(
            interests: interests,
            contentPreferences: contentPreferences,
          );
      final meta = await _ref.read(feedRepositoryProvider).fetchFeedMetadata();
      if (meta != null) {
        await _ref
            .read(feedRepositoryProvider)
            .updateFeedMetadata(
              title: meta.title,
              bio: meta.bio,
              moodTag: meta.moodTag,
              regionHint: meta.regionHint,
              interests: interests,
            );
      }
      state = const ProfileActionState();
      return true;
    } catch (e) {
      state = ProfileActionState(error: ErrorMapper.messageFor(e));
      return false;
    }
  }

  Future<void> eraseAllLocalData() async {
    await _ref.read(userRepositoryProvider).clearLocalProfile();
    _ref.read(feedRepositoryProvider).refreshFromStorage();
    state = const ProfileActionState();
  }
}

final localProfileControllerProvider =
    StateNotifierProvider<LocalProfileController, ProfileActionState>((ref) {
      return LocalProfileController(ref);
    });
