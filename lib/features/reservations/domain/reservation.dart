import 'dart:math';

import '../../catalog/domain/catalog.dart';

/// Secure UUIDs for idempotency and pickup secrets, without an extra dependency.
String newReservationUuid() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

enum ReservationStatus { confirmed, ready, delivered, cancelled, expired }

class ReservationLine {
  const ReservationLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.originalPrice,
    required this.allergens,
    required this.storageConditions,
  });
  final String name, allergens, storageConditions;
  final int quantity, unitPrice, originalPrice;
}

class Reservation {
  Reservation({
    required this.id,
    required this.establishmentName,
    required this.address,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.pickupStart,
    required this.pickupEnd,
    required this.canCancel,
    required this.canRotateCode,
    required List<ReservationLine> items,
  }) : items = List.unmodifiable(items);
  final String id, establishmentName, address;
  final int total;
  final ReservationStatus status;
  final DateTime createdAt, pickupStart, pickupEnd;
  final bool canCancel, canRotateCode;
  final List<ReservationLine> items;
}

class ReservationIntent {
  const ReservationIntent({
    required this.offerId,
    required this.quantity,
    required this.expectedPrice,
    required this.idempotencyKey,
    required this.pickupCode,
  });
  final String offerId, idempotencyKey, pickupCode;
  final int quantity, expectedPrice;
}

/// Local validation is feedback only; the transaction revalidates every rule.
class PrepareReservation {
  PrepareReservation({String Function()? uuid})
    : uuid = uuid ?? newReservationUuid;
  final String Function() uuid;
  ReservationIntent call(
    AvailableOffer offer,
    int quantity,
    bool acknowledged,
  ) {
    if (!acknowledged) {
      throw const FormatException(
        'Revisa los alérgenos y las condiciones de conservación.',
      );
    }
    if (quantity < 1 || quantity > 99999 || quantity > offer.offer.quantity) {
      throw const FormatException(
        'Selecciona una cantidad válida según la disponibilidad.',
      );
    }
    return ReservationIntent(
      offerId: offer.offer.id,
      quantity: quantity,
      expectedPrice: offer.offer.priceInCents,
      idempotencyKey: uuid(),
      pickupCode: uuid(),
    );
  }
}

abstract interface class ReservationRepository {
  Future<String> create(ReservationIntent intent);
  Future<CatalogPage<Reservation>> list({int offset = 0});
  Future<Reservation?> get(String id);
  Future<void> cancel(String id);
  Future<void> rotateCode(String id, String code);
}
