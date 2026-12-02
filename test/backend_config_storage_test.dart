import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:resqfood/core/config/backend_config.dart';
import 'package:resqfood/core/errors/app_failure.dart';
import 'package:resqfood/core/security/session_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Configuración solo acepta HTTPS y clave pública moderna', () {
    const good = BackendConfig(
      url: 'https://example.supabase.co',
      publishableKey: 'sb_publishable_test',
      environment: 'development',
    );
    expect(good.validate, returnsNormally);
    for (final key in ['', 'sb_secret_test', 'eyJserviceRole']) {
      expect(
        () => BackendConfig(
          url: good.url,
          publishableKey: key,
          environment: 'development',
        ).validate(),
        throwsA(isA<AppException>()),
      );
    }
    for (final url in [
      'http://example.com',
      'https://user:pass@example.com',
      'https://example.com?token=x',
      '',
    ]) {
      expect(
        () => BackendConfig(
          url: url,
          publishableKey: good.publishableKey,
          environment: 'development',
        ).validate(),
        throwsA(isA<AppException>()),
      );
    }
  });

  test(
    'Sesión segura restaura y elimina mediante un adaptador nuevo',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const store = SecureSessionStore(FlutterSecureStorage());
      final first = SupabaseSessionStorage(store, 'qa.session');
      await first.initialize();
      expect(await first.hasAccessToken(), isFalse);
      await first.persistSession('synthetic-session');
      final restored = SupabaseSessionStorage(store, 'qa.session');
      expect(await restored.accessToken(), 'synthetic-session');
      await restored.removePersistedSession();
      expect(await first.hasAccessToken(), isFalse);
    },
  );

  test('PKCE separado de sesión y proyectos', () async {
    final store = MemorySessionStore();
    final session = SupabaseSessionStorage(store, 'project-a.session');
    final pkce = SupabasePkceStorage(store, 'project-a.pkce');
    final other = SupabasePkceStorage(store, 'project-b.pkce');
    await session.persistSession('synthetic-session');
    await pkce.setItem(key: 'verifier', value: 'synthetic-verifier');
    expect(await other.getItem(key: 'verifier'), isNull);
    await pkce.removeItem(key: 'verifier');
    expect(await pkce.getItem(key: 'verifier'), isNull);
    expect(await session.accessToken(), 'synthetic-session');
  });

  test('Almacenamiento web no persiste entre instancias', () async {
    final first = SupabaseSessionStorage(MemorySessionStore(), 'qa');
    await first.persistSession('synthetic-session');
    final restarted = SupabaseSessionStorage(MemorySessionStore(), 'qa');
    expect(await restarted.hasAccessToken(), isFalse);
  });
}
