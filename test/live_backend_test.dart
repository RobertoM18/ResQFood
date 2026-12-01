import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:resqfood/core/config/backend_config.dart';
import 'package:resqfood/core/services/supabase_initializer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'SDK oficial inicializa y verifica el backend real con clave pública',
    () async {
      // Opt-in only: never run against a target inferred from a missing config.
      final config = BackendConfig.fromEnvironment();
      config.validate();
      expect(config.environment, 'development');
      FlutterSecureStorage.setMockInitialValues({});
      final previous = HttpOverrides.current;
      HttpOverrides.global = null;
      try {
        final initializer = SupabaseInitializer(config);
        await initializer.initialize();
        expect(
          await initializer.client.rpc('backend_health'),
          'resqfood-mvp-v1',
        );
        expect(initializer.client.auth.currentSession, isNull);
        await expectLater(
          initializer.client.from('user_roles').insert({
            'user_id': '00000000-0000-4000-8000-000000000001',
            'role': 'admin',
          }),
          throwsA(isA<PostgrestException>()),
        );
        await Supabase.instance.dispose();
      } finally {
        HttpOverrides.global = previous;
      }
    },
    skip: !const bool.fromEnvironment('RUN_LIVE_BACKEND_TEST'),
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
