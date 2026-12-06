import 'offer.dart';

abstract interface class BusinessOfferRepository {
  Future<bool> canEdit(String establishmentId);

  Future<List<Offer>> listEstablishmentOffers(String establishmentId);

  Future<void> publishOffer(
    String establishmentId,
    String productId,
    int quantity,
    double offerPrice,
    double minimumPrice,
    DateTime pickupStart,
    DateTime pickupEnd,
    DateTime consumptionDeadline,
  );

  Future<void> setOfferStatus(
    String establishmentId,
    String offerId,
    String status,
  );
  Future<void> setDynamicDiscount(
    String establishmentId,
    String offerId,
    bool enabled,
  );
}
