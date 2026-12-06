import 'package:supabase_flutter/supabase_flutter.dart';

import 'business_product_data_source.dart';
import '../domain/offer.dart';

class BusinessOfferDataSource {
  BusinessOfferDataSource(this.client);

  final SupabaseClient client;

  static const timeout = Duration(seconds: 20);

  SupabaseBusinessProductDataSource get access =>
      SupabaseBusinessProductDataSource(client: client);

  Future<List<Offer>> listOffers(String establishmentId) async {
    await access.verifyMembership(establishmentId);

    final rows = await client
        .from('offers')
        .select('*,products!inner(establishment_id)')
        .eq('products.establishment_id', establishmentId)
        .order('created_at', ascending: false)
        .timeout(timeout);

    return rows.map(Offer.fromJson).toList();
  }

  Future<void> publishOffer(
    String establishmentId,
    String productId,
    int quantity,
    double offerPrice,
    double minimumPrice,
    DateTime pickupStart,
    DateTime pickupEnd,
    DateTime consumptionDeadline,
  ) async {
    await access.verifyEditor(establishmentId);

    await client
        .from('products')
        .select('id')
        .eq('id', productId)
        .eq('establishment_id', establishmentId)
        .eq('status', 'active')
        .single()
        .timeout(timeout);

    await client
        .rpc(
          'publish_offer',
          params: {
            'p_product_id': productId,
            'p_quantity': quantity,
            'p_offer_price': offerPrice,
            'p_minimum_price': minimumPrice,
            'p_pickup_start': pickupStart.toUtc().toIso8601String(),
            'p_pickup_end': pickupEnd.toUtc().toIso8601String(),
            'p_consumption_deadline': consumptionDeadline
                .toUtc()
                .toIso8601String(),
          },
        )
        .timeout(timeout);
  }

  Future<void> setOfferStatus(
    String establishmentId,
    String offerId,
    String status,
  ) async {
    await access.verifyEditor(establishmentId);

    await client
        .from('offers')
        .select('id,products!inner(establishment_id)')
        .eq('id', offerId)
        .eq('products.establishment_id', establishmentId)
        .single()
        .timeout(timeout);

    await client
        .rpc(
          'set_offer_status',
          params: {'p_offer_id': offerId, 'p_status': status},
        )
        .timeout(timeout);
  }

  Future<void> setDynamicDiscount(
    String establishmentId,
    String offerId,
    bool enabled,
  ) async {
    await access.verifyEditor(establishmentId);

    await client
        .from('offers')
        .select('id,products!inner(establishment_id)')
        .eq('id', offerId)
        .eq('products.establishment_id', establishmentId)
        .single()
        .timeout(timeout);

    await client
        .rpc(
          'set_dynamic_discount',
          params: {'p_offer_id': offerId, 'p_enabled': enabled},
        )
        .timeout(timeout);
  }
}
