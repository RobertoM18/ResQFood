import 'dart:typed_data';

import '../domain/business_product.dart';
import '../domain/business_product_repository.dart';
import 'business_product_data_source.dart';

class BusinessProductRepositoryImpl implements BusinessProductRepository {
  BusinessProductRepositoryImpl(this.source);

  final SupabaseBusinessProductDataSource source;
  @override
  Future<bool> canEdit(String establishmentId) async {
    try {
      await source.verifyEditor(establishmentId);
      return true;
    } on StateError {
      return false;
    }
  }

  @override
  Future<List<BusinessProduct>> getProducts(String establishmentId) async {
    final rows = await source.listProductsByEstablishment(establishmentId);
    return rows.map(BusinessProduct.fromJson).toList();
  }

  @override
  Future<List<BusinessCategory>> getCategories() async {
    final rows = await source.listActiveCategories();
    return rows.map(BusinessCategory.fromJson).toList();
  }

  @override
  Future<String> createProduct(
    String establishmentId,
    BusinessProduct product,
  ) {
    return source.createProduct(
      establishmentId,
      categoryId: product.categoryId,
      name: product.name,
      description: product.description,
      price: product.price,
      allergens: product.allergens,
      storageConditions: product.storageConditions,
    );
  }

  @override
  Future<void> updateProduct(String establishmentId, BusinessProduct product) {
    return source.updateProduct(
      establishmentId,
      product.id,
      categoryId: product.categoryId,
      name: product.name,
      description: product.description,
      price: product.price,
      allergens: product.allergens,
      storageConditions: product.storageConditions,
    );
  }

  @override
  Future<void> setProductActive(
    String establishmentId,
    String productId,
    bool active,
  ) {
    return source.setProductActive(establishmentId, productId, active);
  }

  @override
  Future<String> uploadProductImage(
    String establishmentId,
    String productId,
    Uint8List bytes,
    String extension,
  ) {
    return source.uploadProductImage(
      establishmentId,
      productId,
      bytes,
      extension,
    );
  }
}
