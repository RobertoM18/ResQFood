import '../domain/offer.dart';
import '../domain/business_offer_repository.dart';
import 'offer_data_source.dart';

class BusinessOfferRepositoryImpl implements BusinessOfferRepository {
  BusinessOfferRepositoryImpl(this.source);

  final BusinessOfferDataSource source;

  @override
  Future<bool> canEdit(String establishmentId) async {
    try {
      await source.access.verifyEditor(establishmentId);
      return true;
    } on StateError {
      return false;
    }
  }

  @override
  Future<List<Offer>> listEstablishmentOffers(String establishmentId) =>
      source.listOffers(establishmentId);

  @override
  Future<void> publishOffer(
    String establishmentId,
    String productId,
    int quantity,
    double offerPrice,
    double minimumPrice,
    DateTime pickupStart,
    DateTime pickupEnd,
    DateTime consumptionDeadline,
  ) => source.publishOffer(
    establishmentId,
    productId,
    quantity,
    offerPrice,
    minimumPrice,
    pickupStart,
    pickupEnd,
    consumptionDeadline,
  );

  @override
  Future<void> setOfferStatus(
    String establishmentId,
    String offerId,
    String status,
  ) => source.setOfferStatus(establishmentId, offerId, status);
  @override
  Future<void> setDynamicDiscount(
    String establishmentId,
    String offerId,
    bool enabled,
  ) => source.setDynamicDiscount(establishmentId, offerId, enabled);
}
