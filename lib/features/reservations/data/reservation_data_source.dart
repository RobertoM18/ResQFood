import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class ReservationDataSource {
  Future<Object?> call(String function, Map<String, dynamic> parameters);
}

class SupabaseReservationDataSource implements ReservationDataSource {
  SupabaseReservationDataSource(this.client);
  final SupabaseClient client;
  @override
  Future<Object?> call(
    String function,
    Map<String, dynamic> parameters,
  ) async => await client
      .rpc(function, params: parameters)
      .timeout(const Duration(seconds: 25));
}
