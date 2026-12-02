import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:resqfood/core/config/backend_config.dart';
import 'package:resqfood/core/services/supabase_initializer.dart';
import 'package:resqfood/core/security/session_storage.dart';
import 'package:resqfood/features/auth/data/auth_data_source.dart';
import 'package:resqfood/features/auth/data/supabase_auth_repository.dart';
import 'package:resqfood/core/errors/app_failure.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Auth real: credenciales, RLS, perfil, restauración SDK y logout',
    () async {
      final config = BackendConfig.fromEnvironment();
      config.validate();
      expect(config.environment, 'development');
      final email = Platform.environment['RESQFOOD_QA_EMAIL']!;
      final password = Platform.environment['RESQFOOD_QA_PASSWORD']!;
      expect(email.endsWith('@example.invalid'), isTrue);
      FlutterSecureStorage.setMockInitialValues({});
      final previous = HttpOverrides.current;
      HttpOverrides.global = null;
      SupabaseClient? restarted;
      var step = 'initialize';
      try {
        final init = SupabaseInitializer(config);
        await init.initialize();
        final source = SupabaseAuthDataSource(
          init.client,
          init.sessionStorage,
          redirectUrl: 'ec.edu.resqfood://auth-callback',
        );
        final repo = SupabaseAuthRepository(source);
        await expectLater(
          repo.signIn(email, 'incorrect-password'),
          throwsA(isA<AppException>()),
        );
        step = 'login';
        await repo.signIn(email, password);
        step = 'profile';
        final profile = await repo.currentProfile();
        expect(profile, isNotNull);
        expect(profile!.roles, {'consumer'});
        expect(profile.memberRoles, isEmpty);
        await expectLater(
          init.client.from('user_roles').insert({
            'user_id': profile.id,
            'role': 'admin',
          }),
          throwsA(isA<PostgrestException>()),
        );
        step = 'update-profile';
        await repo.updateProfile('QA editado', null);
        expect((await repo.currentProfile())!.name, 'QA editado');
        // SDK persists via its asynchronous listener. Read through the serialized adapter.
        await Future<void>.delayed(const Duration(milliseconds: 100));
        final persisted = await init.sessionStorage.accessToken();
        expect(persisted, isNotNull);
        await repo.dispose();
        await Supabase.instance.dispose();
        restarted = SupabaseClient(
          config.url,
          config.publishableKey,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        step = 'restore';
        await restarted.auth.recoverSession(persisted!);
        final restoredStore = SupabaseSessionStorage(
          const SecureSessionStore(FlutterSecureStorage()),
          init.sessionStorage.key,
        );
        final restoredRepo = SupabaseAuthRepository(
          SupabaseAuthDataSource(
            restarted,
            restoredStore,
            redirectUrl: 'ec.edu.resqfood://auth-callback',
          ),
        );
        expect((await restoredRepo.currentProfile())!.id, profile.id);
        step = 'logout';
        await restoredRepo.signOut();
        expect(restarted.auth.currentSession, isNull);
        expect(await restoredStore.accessToken(), isNull);
        expect(await restoredRepo.currentProfile(), isNull);
        await restoredRepo.dispose();
      } on AppException catch (error) {
        fail('$step: ${error.failure.message}');
      } finally {
        await restarted?.dispose();
        HttpOverrides.global = previous;
      }
    },
    skip: !const bool.fromEnvironment('RUN_LIVE_AUTH_TEST'),
    timeout: const Timeout(Duration(seconds: 90)),
  );
}
