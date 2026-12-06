import 'business_reservation.dart';

abstract interface class BusinessReservationRepository {
  Future<List<BusinessReservation>> listReservations(String establishmentId);

  Future<bool> canManage(String establishmentId);

  Future<void> changeReservation(
    String establishmentId,
    String reservationId,
    bool cancel,
  );
  Future<void> confirmDelivery(
    String establishmentId,
    String reservationId,
    String pickupCode,
  );
}
