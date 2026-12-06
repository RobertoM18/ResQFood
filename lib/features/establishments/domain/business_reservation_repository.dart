import 'business_reservation.dart';

abstract interface class BusinessReservationRepository {
  Future<List<BusinessReservation>> listReservations(String establishmentId);

  Future<void> confirmDelivery(
    String establishmentId,
    String reservationId,
    String pickupCode,
  );
}
