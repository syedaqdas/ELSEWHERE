/// Standalone build does not implement cloud or fake authentication.
/// Local workspace identity is managed by [UserRepository].
abstract class AuthRepository {
  bool get supportsRemoteAuth;
}

class StandaloneAuthRepository implements AuthRepository {
  const StandaloneAuthRepository();

  @override
  bool get supportsRemoteAuth => false;
}
