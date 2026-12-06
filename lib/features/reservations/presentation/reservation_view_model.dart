import '../../../core/services/notification_service.dart';

import 'package:flutter/foundation.dart';

import '../../../core/errors/app_failure.dart';
import '../../catalog/domain/catalog.dart';
import '../domain/reservation.dart';

/// One pending intent per signed-in user, retained across navigation in memory.
/// Ambiguous failures never generate a new key or allow changing the payload.
class ReservationViewModel extends ChangeNotifier {
  ReservationViewModel(
    this.repository,
    this.catalog, {
    PrepareReservation? prepare,
  }) : prepare = prepare ?? PrepareReservation();
  final ReservationRepository repository;
  final CatalogRepository catalog;
  final PrepareReservation prepare;
  AvailableOffer? offer;
  ReservationIntent? intent;
  String? reservationId, _user;
  int quantity = 1;
  bool acknowledged = false,
      reviewing = false,
      busy = false,
      loading = false,
      uncertain = false;
  AppFailure? failure;
  final Map<String, String> codes = {};
  bool _disposed = false;
  int _revision = 0;
  int get sessionRevision => _revision;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void bindUser(String? id) {
    if (_user == id) return;
    _user = id;
    _revision++;
    offer = null;
    intent = null;
    reservationId = null;
    quantity = 1;
    acknowledged = false;
    reviewing = false;
    busy = false;
    loading = false;
    uncertain = false;
    failure = null;
    codes.clear();
    _notify();
  }

  Future<void> loadOffer(String id) async {
    if (_disposed || busy || (intent != null && reservationId == null)) return;
    final revision = ++_revision;
    offer = null;
    intent = null;
    reservationId = null;
    quantity = 1;
    acknowledged = false;
    reviewing = false;
    failure = null;
    uncertain = false;
    loading = true;
    _notify();
    try {
      final result = await catalog.offer(id);
      if (_disposed || revision != _revision) return;
      offer = result;
    } catch (error) {
      if (!_disposed && revision == _revision) failure = AppFailure.from(error);
    }
    if (!_disposed && revision == _revision) {
      loading = false;
      _notify();
    }
  }

  void setQuantity(int value) {
    if (busy || uncertain) return;
    quantity = value;
    reviewing = false;
    intent = null;
    failure = null;
    _notify();
  }

  void acknowledge(bool value) {
    if (busy || uncertain) return;
    acknowledged = value;
    reviewing = false;
    intent = null;
    failure = null;
    _notify();
  }

  void review() {
    if (offer == null || busy || uncertain) return;
    if (!acknowledged ||
        quantity < 1 ||
        quantity > 99999 ||
        quantity > offer!.offer.quantity) {
      failure = const AppFailure(
        FailureKind.validation,
        'Revisa la cantidad, los alérgenos y la conservación.',
      );
    } else {
      failure = null;
      reviewing = true;
    }
    _notify();
  }

  void edit() {
    if (busy || uncertain) return;
    reviewing = false;
    intent = null;
    failure = null;
    _notify();
  }

  Future<String?> submit() async {
    if (_disposed || busy || _user == null || offer == null || !reviewing) {
      return null;
    }
    if (reservationId != null) return reservationId;
    final revision = _revision;
    try {
      intent ??= prepare(offer!, quantity, acknowledged);
    } on FormatException catch (e) {
      failure = AppFailure(FailureKind.validation, e.message);
      _notify();
      return null;
    }
    busy = true;
    failure = null;
    _notify();
    try {
      final id = await repository.create(intent!);
      if (_disposed || revision != _revision) return null;
      reservationId = id;
      try {
        await NotificationService.instance.scheduleReminder(
          reservationId: id,
          pickupStart: offer!.offer.pickupStart,
        );
      } catch (_) {
        debugPrint('No se pudo programar el recordatorio.');
      }

      // The detail explicitly issues a fresh code; an older retry may follow a rotation.
      uncertain = false;
      return id;
    } catch (error) {
      if (!_disposed && revision == _revision) {
        failure = AppFailure.from(error);
        uncertain = failure!.kind != FailureKind.validation;
      }
      return null;
    } finally {
      if (!_disposed && revision == _revision) {
        busy = false;
        _notify();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    codes.clear();
    super.dispose();
  }
}

class ReservationDetailViewModel extends ChangeNotifier {
  ReservationDetailViewModel(this.repository, this.id, this.session);
  final ReservationRepository repository;
  final String id;
  final ReservationViewModel session;
  Reservation? data;
  AppFailure? failure;
  bool loading = true, busy = false;
  String? _pendingCode;
  bool _disposed = false;
  int _revision = 0;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    if (_disposed || busy) return;
    final revision = ++_revision;
    loading = true;
    data = null;
    failure = null;
    _notify();
    try {
      final result = await repository.get(id);
      if (!_disposed && revision == _revision) data = result;
    } catch (error) {
      if (!_disposed && revision == _revision) failure = AppFailure.from(error);
    }
    if (!_disposed && revision == _revision) {
      loading = false;
      _notify();
    }
  }

  Future<void> cancel() => _action(() async {
    await repository.cancel(id);
    try {
      await NotificationService.instance.cancelReminder(id);
    } catch (_) {
      debugPrint('No se pudo cancelar el recordatorio.');
    }
    if (!_disposed) {
      session.codes.remove(id);
      _pendingCode = null;
    }
  });
  Future<void> rotate() => _action(() async {
    _pendingCode ??= newReservationUuid();
    // Hide an earlier code immediately: a timed-out rotation may have committed.
    session.codes.remove(id);
    final next = _pendingCode!;
    final sessionRevision = session.sessionRevision;
    await repository.rotateCode(id, next);
    if (!_disposed) {
      if (sessionRevision == session.sessionRevision) session.codes[id] = next;
      _pendingCode = null;
    }
  });
  Future<void> _action(Future<void> Function() action) async {
    if (_disposed || busy || loading) return;
    busy = true;
    failure = null;
    _notify();
    try {
      await action();
    } catch (error) {
      if (!_disposed) failure = AppFailure.from(error);
    } finally {
      if (!_disposed) {
        busy = false;
        _notify();
        if (failure == null) await load();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    super.dispose();
  }
}
