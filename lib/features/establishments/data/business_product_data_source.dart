import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'establishment_data_source.dart';
import '../../catalog/data/catalog_data_source.dart';

class SupabaseBusinessProductDataSource {
  SupabaseBusinessProductDataSource({required this.client});

  final SupabaseClient client;

  static const timeout = Duration(seconds: 20);

  Future<void> verifyMembership(String establishmentId) async {
    final source = SupabaseEstablishmentDataSource(client);
    final role = await source.membershipRole(establishmentId).timeout(timeout);

    if (role == null) {
      throw StateError('No tienes acceso a este establecimiento.');
    }
  }

  Future<List<Map<String, dynamic>>> listProductsByEstablishment(
    String establishmentId,
  ) async {
    await verifyMembership(establishmentId);

    final rows = await client
        .from('products')
        .select(
          'id,establishment_id,category_id,name,description,'
          'original_price,allergens,storage_conditions,status,image_url',
        )
        .eq('establishment_id', establishmentId)
        .order('name')
        .timeout(timeout);

    return Future.wait(
      rows.map((row) async {
        final url = row['image_url'] as String?;
        if (url == null) return row;

        final uri = Uri.tryParse(url);
        if (uri == null || !uri.hasAuthority) {
          return {...row, 'image_url': null};
        }

        final resolver = SupabaseCatalogDataSource(
          client,
          client.rest.url.replaceFirst(RegExp(r'/rest/v1/?$'), ''),
        );

        final signedUrl = await resolver.image(
          url,
          bucket: 'product-images',
          prefix: '$establishmentId/${row['id']}',
        );

        return {...row, 'image_url': signedUrl};
      }),
    );
  }

  Future<List<Map<String, dynamic>>> listActiveCategories() async {
    return await client
        .from('categories')
        .select('id,name')
        .eq('status', 'active')
        .order('name')
        .timeout(timeout);
  }

  Future<void> verifyEditor(String establishmentId) async {
    final role = await SupabaseEstablishmentDataSource(client)
        .membershipRole(establishmentId)
        .timeout(timeout);

    if (role != 'owner' && role != 'manager') {
      throw StateError('No tienes permisos para gestionar productos.');
    }
  }

  Map<String, dynamic> productFields({
    required String categoryId,
    required String name,
    required String description,
    required double price,
    required String allergens,
    required String storageConditions,
  }) {
    if (name.trim().isEmpty ||
        name.trim().length > 160 ||
        !price.isFinite ||
        price <= 0 ||
        allergens.trim().isEmpty ||
        storageConditions.trim().isEmpty) {
      throw ArgumentError('Revisa los datos del producto.');
    }

    return {
      'category_id': categoryId,
      'name': name.trim(),
      'description': description.trim(),
      'original_price': price,
      'allergens': allergens.trim(),
      'storage_conditions': storageConditions.trim(),
    };
  }

  Future<String> createProduct(
    String establishmentId, {
    required String categoryId,
    required String name,
    required String description,
    required double price,
    required String allergens,
    required String storageConditions,
  }) async {
    await verifyEditor(establishmentId);

    final row = await client
        .from('products')
        .insert({
          'establishment_id': establishmentId,
          'status': 'active',
          ...productFields(
            categoryId: categoryId,
            name: name,
            description: description,
            price: price,
            allergens: allergens,
            storageConditions: storageConditions,
          ),
        })
        .select('id')
        .single()
        .timeout(timeout);

    return row['id'] as String;
  }

  Future<void> updateProduct(
    String establishmentId,
    String productId, {
    required String categoryId,
    required String name,
    required String description,
    required double price,
    required String allergens,
    required String storageConditions,
  }) async {
    await verifyEditor(establishmentId);

    await client
        .from('products')
        .update(
          productFields(
            categoryId: categoryId,
            name: name,
            description: description,
            price: price,
            allergens: allergens,
            storageConditions: storageConditions,
          ),
        )
        .eq('id', productId)
        .eq('establishment_id', establishmentId)
        .select('id')
        .single()
        .timeout(timeout);
  }

  Future<void> setProductActive(
    String establishmentId,
    String productId,
    bool active,
  ) async {
    await verifyEditor(establishmentId);

    await client
        .from('products')
        .update({'status': active ? 'active' : 'inactive'})
        .eq('id', productId)
        .eq('establishment_id', establishmentId)
        .select('id')
        .single()
        .timeout(timeout);
  }

  Future<String> uploadProductImage(
    String establishmentId,
    String productId,
    Uint8List bytes,
    String extension,
  ) async {
    await verifyEditor(establishmentId);

    final ext = extension.toLowerCase();

    const mimeTypes = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'webp': 'image/webp',
    };

    final mime = mimeTypes[ext];

    if (mime == null || bytes.isEmpty || bytes.length > 5242880) {
      throw ArgumentError('Imagen inválida o superior a 5 MB.');
    }

    final path = '$establishmentId/$productId/photo.$ext';

    final bucket = client.storage.from('product-images');

    await bucket
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: mime, upsert: true),
        )
        .timeout(timeout);

    final url = bucket.getPublicUrl(path);

    await client
        .from('products')
        .update({'image_url': url})
        .eq('id', productId)
        .eq('establishment_id', establishmentId)
        .select('id')
        .single()
        .timeout(timeout);

    return url;
  }
}
