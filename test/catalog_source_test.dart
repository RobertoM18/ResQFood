import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:resqfood/features/catalog/data/catalog_data_source.dart';
import 'package:resqfood/features/catalog/domain/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('SDK sends availability and nested filters; signs only authorized image paths', () async {
    final previous = HttpOverrides.current;
    HttpOverrides.global = null;
    final requests = <Uri>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final subscription = server.listen((request) async {
      requests.add(request.uri);
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode(
          request.uri.path.contains('/storage/')
              ? {
                  'signedURL': '/object/sign/product-images/business/product/image.jpg?token=test',
                }
              : <Object>[],
        ),
      );
      await request.response.close();
    });
    final client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'public-test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    final source = SupabaseCatalogDataSource(
      client,
      'https://project.supabase.co',
    );
    try {
      await source.offers(
        const CatalogFilter(
          search: 'pan',
          categoryId: 'category',
          establishmentId: 'business',
          productId: 'product',
          offset: 20,
        ),
      );
      final query = requests.last.queryParameters;
      expect(query['status'], 'eq.active');
      expect(query['available_quantity'], 'gt.0');
      expect(query['pickup_end'], 'gt.now');
      expect(query['consumption_deadline'], 'gt.now');
      expect(query['products.status'], 'eq.active');
      expect(query['products.establishments.status'], 'eq.approved');
      expect(query['products.categories.status'], 'eq.active');
      expect(query['products.category_id'], 'eq.category');
      expect(query['products.establishment_id'], 'eq.business');
      expect(query['products.name'], 'ilike.%pan%');
      expect(query['product_id'], 'eq.product');
      expect(query['offset'], '20');
      expect(query['limit'], '21');
      expect(query['select'], contains('products!inner'));
      await source.products(const CatalogFilter());
      expect(
        requests.last.queryParameters['establishments.status'],
        'eq.approved',
      );
      expect(requests.last.queryParameters['categories.status'], 'eq.active');
      await source.establishments(const CatalogFilter());
      expect(requests.last.queryParameters['status'], 'eq.approved');
      await source.categories();
      expect(requests.last.queryParameters['status'], 'eq.active');
      final before = requests.length;
      for (final url in [
        null,
        'http://image.test/a.jpg',
        'https://project.supabase.co/storage/v1/object/authenticated/product-images/business/product/..%2Fother.jpg',
        'https://project.supabase.co/storage/v1/object/public/product-images/other/image.jpg',
      ]) {
        expect(
          await source.image(
            url,
            bucket: 'product-images',
            prefix: 'business/product',
          ),
          isNull,
        );
      }
      expect(requests.length, before);
      expect(
        await source.image(
          'https://images.test/a.jpg',
          bucket: 'product-images',
          prefix: 'business/product',
        ),
        'https://images.test/a.jpg',
      );
      expect(
        await source.image(
          'https://project.supabase.co/storage/v1/object/authenticated/product-images/business/product/image.jpg',
          bucket: 'product-images',
          prefix: 'business/product',
        ),
        contains('token=test'),
      );
      expect(
        requests.last.path,
        '/storage/v1/object/sign/product-images/business/product/image.jpg',
      );
    } finally {
      await client.dispose();
      await subscription.cancel();
      await server.close(force: true);
      HttpOverrides.global = previous;
    }
  });
}
