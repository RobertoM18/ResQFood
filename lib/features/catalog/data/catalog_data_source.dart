import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/catalog.dart';

abstract interface class CatalogDataSource {
  Future<List<Map<String, dynamic>>> categories();
  Future<List<Map<String, dynamic>>> establishments(
    CatalogFilter filter, {
    String? id,
  });
  Future<List<Map<String, dynamic>>> products(
    CatalogFilter filter, {
    String? id,
  });
  Future<List<Map<String, dynamic>>> offers(CatalogFilter filter, {String? id});
  Future<String?> image(
    String? url, {
    required String bucket,
    required String prefix,
  });
}

class SupabaseCatalogDataSource implements CatalogDataSource {
  SupabaseCatalogDataSource(this.client, this.projectUrl);
  final SupabaseClient client;
  final String projectUrl;
  static const establishmentColumns =
      'id,name,description,address,phone,image_url,latitude,longitude';
  static const productColumns =
      'id,name,description,original_price,image_url,allergens,storage_conditions,'
      'establishments!inner(id,name,description,address,phone,image_url,latitude,longitude),categories!inner(id,name)';
  static const offerColumns =
      'id,product_id,offer_price:effective_price,available_quantity,pickup_start,pickup_end,consumption_deadline';
  // Escape SQL LIKE metacharacters; PostgREST supports * as a search wildcard.
  // Use one SDK filter, never concatenate an OR expression.
  static String searchPattern(String value) =>
      '%${value.trim().replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
  static const timeout = Duration(seconds: 20);
  @override
  Future<List<Map<String, dynamic>>> categories() async {
    final result = <Map<String, dynamic>>[];
    for (var offset = 0; ; offset += 200) {
      final rows = await client
          .from('categories')
          .select('id,name')
          .eq('status', 'active')
          .order('name')
          .order('id')
          .range(offset, offset + 199)
          .timeout(timeout);
      result.addAll(rows);
      if (rows.length < 200) return result;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> establishments(
    CatalogFilter filter, {
    String? id,
  }) async {
    var query = client
        .from('establishments')
        .select(establishmentColumns)
        .eq('status', 'approved');
    if (id != null) query = query.eq('id', id);
    if (filter.search.trim().isNotEmpty) {
      query = query.ilike('name', searchPattern(filter.search));
    }
    return await query
        .order('name')
        .order('id')
        .range(
          filter.offset,
          filter.offset + (id == null ? CatalogFilter.pageSize : 0),
        )
        .timeout(timeout);
  }

  @override
  Future<List<Map<String, dynamic>>> products(
    CatalogFilter filter, {
    String? id,
  }) async {
    var query = client
        .from('products')
        .select(productColumns)
        .eq('status', 'active')
        .eq('establishments.status', 'approved')
        .eq('categories.status', 'active');
    if (id != null) query = query.eq('id', id);
    if (filter.categoryId != null) {
      query = query.eq('category_id', filter.categoryId!);
    }
    if (filter.establishmentId != null) {
      query = query.eq('establishment_id', filter.establishmentId!);
    }
    if (filter.search.trim().isNotEmpty) {
      query = query.ilike('name', searchPattern(filter.search));
    }
    return await query
        .order('name')
        .order('id')
        .range(
          filter.offset,
          filter.offset + (id == null ? CatalogFilter.pageSize : 0),
        )
        .timeout(timeout);
  }

  @override
  Future<List<Map<String, dynamic>>> offers(
    CatalogFilter filter, {
    String? id,
  }) async {
    var query = client
        .from('offers')
        .select('$offerColumns,products!inner($productColumns)')
        .eq('status', 'active')
        .gt('available_quantity', 0)
        // PostgreSQL resolves the special timestamp 'now' at the server, not the device clock.
        .gt('pickup_end', 'now')
        .gt('consumption_deadline', 'now')
        .eq('products.status', 'active')
        .eq('products.establishments.status', 'approved')
        .eq('products.categories.status', 'active');
    if (id != null) query = query.eq('id', id);
    if (filter.productId != null) {
      query = query.eq('product_id', filter.productId!);
    }
    if (filter.categoryId != null) {
      query = query.eq('products.category_id', filter.categoryId!);
    }
    if (filter.establishmentId != null) {
      query = query.eq('products.establishment_id', filter.establishmentId!);
    }
    if (filter.search.trim().isNotEmpty) {
      query = query.ilike('products.name', searchPattern(filter.search));
    }
    return await query
        .order('pickup_end')
        .order('id')
        .range(
          filter.offset,
          filter.offset + (id == null ? CatalogFilter.pageSize : 0),
        )
        .timeout(timeout);
  }

  @override
  Future<String?> image(
    String? url, {
    required String bucket,
    required String prefix,
  }) async {
    final uri = Uri.tryParse(url ?? '');
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    final project = Uri.parse(projectUrl);
    if (uri.origin != project.origin) return uri.toString();
    final segments = uri.pathSegments;
    if (segments.length < 6 ||
        segments[0] != 'storage' ||
        segments[1] != 'v1' ||
        segments[2] != 'object' ||
        !{'authenticated', 'sign', 'public'}.contains(segments[3]) ||
        segments[4] != bucket) {
      return null;
    }
    final path = segments.skip(5).join('/');
    if (!path.startsWith('$prefix/') ||
        segments.any(
          (s) => s == '..' || s == '.' || s.contains('/') || s.contains('\\'),
        )) {
      return null;
    }
    try {
      return await client.storage
          .from(bucket)
          .createSignedUrl(path, 900)
          .timeout(timeout);
    } catch (_) {
      // Optional image failure must not suppress product safety information.
      return null;
    }
  }
}
