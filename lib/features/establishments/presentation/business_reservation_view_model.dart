import 'package:flutter/foundation.dart';

import '../domain/business_reservation.dart';
import '../domain/business_reservation_repository.dart';

class BusinessReservationViewModel extends ChangeNotifier {
  BusinessReservationViewModel(this.repository);

  final BusinessReservationRepository repository;

  List<BusinessReservation> reservations = [];
  bool isLoading = false;
  bool canManage = false;
  bool isSaving = false;
  String? errorMessage;
  String? _establishmentId;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load(String id) async {
    if (_disposed || isLoading || isSaving) return;

    _establishmentId = id;
    isLoading = true;
    errorMessage = null;
    reservations = [];
    _notify();

    try {
      canManage = await repository.canManage(id);
      reservations = await repository.listReservations(id);
    } catch (_) {
      errorMessage = 'No se pudieron cargar las reservas.';
    } finally {
      isLoading = false;
      _notify();
    }
  }

  Future<bool> changeStatus(
    String id,
    BusinessReservation reservation,
    bool cancel,
  ) async {
    if (_disposed ||
        isLoading ||
        isSaving ||
        !canManage ||
        _establishmentId != id ||
        reservation.establishmentId != id ||
        !reservation.isConfirmed) {
      return false;
    }

    isSaving = true;
    errorMessage = null;
    _notify();

    try {
      await repository.changeReservation(id, reservation.id, cancel);

      try {
        reservations = await repository.listReservations(id);
      } catch (_) {
        errorMessage = 'Cambio registrado. Actualiza el listado.';
      }

      return true;
    } catch (_) {
      errorMessage = 'Operacion rechazada. Revisa permisos y estado.';
      return false;
    } finally {
      isSaving = false;
      _notify();
    }
  }

  Future<bool> deliver(
    String id,
    BusinessReservation reservation,
    String code,
  ) async {
    if (_disposed ||
        isLoading ||
        isSaving ||
        _establishmentId != id ||
        reservation.establishmentId != id ||
        !reservation.isConfirmed) {
      return false;
    }

    final valid = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );

    if (!valid.hasMatch(code.trim())) {
      errorMessage = 'Código de recogida inválido.';
      _notify();
      return false;
    }

    isSaving = true;
    errorMessage = null;
    _notify();

    try {
      await repository.confirmDelivery(id, reservation.id, code.trim());

      try {
        canManage = await repository.canManage(id);
        reservations = await repository.listReservations(id);
      } catch (_) {
        errorMessage = 'Entrega registrada. Actualiza el listado.';
      }

      return true;
    } catch (_) {
      errorMessage = 'Entrega rechazada. Revisa el código, estado y horario.';
      return false;
    } finally {
      isSaving = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
