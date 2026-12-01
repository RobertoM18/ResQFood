import 'dart:async';

enum FailureKind { network, validation, unexpected }

class AppFailure {
  const AppFailure(this.kind, this.message);
  final FailureKind kind;
  final String message;
  factory AppFailure.from(Object error) {
    if (error is AppException) return error.failure;
    if (error is TimeoutException) {
      return const AppFailure(
        FailureKind.network,
        'La conexión tardó demasiado. Inténtalo de nuevo.',
      );
    }
    return const AppFailure(
      FailureKind.unexpected,
      'No pudimos completar la acción. Inténtalo de nuevo.',
    );
  }
}

class AppException implements Exception {
  const AppException(this.failure);
  final AppFailure failure;
}
