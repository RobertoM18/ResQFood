import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/auth_repository.dart';

enum AuthStatus { checking, signedOut, authenticated, recovery, failure }

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.repository);
  final AuthRepository repository;
  AuthStatus status = AuthStatus.checking;
  AuthProfile? profile;
  AppFailure? failure;
  String? message;
  String? confirmationEmail;
  bool busy = false;
  bool _disposed = false;
  bool _recovery = false;
  int _revision = 0;
  StreamSubscription<SessionEvent>? _subscription;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> initialize() async {
    _subscription ??= repository.changes.listen(
      _onEvent,
      onError: (Object error) {
        _revision++;
        profile = null;
        failure = AppFailure.from(error);
        status = AuthStatus.failure;
        _notify();
      },
    );
    await _action(() async {
      await repository.initialize();
    }, refresh: true);
  }

  void _onEvent(SessionEvent event) {
    if (_disposed) return;
    if (event == SessionEvent.signedOut) {
      _revision++;
      profile = null;
      _recovery = false;
      confirmationEmail = null;
      message = null;
      failure = null;
      status = AuthStatus.signedOut;
      _notify();
    } else {
      if (event == SessionEvent.recovery) _recovery = true;
      if (!busy) unawaited(refresh());
    }
  }

  Future<void> refresh({bool silent = false}) async {
    final revision = ++_revision;
    if (!silent || profile == null || status != AuthStatus.authenticated) {
      profile = null;
      status = AuthStatus.checking;
      failure = null;
      _notify();
    }
    try {
      final result = await repository.currentProfile();
      if (_disposed || revision != _revision) return;
      profile = result;
      status = result == null
          ? AuthStatus.signedOut
          : _recovery
          ? AuthStatus.recovery
          : AuthStatus.authenticated;
    } catch (error) {
      if (_disposed || revision != _revision) return;
      failure = AppFailure.from(error);
      status = AuthStatus.failure;
    }
    _notify();
  }

  Future<bool> _action(
    Future<void> Function() work, {
    bool refresh = false,
  }) async {
    if (_disposed || busy) return false;
    busy = true;
    failure = null;
    message = null;
    _notify();
    var success = false;
    try {
      await work();
      if (!_disposed) {
        if (refresh) await this.refresh();
        success = status != AuthStatus.failure;
      }
    } catch (error) {
      if (!_disposed) {
        failure = AppFailure.from(error);
        if (status == AuthStatus.checking) status = AuthStatus.failure;
      }
    } finally {
      busy = false;
      _notify();
    }
    return success;
  }

  Future<bool> signIn(String email, String password) => _action(() async {
    _recovery = false;
    confirmationEmail = null;
    await repository.signIn(email, password);
  }, refresh: true);
  Future<bool> register(String email, String password, String name) =>
      _action(() async {
        final signedIn = await repository.register(email, password, name);
        confirmationEmail = signedIn ? null : email.trim();
      }, refresh: true);
  Future<bool> resend(String email) => _action(() async {
    await repository.resendConfirmation(email);
    message = 'Si el registro está pendiente, recibirás un nuevo enlace. Revisa también la carpeta de spam.';
  });
  Future<bool> recover(String email) => _action(() async {
    await repository.requestPasswordReset(email);
    message = 'Si existe una cuenta con ese correo, recibirás un enlace para cambiar la contraseña.';
  });
  Future<bool> changePassword(String password) => _action(() async {
    if (status != AuthStatus.recovery) {
      throw const AppException(
        AppFailure(
          FailureKind.validation,
          'Solicita un nuevo enlace de recuperación.',
        ),
      );
    }
    await repository.updatePassword(password);
    await repository.signOut();
    message = 'Contraseña actualizada. Inicia sesión con tu nueva contraseña.';
  });
  Future<bool> saveProfile(String name, String? phone) => _action(() async {
    await repository.updateProfile(name, phone);
    message = 'Perfil actualizado.';
  }, refresh: true);
  Future<bool> signOut() => _action(() async {
    // Hide and clear all user-scoped presentation state before network work.
    _revision++;
    profile = null;
    confirmationEmail = null;
    _recovery = false;
    status = AuthStatus.signedOut;
    _notify();
    await repository.signOut();
  });
  void clearFeedback() {
    failure = null;
    message = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    unawaited(_subscription?.cancel());
    unawaited(repository.dispose());
    super.dispose();
  }
}
