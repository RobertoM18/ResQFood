import 'package:supabase_flutter/supabase_flutter.dart';

import '../../establishments/data/business_product_data_source.dart';
import '../domain/impact_summary.dart';
import '../domain/impact_repository.dart';

class ImpactRepositoryImpl implements ImpactRepository {
  ImpactRepositoryImpl(this.client);

  final SupabaseClient client;

  @override
  Future<ImpactSummary> consumerImpact() async {
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('Sesion no disponible.');
    }
    return _load('user_id', user.id);
  }

  @override
  Future<ImpactSummary> businessImpact(String establishmentId) async {
    await SupabaseBusinessProductDataSource(client: client)
        .verifyMembership(establishmentId);
    return _load('establishment_id', establishmentId);
  }

  Future<ImpactSummary> _load(String field, String id) async {
    int units = 0;
    int delivered = 0;
    double savings = 0;
    double revenue = 0;
    const pageSize = 100;

    for (int offset = 0; ; offset += pageSize) {
      final rows = await client
          .from('reservations')
          .select(
            'id,total,reservation_items('
            'quantity,original_unit_price,unit_price)',
          )
          .eq(field, id)
          .eq('status', 'delivered')
          .order('id')
          .range(offset, offset + pageSize - 1)
          .timeout(const Duration(seconds: 20));

      for (final row in rows) {
        delivered++;
        revenue += (row['total'] as num).toDouble();

        for (final raw in row['reservation_items'] as List) {
          final item = raw as Map<String, dynamic>;
          final quantity = (item['quantity'] as num).toInt();
          final original = (item['original_unit_price'] as num).toDouble();
          final price = (item['unit_price'] as num).toDouble();

          units += quantity;
          savings += (original - price) * quantity;
        }
      }

      if (rows.length < pageSize) break;
    }

    return ImpactSummary(
      rescuedUnits: units,
      deliveredReservations: delivered,
      savings: savings,
      revenue: revenue,
    );
  }
}
