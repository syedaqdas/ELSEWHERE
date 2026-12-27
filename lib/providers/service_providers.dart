import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/auth_repository.dart';
import '../repositories/feed_repository.dart';
import '../repositories/safety_repository.dart';
import '../repositories/user_repository.dart';
import '../services/firebase_bootstrap.dart';
import '../services/local_preferences_service.dart';
import '../services/server_time_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden.');
});

final appBootstrapProvider = Provider<AppBootstrapResult>((ref) {
  throw UnimplementedError('appBootstrapProvider must be overridden.');
});

final localPrefsServiceProvider = Provider<LocalPreferencesService>((ref) {
  return LocalPreferencesService(ref.watch(sharedPreferencesProvider));
});

final serverTimeServiceProvider = Provider<ServerTimeService>((ref) {
  return ServerTimeService(prefs: ref.watch(localPrefsServiceProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return const StandaloneAuthRepository();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final repo = LocalUserRepository(ref.watch(localPrefsServiceProvider));
  ref.onDispose(repo.dispose);
  return repo;
});

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  final repo = LocalFeedRepository(ref.watch(localPrefsServiceProvider));
  ref.onDispose(repo.dispose);
  return repo;
});

final safetyRepositoryProvider = Provider<SafetyRepository>((ref) {
  return LocalSafetyRepository(ref.watch(localPrefsServiceProvider));
});
