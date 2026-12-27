import '../services/local_preferences_service.dart';

/// Local-only data lifecycle controls for standalone mode.
/// Remote reporting/blocking requires a future online backend.
abstract class SafetyRepository {
  Future<void> eraseAllLocalData();
}

class LocalSafetyRepository implements SafetyRepository {
  const LocalSafetyRepository(this._prefs);

  final LocalPreferencesService _prefs;

  @override
  Future<void> eraseAllLocalData() => _prefs.eraseAllLocalData();
}
