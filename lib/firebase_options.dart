/// Standalone offline release configuration.
/// No cloud backend or Firebase credentials are bundled in this production build.
class AppBackendConfig {
  static const bool onlineBackendEnabled = false;
  static const String editionLabel = 'Standalone Local Edition';
}
