/// Composition hook for real services added in later phases.
/// No backend is initialized or simulated in this phase.
class AppInitializer {
  const AppInitializer();
  Future<void> initialize() async {}
}
