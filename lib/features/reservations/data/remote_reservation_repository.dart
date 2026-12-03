import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../catalog/domain/catalog.dart';
import '../domain/reservation.dart';
import 'reservation_data_source.dart';

class RemoteReservationRepository implements ReservationRepository {
  RemoteReservationRepository(this.source);
  final ReservationDataSource source;
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on PostgrestException catch (error) {
      const allowed = {
        'Oferta no disponible.',
        'El precio cambió. Actualiza la oferta.',
        'No se permite cancelar esta reserva.',
        'Revisa alérgenos y conservación.',
        'La reserva ya no admite código de retiro.',
        'La solicitud ya existe con otros datos.',
      };
      if ((error.code?.startsWith('22') ?? false) ||
          (error.code?.startsWith('23') ?? false) ||
          error.code == '42501') {
        throw AppException(
          AppFailure(
            FailureKind.validation,
            allowed.contains(error.message) ? error.message : 'No se permite esta operación. Actualiza los datos o inicia sesión nuevamente.',
          ),
        );
      }
      throw const AppException(
        AppFailure(
          FailureKind.network,
          'No pudimos confirmar el resultado. Reintenta la misma solicitud o revisa Mis reservas.',
        ),
      );
    } catch (_) {
      throw const AppException(
        AppFailure(
          FailureKind.network,
          'No pudimos confirmar el resultado. Reintenta la misma solicitud o revisa Mis reservas.',
        ),
      );
    }
  }

  void _id(String value) {
    if (!CatalogIds.valid(value)) {
      throw const AppException(
        AppFailure(FailureKind.validation, 'Identificador no válido.'),
      );
    }
  }

  int _cents(Object? n) => (num.parse(n.toString()) * 100).round();
  Reservation _map(Map<String, dynamic> r) => Reservation(
    id: r['id'] as String,
    establishmentName: r['establishment_name'] as String,
    address: r['address'] as String,
    total: _cents(r['total']),
    status: ReservationStatus.values.byName(r['status'] as String),
    createdAt: DateTime.parse(r['created_at'] as String),
    pickupStart: DateTime.parse(r['pickup_start'] as String),
    pickupEnd: DateTime.parse(r['pickup_end'] as String),
    canCancel: r['can_cancel'] as bool,
    canRotateCode: r['can_rotate_code'] as bool,
    items: (r['items'] as List)
        .map(
          (i) => ReservationLine(
            name: i['name'] as String,
            quantity: i['quantity'] as int,
            unitPrice: _cents(i['unit_price']),
            originalPrice: _cents(i['original_unit_price']),
            allergens: i['allergens'] as String,
            storageConditions: i['storage_conditions'] as String,
          ),
        )
        .toList(),
  );
  Future<List<Reservation>> _read({String? id, int offset = 0}) async {
    final result = await source.call('get_my_reservations', {
      'p_id': id,
      'p_offset': offset,
    }) as Map;
    return (result['reservations'] as List)
        .map((r) => _map(Map<String, dynamic>.from(r as Map)))
        .toList();
  }

  @override
  Future<String> create(ReservationIntent intent) => _guard(() async {
    _id(intent.offerId);
    _id(intent.idempotencyKey);
    _id(intent.pickupCode);
    if (intent.quantity < 1 ||
        intent.quantity > 99999 ||
        intent.expectedPrice <= 0) {
      throw const AppException(
        AppFailure(FailureKind.validation, 'Cantidad o precio no válido.'),
      );
    }
    return await source.call('reserve_offer', {
      'p_offer_id': intent.offerId,
      'p_quantity': intent.quantity,
      'p_expected_price': (intent.expectedPrice / 100).toStringAsFixed(2),
      'p_idempotency_key': intent.idempotencyKey,
      'p_pickup_code': intent.pickupCode,
      'p_food_info_acknowledged': true,
    }) as String;
  });
  @override
  Future<CatalogPage<Reservation>> list({int offset = 0}) => _guard(() async {
    if (offset < 0 || offset > 100000) {
      throw const AppException(
        AppFailure(FailureKind.validation, 'Página no válida.'),
      );
    }
    final rows = await _read(offset: offset);
    return CatalogPage(
      items: rows.take(20).toList(),
      hasMore: rows.length > 20,
    );
  });
  @override
  Future<Reservation?> get(String id) => _guard(() async {
    _id(id);
    final rows = await _read(id: id);
    return rows.isEmpty ? null : rows.first;
  });
  @override
  Future<void> cancel(String id) => _guard(() async {
    _id(id);
    await source.call('cancel_reservation', {'p_reservation_id': id});
  });
  @override
  Future<void> rotateCode(String id, String code) => _guard(() async {
    _id(id);
    _id(code);
    await source.call('rotate_pickup_code', {
      'p_reservation_id': id,
      'p_pickup_code': code,
    });
  });
}
