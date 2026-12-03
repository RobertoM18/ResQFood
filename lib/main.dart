import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'features/reservations/data/reservation_data_source.dart';
import 'features/reservations/data/remote_reservation_repository.dart';
import 'app/app.dart';
import 'core/config/backend_config.dart';
import 'core/services/supabase_initializer.dart';
import 'features/auth/data/auth_data_source.dart';
import 'features/auth/data/supabase_auth_repository.dart';
import 'features/catalog/data/catalog_data_source.dart';
import 'features/catalog/data/remote_catalog_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final initializer = SupabaseInitializer(BackendConfig.fromEnvironment());
  final initialUri = Uri.base;
  runApp(
    ResQFoodApp(
      initializer: initializer,
      reservationRepositoryFactory: () => RemoteReservationRepository(
        SupabaseReservationDataSource(initializer.client),
      ),
      catalogRepositoryFactory: () => RemoteCatalogRepository(
        SupabaseCatalogDataSource(initializer.client, initializer.config.url),
      ),
      authRepositoryFactory: () => SupabaseAuthRepository(
        SupabaseAuthDataSource(
          initializer.client,
          initializer.sessionStorage,
          initialUri: initialUri,
          redirectUrl: kIsWeb
              ? '${Uri.base.origin}/'
              : 'ec.edu.resqfood://auth-callback',
        ),
      ),
    ),
  );
}
