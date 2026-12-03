import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:resqfood/core/config/backend_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Reservation RPCs reject anonymous clients on the real backend',
    () async {
      final config = BackendConfig.fromEnvironment();
      config.validate();
      expect(config.environment, 'development');
      final previous = HttpOverrides.current;
      HttpOverrides.global = null;
      final client = SupabaseClient(
        config.url,
        config.publishableKey,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      const id = '00000000-0000-4000-8000-000000000000';
      try {
        for (final entry in {
          'get_my_reservations': <String, dynamic>{'p_id': null, 'p_offset': 0},
          'reserve_offer': <String, dynamic>{
            'p_offer_id': id,
            'p_quantity': 1,
            'p_expected_price': 1,
            'p_idempotency_key': id,
            'p_pickup_code': id,
            'p_food_info_acknowledged': true,
          },
          'rotate_pickup_code': <String, dynamic>{
            'p_reservation_id': id,
            'p_pickup_code': id,
          },
        }.entries) {
          await expectLater(
            client.rpc(entry.key, params: entry.value),
            throwsA(
              isA<PostgrestException>().having(
                (e) => e.code,
                'permission denied',
                '42501',
              ),
            ),
          );
        }
      } finally {
        await client.dispose();
        HttpOverrides.global = previous;
      }
    },
    skip: !const bool.fromEnvironment('RUN_LIVE_RESERVATIONS_TEST'),
    timeout: const Timeout(Duration(seconds: 90)),
  );
}
