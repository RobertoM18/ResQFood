class Category {
  const Category({required this.id, required this.name});
  final String id;
  final String name;
}

class Establishment {
  const Establishment({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    this.phone,
    this.latitude,
    this.longitude,
    this.imageUrl,
  });
  final String id, name, description, address;
  final String? phone, imageUrl;
  final double? latitude, longitude;
}

class Offer {
  const Offer({
    required this.id,
    required this.productId,
    required this.priceInCents,
    required this.quantity,
    required this.pickupStart,
    required this.pickupEnd,
    required this.consumptionDeadline,
  });
  final String id, productId;
  final int priceInCents, quantity;
  final DateTime pickupStart, pickupEnd, consumptionDeadline;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.originalPriceInCents,
    required this.allergens,
    required this.storageConditions,
    required this.establishment,
    required this.category,
    this.imageUrl,
  });
  final String id, name, description, allergens, storageConditions;
  final int originalPriceInCents;
  final String? imageUrl;
  final Establishment establishment;
  final Category category;
}

class AvailableOffer {
  const AvailableOffer({required this.offer, required this.product});
  final Offer offer;
  final Product product;
}

class CatalogPage<T> {
  CatalogPage({required List<T> items, required this.hasMore})
    : items = List.unmodifiable(items);
  final List<T> items;
  final bool hasMore;
}

class CatalogFilter {
  const CatalogFilter({
    this.search = '',
    this.categoryId,
    this.establishmentId,
    this.productId,
    this.offset = 0,
  });
  final String search;
  final String? categoryId, establishmentId, productId;
  final int offset;
  static const pageSize = 20;
}

abstract interface class CatalogRepository {
  Future<List<Category>> categories();
  Future<CatalogPage<Establishment>> establishments(CatalogFilter filter);
  Future<Establishment?> establishment(String id);
  Future<CatalogPage<Product>> products(CatalogFilter filter);
  Future<Product?> product(String id);
  Future<CatalogPage<AvailableOffer>> offers(CatalogFilter filter);
  Future<AvailableOffer?> offer(String id);
}

abstract final class CatalogIds {
  static bool valid(String? value) =>
      value != null &&
      RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      ).hasMatch(value);
}
