import 'package:resqfood/features/establishments/domain/establishment.dart';
import 'package:resqfood/features/establishments/domain/establishment_repository.dart';

class FakeEstablishmentRepository implements EstablishmentRepository {
  final List<Establishment> establishments = [];
  final List<EstablishmentMember> memberships = [];

  bool shouldFail = false;
  int updateCalls = 0;

  Duration delay = Duration.zero;

  Future<void> _checkOperation() async {
    await Future<void>.delayed(delay);

    if (shouldFail) {
      throw StateError('Error de prueba');
    }
  }

  @override
  Future<List<Establishment>> myEstablishments() async {
    await _checkOperation();
    return List.of(establishments);
  }

  @override
  Future<Establishment?> establishment(String id) async {
    await _checkOperation();

    for (final item in establishments) {
      if (item.id == id) return item;
    }

    return null;
  }

  @override
  Future<List<EstablishmentMember>> members(String establishmentId) async {
    await _checkOperation();

    return memberships
        .where((member) => member.establishmentId == establishmentId)
        .toList();
  }

  @override
  Future<void> updateEstablishment({
    required String id,
    required String name,
    required String description,
    required String address,
    String? phone,
    String? imageUrl,
    double? latitude,
    double? longitude,
  }) async {
    updateCalls++;

    await _checkOperation();

    final index = establishments.indexWhere((item) => item.id == id);

    if (index == -1) {
      throw StateError('Establecimiento no encontrado');
    }

    final previous = establishments[index];

    establishments[index] = Establishment(
      id: id,
      name: name,
      description: description,
      address: address,
      phone: phone,
      imageUrl: imageUrl,
      latitude: previous.latitude,
      longitude: previous.longitude,
      status: previous.status,
      createdAt: previous.createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
