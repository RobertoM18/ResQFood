import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class SessionStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// Browser policy: memory only, no localStorage or experimental WebCrypto.
class MemorySessionStore implements SessionStore {
  final _values = <String, String>{};
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

class SecureSessionStore implements SessionStore {
  const SecureSessionStore(this.storage);
  final FlutterSecureStorage storage;
  @override
  Future<String?> read(String key) => storage.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      storage.write(key: key, value: value);
  @override
  Future<void> remove(String key) => storage.delete(key: key);
}

class SupabaseSessionStorage extends LocalStorage {
  SupabaseSessionStorage(this.store, this.key);
  final SessionStore store;
  final String key;
  Future<void> _pending = Future<void>.value();
  Future<void> _enqueue(Future<void> Function() action) {
    final next = _pending.then((_) => action());
    _pending = next.catchError((Object _) {});
    return next;
  }

  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;
  @override
  Future<String?> accessToken() async {
    await _pending;
    return store.read(key);
  }

  @override
  Future<void> persistSession(String persistSessionString) =>
      _enqueue(() => store.write(key, persistSessionString));
  @override
  Future<void> removePersistedSession() => _enqueue(() => store.remove(key));
}

class SupabasePkceStorage extends GotrueAsyncStorage {
  SupabasePkceStorage(this.store, this.prefix);
  final SessionStore store;
  final String prefix;
  @override
  Future<String?> getItem({required String key}) => store.read('$prefix.$key');
  @override
  Future<void> setItem({required String key, required String value}) =>
      store.write('$prefix.$key', value);
  @override
  Future<void> removeItem({required String key}) =>
      store.remove('$prefix.$key');
}
