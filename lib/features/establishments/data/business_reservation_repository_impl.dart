import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/business_reservation.dart';
import '../domain/business_reservation_repository.dart';
import 'business_product_data_source.dart';

class BusinessReservationRepositoryImpl
    implements BusinessReservationRepository {
  BusinessReservationRepositoryImpl(this.client);

  final SupabaseClient client;

  static const timeout = Duration(seconds: 20);

  SupabaseBusinessProductDataSource get access =>
      SupabaseBusinessProductDataSource(client: client);

  @override
  Future<List<BusinessReservation>> listReservations(
    String establishmentId,
  ) async {
    await access.verifyMembership(establishmentId);

    final rows = await client
        .from('reservations')
        .select(
          'id,establishment_id,status,total,'
          'pickup_start,pickup_end,created_at',
        )
        .eq('establishment_id', establishmentId)
        .order('created_at', ascending: false)
        .timeout(timeout);

    return rows.map(BusinessReservation.fromJson).toList();
  }

  @override
  Future<void> confirmDelivery(
    String establishmentId,
    String reservationId,
    String pickupCode,
  ) async {
    await access.verifyMembership(establishmentId);

    await client
        .from('reservations')
        .select('id')
        .eq('id', reservationId)
        .eq('establishment_id', establishmentId)
        .single()
        .timeout(timeout);

    await client
        .rpc(
          'confirm_delivery',
          params: {
            'p_reservation_id': reservationId,
            'p_pickup_code': pickupCode.trim(),
          },
        )
        .timeout(timeout);
  }
}
