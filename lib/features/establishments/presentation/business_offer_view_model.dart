import 'package:flutter/foundation.dart';

import '../domain/offer.dart';
import '../domain/business_offer_repository.dart';

class BusinessOfferViewModel extends ChangeNotifier {
  BusinessOfferViewModel(this.repository);

  final BusinessOfferRepository repository;

  List<Offer> offers = [];
  bool isLoading = false;
  bool isSaving = false;
  bool canEdit = false;
  String? errorMessage;
  String? _establishmentId;
  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load(String id) async {
    if (_disposed || isLoading || isSaving) return;
    _establishmentId = id;
    isLoading = true;
    canEdit = false;
    errorMessage = null;
    offers = [];
    _notify();

    try {
      canEdit = await repository.canEdit(id);
      offers = await repository.listEstablishmentOffers(id);
    } catch (_) {
      canEdit = false;
      errorMessage = 'No se pudieron cargar las ofertas.';
    } finally {
      isLoading = false;
      _notify();
    }
  }

  Future<bool> publish(
    String id,
    String productId,
    int quantity,
    double price,
    double minimumPrice,
    DateTime start,
    DateTime end,
    DateTime deadline,
  ) => _mutate(
    id,
    () => repository.publishOffer(
      id,
      productId,
      quantity,
      price,
      minimumPrice,
      start,
      end,
      deadline,
    ),
  );

  Future<bool> toggle(String id, Offer offer) => _mutate(
    id,
    () => repository.setOfferStatus(
      id,
      offer.id,
      offer.isActive ? 'inactive' : 'active',
    ),
  );

  Future<bool> toggleDiscount(String id, Offer offer) => _mutate(
    id,
    () => repository.setDynamicDiscount(
      id,
      offer.id,
      !offer.dynamicDiscountEnabled,
    ),
  );

  Future<bool> _mutate(String id, Future<void> Function() action) async {
    if (_disposed ||
        isLoading ||
        isSaving ||
        !canEdit ||
        _establishmentId != id) {
      return false;
    }

    isSaving = true;
    errorMessage = null;
    _notify();

    try {
      canEdit = await repository.canEdit(id);
      if (_disposed || !canEdit) return false;
      await action();

      try {
        offers = await repository.listEstablishmentOffers(id);
      } catch (_) {
        errorMessage = 'Cambio guardado. Actualiza el listado.';
      }

      return true;
    } catch (_) {
      errorMessage = 'No se pudo completar la operación.';
      return false;
    } finally {
      isSaving = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
