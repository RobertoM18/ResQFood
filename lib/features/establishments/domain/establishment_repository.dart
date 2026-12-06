import 'establishment.dart';

abstract interface class EstablishmentRepository {
  Future<List<Establishment>> myEstablishments();
  Future<Establishment?> establishment(String id);
  Future<List<EstablishmentMember>> members(String establishmentId);

  Future<void> updateEstablishment({
    required String id,
    required String name,
    required String description,
    required String address,
    String? phone,
    String? imageUrl,
    double? latitude,
    double? longitude,
  });
}
