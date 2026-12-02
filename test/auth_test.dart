import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:resqfood/features/auth/data/auth_data_source.dart';
import 'package:resqfood/features/auth/data/supabase_auth_repository.dart';
import 'package:resqfood/features/auth/domain/auth_repository.dart';
import 'package:resqfood/features/auth/presentation/auth_view_model.dart';
import 'package:resqfood/core/errors/app_failure.dart';
import 'package:resqfood/app/router/app_router.dart';

class FakeAuthSource implements AuthDataSource {
  final events = StreamController<SessionEvent>.broadcast(sync: true);
  Map<String, dynamic>? row;
  Object? error;
  Completer<Map<String, dynamic>?>? pending;
  int signInCount = 0;
  String? receivedPassword;
  String? receivedName;
  String? receivedPhone;
  bool confirmed = false;
  @override
  Stream<SessionEvent> get changes => events.stream;
  @override
  Future<void> initialize() async {}
  @override
  Future<Map<String, dynamic>?> currentProfile() async =>
      pending != null ? pending!.future : row;
  @override
  Future<void> signIn(String email, String password) async {
    signInCount++;
    receivedPassword = password;
    if (error != null) throw error!;
    row = profileRow();
    events.add(SessionEvent.changed);
  }

  @override
  Future<bool> register(String email, String password, String name) async {
    receivedName = name;
    receivedPassword = password;
    if (confirmed) {
      row = profileRow();
      events.add(SessionEvent.changed);
    }
    return confirmed;
  }

  @override
  Future<void> resendConfirmation(String email) async {
    if (error != null) throw error!;
  }

  @override
  Future<void> requestPasswordReset(String email) async {}
  @override
  Future<void> updatePassword(String password) async {
    receivedPassword = password;
  }

  @override
  Future<void> updateProfile(String name, String? phone) async {
    receivedName = name;
    receivedPhone = phone;
  }

  @override
  Future<void> signOut() async {
    row = null;
    events.add(SessionEvent.signedOut);
    if (error != null) throw error!;
  }

  @override
  Future<void> dispose() async {
    await events.close();
  }
}

Map<String, dynamic> profileRow({
  String role = 'consumer',
  String status = 'active',
  bool member = false,
}) => {
  'id': 'test-user',
  'email': 'test@example.com',
  'full_name': 'Usuario de prueba',
  'phone': null,
  'status': status,
  'roles': [
    {'role': role},
  ],
  'memberships': member
      ? [
          {'role': 'manager'},
        ]
      : [],
  'user_metadata': {'role': 'admin'},
};
void main() {
  test('Repositorio usa roles del servidor e ignora metadata; limpia campos editables', () async {
    final source = FakeAuthSource()..row = profileRow();
    final repo = SupabaseAuthRepository(source);
    expect((await repo.currentProfile())!.initialRoute, '/discover');
    await repo.updateProfile(' Nombre ', ' ');
    expect(source.receivedName, 'Nombre');
    expect(source.receivedPhone, isNull);
    await repo.dispose();
  });
  test(
    'Repositorio rechaza suspendidos y no filtra errores privados',
    () async {
      final source = FakeAuthSource()..row = profileRow(status: 'suspended');
      final repo = SupabaseAuthRepository(source);
      await expectLater(repo.currentProfile(), throwsA(isA<AppException>()));
      source.error = const AuthException(
        'SECRET internal message',
        code: 'invalid_credentials',
      );
      try {
        await repo.signIn('a@b.com', 'bad');
        fail('must reject');
      } on AppException catch (e) {
        expect(e.failure.message, contains('correo o la contraseña'));
        expect(e.failure.message, isNot(contains('SECRET')));
      }
      await repo.dispose();
    },
  );
  test('No se normaliza ni recorta la contraseña', () async {
    final source = FakeAuthSource();
    final repo = SupabaseAuthRepository(source);
    await repo.signIn(' a@b.com ', ' spaced password ');
    expect(source.receivedPassword, ' spaced password ');
    await repo.dispose();
  });
  test('Restauración valida sesión antes de conceder rutas privadas', () async {
    final source = FakeAuthSource()..pending = Completer();
    final vm = AuthViewModel(SupabaseAuthRepository(source));
    final work = vm.initialize();
    await Future<void>.delayed(Duration.zero);
    expect(vm.status, AuthStatus.checking);
    expect(authRedirect(vm, '/discover'), '/session');
    source.pending!.complete(profileRow());
    await work;
    expect(vm.status, AuthStatus.authenticated);
    expect(authRedirect(vm, '/account/admin'), '/discover');
    vm.dispose();
  });
  test(
    'Respuesta antigua nunca restaura perfil después de signedOut',
    () async {
      final source = FakeAuthSource();
      final vm = AuthViewModel(SupabaseAuthRepository(source));
      await vm.initialize();
      source.pending = Completer();
      final work = vm.refresh();
      source.events.add(SessionEvent.signedOut);
      source.pending!.complete(profileRow(role: 'admin'));
      await work;
      expect(vm.profile, isNull);
      expect(vm.status, AuthStatus.signedOut);
      vm.dispose();
    },
  );
  test(
    'Registro pendiente de correo no inicia sesión ni guarda contraseña',
    () async {
      final source = FakeAuthSource();
      final vm = AuthViewModel(SupabaseAuthRepository(source));
      await vm.initialize();
      expect(
        await vm.register('user@example.com', 'long password123', 'Prueba'),
        isTrue,
      );
      expect(vm.confirmationEmail, 'user@example.com');
      expect(vm.profile, isNull);
      expect(vm.status, AuthStatus.signedOut);
      vm.dispose();
    },
  );
  test('Recuperación lleva solo a contraseña, luego limpia sesión', () async {
    final source = FakeAuthSource();
    final vm = AuthViewModel(SupabaseAuthRepository(source));
    await vm.initialize();
    source.row = profileRow();
    source.events.add(SessionEvent.recovery);
    await Future<void>.delayed(Duration.zero);
    expect(vm.status, AuthStatus.recovery);
    expect(authRedirect(vm, '/discover'), '/reset-password');
    expect(await vm.changePassword('new password123'), isTrue);
    expect(vm.status, AuthStatus.signedOut);
    expect(vm.profile, isNull);
    vm.dispose();
  });
  test('Roles y membresías autorizados definen acceso inicial', () async {
    final source = FakeAuthSource()..row = profileRow(role: 'admin');
    final vm = AuthViewModel(SupabaseAuthRepository(source));
    await vm.initialize();
    expect(authRedirect(vm, '/login'), '/account/admin');
    source.row = profileRow(member: true);
    await vm.refresh();
    expect(authRedirect(vm, '/login'), '/account/business');
    await vm.signOut();
    expect(authRedirect(vm, '/account/business'), '/login');
    vm.dispose();
  });
  test('Error al revocar no conserva datos privados y dispose tolera trabajo pendiente', () async {
    final source = FakeAuthSource()..row = profileRow();
    final vm = AuthViewModel(SupabaseAuthRepository(source));
    await vm.initialize();
    source.error = Exception('private');
    await vm.signOut();
    expect(vm.profile, isNull);
    expect(vm.failure, isNotNull);
    source.pending = Completer();
    final work = vm.refresh();
    vm.dispose();
    source.pending!.complete(profileRow());
    await work;
  });
}
