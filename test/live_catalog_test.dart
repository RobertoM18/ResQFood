import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:resqfood/core/config/backend_config.dart';
import 'package:resqfood/features/catalog/data/catalog_data_source.dart';
import 'package:resqfood/features/catalog/data/remote_catalog_repository.dart';
import 'package:resqfood/features/catalog/domain/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Catálogo SDK real: consultas, relaciones, filtros y detalle inexistente',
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
      final repo = RemoteCatalogRepository(
        SupabaseCatalogDataSource(client, config.url),
      );
      try {
        final categories = await repo.categories();
        final establishments = await repo.establishments(const CatalogFilter());
        final products = await repo.products(const CatalogFilter());
        final offers = await repo.offers(const CatalogFilter());
        expect(establishments.items.length, lessThanOrEqualTo(20));
        expect(products.items.length, lessThanOrEqualTo(20));
        expect(offers.items.length, lessThanOrEqualTo(20));
        const missing = '00000000-0000-4000-8000-000000000000';
        expect(await repo.establishment(missing), isNull);
        expect(await repo.product(missing), isNull);
        expect(await repo.offer(missing), isNull);
        expect(
          (await repo.products(
            const CatalogFilter(search: 'zz-no-match-qa', categoryId: missing),
          )).items,
          isEmpty,
        );
        expect(
          (await repo.offers(
            const CatalogFilter(
              search: 'zz-no-match-qa',
              categoryId: missing,
              establishmentId: missing,
            ),
          )).items,
          isEmpty,
        );
        for (final item in offers.items) {
          expect(item.offer.quantity, greaterThan(0));
          expect(
            item.offer.priceInCents,
            lessThanOrEqualTo(item.product.originalPriceInCents),
          );
        }
        if (establishments.items.isNotEmpty) {
          final item = establishments.items.first;
          expect((await repo.establishment(item.id))?.id, item.id);
        }
        if (products.items.isNotEmpty) {
          final item = products.items.first;
          expect((await repo.product(item.id))?.id, item.id);
          final filtered = await repo.products(
            CatalogFilter(
              search: item.name,
              categoryId: item.category.id,
              establishmentId: item.establishment.id,
            ),
          );
          expect(filtered.items.any((p) => p.id == item.id), isTrue);
        }
        if (offers.items.isNotEmpty) {
          final item = offers.items.first;
          expect((await repo.offer(item.offer.id))?.offer.id, item.offer.id);
          final filtered = await repo.offers(
            CatalogFilter(
              search: item.product.name,
              categoryId: item.product.category.id,
              establishmentId: item.product.establishment.id,
              productId: item.product.id,
            ),
          );
          expect(
            filtered.items.any((o) => o.offer.id == item.offer.id),
            isTrue,
          );
        }
        // Counts only: do not log product/user data or credentials.
        // ignore: avoid_print
        print(
          'Remote catalog counts: ${categories.length}/${establishments.items.length}/${products.items.length}/${offers.items.length}',
        );
      } finally {
        await client.dispose();
        HttpOverrides.global = previous;
      }
    },
    skip: !const bool.fromEnvironment('RUN_LIVE_CATALOG_TEST'),
    timeout: const Timeout(Duration(seconds: 90)),
  );
}
