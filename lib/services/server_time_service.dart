import 'local_preferences_service.dart';

/// Device-local UTC clock provider for standalone offline mode.
/// Clearly reports `isSynced = false` because no online time authority is attached.
class ServerTimeService {
  ServerTimeService({required this.prefs});

  final LocalPreferencesService prefs;

  bool get isSynced => false;

  DateTime nowUtc() => DateTime.now().toUtc();

  Future<DateTime> syncWithServer(String? uid) async => nowUtc();
}
