import 'dart:async';

import '../../../core/errors/app_failure.dart';
import '../domain/catalog.dart';
import 'catalog_data_source.dart';
import 'catalog_models.dart';

class RemoteCatalogRepository implements CatalogRepository {
  RemoteCatalogRepository(this.source);
  final CatalogDataSource source;
  Future<T> _guard<T>(Future<T> Function() work) async {
    try {
      return await work();
    } catch (error) {
      if (error is AppException) rethrow;
      if (error is TimeoutException) throw AppException(AppFailure.from(error));
      throw const AppException(
        AppFailure(
          FailureKind.network,
          'No pudimos cargar el catálogo. Revisa tu conexión e inténtalo de nuevo.',
        ),
      );
    }
  }

  void _id(String id) {
    if (!CatalogIds.valid(id)) {
      throw const AppException(
        AppFailure(FailureKind.validation, 'El identificador no es válido.'),
      );
    }
  }

  void _filter(CatalogFilter f) {
    if (f.offset < 0 || f.search.length > 100) {
      throw const AppException(
        AppFailure(FailureKind.validation, 'Revisa los filtros de búsqueda.'),
      );
    }
    for (final id in [f.categoryId, f.establishmentId, f.productId]) {
      if (id != null) _id(id);
    }
  }

  Future<Establishment> _establishment(Map<String, dynamic> row) async =>
      CatalogModels.establishment(
        row,
        imageUrl: await source.image(
          row['image_url'] as String?,
          bucket: 'establishment-images',
          prefix: row['id'] as String,
        ),
      );
  Future<Product> _product(Map<String, dynamic> row) async =>
      CatalogModels.product(
        row,
        imageUrl: await source.image(
          row['image_url'] as String?,
          bucket: 'product-images',
          prefix: '${(row['establishments'] as Map)['id']}/${row['id']}',
        ),
      );
  Future<AvailableOffer> _offer(Map<String, dynamic> row) async {
    final product = await _product(
      Map<String, dynamic>.from(row['products'] as Map),
    );
    final offer = CatalogModels.offer(row);
    if (offer.quantity <= 0 ||
        offer.priceInCents > product.originalPriceInCents) {
      throw const FormatException('Invalid available offer');
    }
    return AvailableOffer(offer: offer, product: product);
  }

  Future<CatalogPage<T>> _page<T>(
    List<Map<String, dynamic>> rows,
    Future<T> Function(Map<String, dynamic>) map,
  ) async => CatalogPage(
    items: await Future.wait(rows.take(CatalogFilter.pageSize).map(map)),
    hasMore: rows.length > CatalogFilter.pageSize,
  );
  @override
  Future<List<Category>> categories() => _guard(
    () async => List.unmodifiable(
      (await source.categories()).map(CatalogModels.category),
    ),
  );
  @override
  Future<CatalogPage<Establishment>> establishments(CatalogFilter filter) =>
      _guard(() async {
        _filter(filter);
        return _page(await source.establishments(filter), _establishment);
      });
  @override
  Future<CatalogPage<Product>> products(CatalogFilter filter) =>
      _guard(() async {
        _filter(filter);
        return _page(await source.products(filter), _product);
      });
  @override
  Future<CatalogPage<AvailableOffer>> offers(CatalogFilter filter) =>
      _guard(() async {
        _filter(filter);
        return _page(await source.offers(filter), _offer);
      });
  @override
  Future<Establishment?> establishment(String id) => _guard(() async {
    _id(id);
    final rows = await source.establishments(const CatalogFilter(), id: id);
    return rows.isEmpty ? null : _establishment(rows.first);
  });
  @override
  Future<Product?> product(String id) => _guard(() async {
    _id(id);
    final rows = await source.products(const CatalogFilter(), id: id);
    return rows.isEmpty ? null : _product(rows.first);
  });
  @override
  Future<AvailableOffer?> offer(String id) => _guard(() async {
    _id(id);
    final rows = await source.offers(const CatalogFilter(), id: id);
    return rows.isEmpty ? null : _offer(rows.first);
  });
}
