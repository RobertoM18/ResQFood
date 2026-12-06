import '../domain/catalog.dart';

/// JSON conversion stays in data. Monetary values reach presentation as cents.
abstract final class CatalogModels {
  static int cents(Object? value) {
    final amount = num.parse(value.toString());
    if (!amount.isFinite || amount <= 0) {
      throw const FormatException('Invalid price');
    }
    return (amount * 100).round();
  }

  static Category category(Map<String, dynamic> row) =>
      Category(id: row['id'] as String, name: row['name'] as String);
  static Establishment establishment(
    Map<String, dynamic> row, {
    String? imageUrl,
  }) => Establishment(
    id: row['id'] as String,
    name: row['name'] as String,
    description: row['description'] as String,
    address: row['address'] as String,
    phone: row['phone'] as String?,
    latitude: double.tryParse(row['latitude'].toString()),
    longitude: double.tryParse(row['longitude'].toString()),
    imageUrl: imageUrl,
  );
  static Product product(Map<String, dynamic> row, {String? imageUrl}) =>
      Product(
        id: row['id'] as String,
        name: row['name'] as String,
        description: row['description'] as String,
        originalPriceInCents: cents(row['original_price']),
        allergens: row['allergens'] as String,
        storageConditions: row['storage_conditions'] as String,
        imageUrl: imageUrl,
        establishment: establishment(
          Map<String, dynamic>.from(row['establishments'] as Map),
        ),
        category: category(Map<String, dynamic>.from(row['categories'] as Map)),
      );
  static Offer offer(Map<String, dynamic> row) => Offer(
    id: row['id'] as String,
    productId: row['product_id'] as String,
    priceInCents: cents(row['offer_price']),
    quantity: row['available_quantity'] as int,
    pickupStart: DateTime.parse(row['pickup_start'] as String),
    pickupEnd: DateTime.parse(row['pickup_end'] as String),
    consumptionDeadline: DateTime.parse(row['consumption_deadline'] as String),
  );
}
