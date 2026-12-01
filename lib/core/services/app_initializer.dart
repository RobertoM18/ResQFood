/// Initialization contract injected through Provider. Tests may use this empty
/// implementation; production main.dart always injects SupabaseInitializer.
class AppInitializer {
  const AppInitializer();
  Future<void> initialize() async {}
}
