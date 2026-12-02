import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/auth_repository.dart';
import 'auth_data_source.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this.source);
  final AuthDataSource source;
  @override
  Stream<SessionEvent> get changes => source.changes.transform(
    StreamTransformer.fromHandlers(
      handleError: (error, stack, sink) => sink.addError(_safe(error), stack),
    ),
  );
  static AppException _safe(Object error) {
    if (error is AppException) return error;
    if (error is AuthException) {
      final message = switch (error.code) {
        'invalid_credentials' => 'El correo o la contraseña no son correctos.',
        'email_not_confirmed' => 'Confirma tu correo antes de iniciar sesión.',
        'weak_password' => 'Elige una contraseña más segura.',
        'same_password' =>
          'La nueva contraseña debe ser diferente de la anterior.',
        'over_email_send_rate_limit' || 'over_request_rate_limit' => 'Has realizado varios intentos. Espera unos minutos y vuelve a intentarlo.',
        'otp_expired' || 'flow_state_expired' || 'flow_state_not_found' =>
          'El enlace venció o ya fue usado. Solicita uno nuevo.',
        'session_not_found' ||
        'refresh_token_not_found' ||
        'refresh_token_already_used' ||
        'bad_jwt' => 'La sesión venció. Vuelve a iniciar sesión.',
        'email_address_not_authorized' => 'El servicio de correo todavía no permite enviar a esta dirección. Contacta al responsable de ResQFood.',
        _ => 'No se pudo completar la autenticación. Revisa los datos e inténtalo de nuevo.',
      };
      return AppException(AppFailure(FailureKind.validation, message));
    }
    if (error is TimeoutException) return AppException(AppFailure.from(error));
    return const AppException(
      AppFailure(
        FailureKind.network,
        'No pudimos conectar con el servicio. Comprueba tu conexión y vuelve a intentarlo.',
      ),
    );
  }

  Future<T> _guard<T>(Future<T> Function() work) async {
    try {
      return await work();
    } catch (error) {
      throw _safe(error);
    }
  }

  @override
  Future<void> initialize() => _guard(source.initialize);
  @override
  Future<AuthProfile?> currentProfile() => _guard(() async {
    final row = await source.currentProfile();
    if (row == null) return null;
    if (row['status'] != 'active') {
      throw const AppException(
        AppFailure(
          FailureKind.validation,
          'Tu cuenta no está habilitada. Contacta al responsable de ResQFood.',
        ),
      );
    }
    return AuthProfile(
      id: row['id'] as String,
      email: row['email'] as String,
      name: row['full_name'] as String,
      phone: row['phone'] as String?,
      roles: Set.unmodifiable(
        (row['roles'] as List)
            .map((r) => r['role'] as String)
            .where((r) => const {'consumer', 'admin'}.contains(r)),
      ),
      memberRoles: Set.unmodifiable(
        (row['memberships'] as List)
            .map((r) => r['role'] as String)
            .where((r) => const {'owner', 'manager', 'staff'}.contains(r)),
      ),
    );
  });
  @override
  Future<bool> register(String email, String password, String name) =>
      _guard(() => source.register(email.trim(), password, name.trim()));
  @override
  Future<void> signIn(String email, String password) =>
      _guard(() => source.signIn(email.trim(), password));
  @override
  Future<void> resendConfirmation(String email) =>
      _guard(() => source.resendConfirmation(email.trim()));
  @override
  Future<void> requestPasswordReset(String email) =>
      _guard(() => source.requestPasswordReset(email.trim()));
  @override
  Future<void> updatePassword(String password) =>
      _guard(() => source.updatePassword(password));
  @override
  Future<void> updateProfile(String name, String? phone) => _guard(
    () => source.updateProfile(
      name.trim(),
      phone == null || phone.trim().isEmpty ? null : phone.trim(),
    ),
  );
  @override
  Future<void> signOut() => _guard(source.signOut);
  @override
  Future<void> dispose() => source.dispose();
}
