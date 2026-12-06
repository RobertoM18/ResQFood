import 'dart:typed_data';

import 'business_product.dart';

abstract interface class BusinessProductRepository {
  Future<List<BusinessProduct>> getProducts(String establishmentId);
  Future<bool> canEdit(String establishmentId);
  Future<List<BusinessCategory>> getCategories();

  Future<String> createProduct(String establishmentId, BusinessProduct product);

  Future<void> updateProduct(String establishmentId, BusinessProduct product);

  Future<void> setProductActive(
    String establishmentId,
    String productId,
    bool active,
  );

  Future<String> uploadProductImage(
    String establishmentId,
    String productId,
    Uint8List bytes,
    String extension,
  );
}
