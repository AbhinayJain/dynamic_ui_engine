/// Optional adapter for reading and updating application state by key.
/// The core engine does not depend on any state-management library;
/// when provided, the engine may use this to read/update state for bindings.
abstract class StateAdapter {
  /// Get a value by key (e.g. "user", "user.name" for nested).
  /// Returns null if the key is not present.
  dynamic get(String key);

  /// Update state for the given key with the provided value.
  /// The app decides how to persist (e.g. GetX, Bloc, Riverpod).
  void update(String key, dynamic value);
}
