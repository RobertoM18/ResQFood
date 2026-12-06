import 'package:flutter/foundation.dart';

import '../domain/business_product.dart';
import '../domain/business_product_repository.dart';

class BusinessProductViewModel extends ChangeNotifier {
  BusinessProductViewModel(this.repository);

  final BusinessProductRepository repository;

  List<BusinessProduct> products = [];
  List<BusinessCategory> categories = [];

  bool isLoading = false;
  bool canEdit = false;
  bool isSaving = false;
  String? errorMessage;

  bool _disposed = false;
  String? _establishmentId;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load(String establishmentId) async {
    if (_disposed || isLoading || isSaving) return;

    _establishmentId = establishmentId;
    isLoading = true;
    canEdit = false;
    errorMessage = null;
    products = [];
    categories = [];
    _notify();

    try {
      final allowed = await repository.canEdit(establishmentId);
      final loadedProducts = await repository.getProducts(establishmentId);
      final loadedCategories = await repository.getCategories();

      if (_disposed) return;

      products = loadedProducts;
      categories = loadedCategories;
      canEdit = allowed;
    } catch (_) {
      canEdit = false;
      errorMessage = 'No se pudieron cargar los productos.';
    } finally {
      isLoading = false;
      _notify();
    }
  }

  Future<bool> saveProduct(
    String establishmentId,
    BusinessProduct product, {
    required bool isNew,
  }) async {
    return _mutate(establishmentId, () async {
      if (isNew) {
        await repository.createProduct(establishmentId, product);
      } else {
        await repository.updateProduct(establishmentId, product);
      }
    });
  }

  Future<bool> toggleProduct(
    String establishmentId,
    BusinessProduct product,
  ) async {
    return _mutate(establishmentId, () async {
      await repository.setProductActive(
        establishmentId,
        product.id,
        !product.isActive,
      );
    });
  }

  Future<bool> _mutate(
    String establishmentId,
    Future<void> Function() operation,
  ) async {
    if (_disposed || isSaving || isLoading) return false;

    if (!canEdit || _establishmentId != establishmentId) {
      errorMessage = 'No tienes permisos para gestionar productos.';
      _notify();
      return false;
    }

    isSaving = true;
    errorMessage = null;
    _notify();

    try {
      canEdit = await repository.canEdit(establishmentId);

      if (_disposed) return false;

      if (!canEdit) {
        errorMessage = 'No tienes permisos para gestionar productos.';
        return false;
      }

      await operation();

      try {
        final updated = await repository.getProducts(establishmentId);

        if (!_disposed) {
          products = updated;
        }
      } catch (_) {
        errorMessage = 'Cambio guardado. No se pudo actualizar el listado.';
      }

      return true;
    } catch (_) {
      errorMessage = 'No se pudo guardar el cambio.';
      return false;
    } finally {
      isSaving = false;
      _notify();
    }
  }

  Future<String?> uploadProductImage(
    String establishmentId,
    String productId,
    Uint8List bytes,
    String extension,
  ) async {
    if (productId.isEmpty) return null;

    String? url;

    final success = await _mutate(establishmentId, () async {
      url = await repository.uploadProductImage(
        establishmentId,
        productId,
        bytes,
        extension,
      );
    });

    return success ? url : null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
