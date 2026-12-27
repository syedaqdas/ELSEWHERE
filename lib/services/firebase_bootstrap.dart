/// Runtime mode metadata for the standalone offline build.
enum AppRuntimeMode { standaloneOffline }

class AppBootstrapResult {
  const AppBootstrapResult({required this.mode});

  final AppRuntimeMode mode;

  bool get isStandalone => mode == AppRuntimeMode.standaloneOffline;
}

abstract final class AppBootstrap {
  static AppBootstrapResult initialize() {
    return const AppBootstrapResult(mode: AppRuntimeMode.standaloneOffline);
  }
}
