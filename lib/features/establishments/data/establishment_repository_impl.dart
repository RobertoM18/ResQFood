import '../domain/establishment.dart';
import '../domain/establishment_repository.dart';
import 'establishment_data_source.dart';

class EstablishmentRepositoryImpl implements EstablishmentRepository {
  EstablishmentRepositoryImpl(this.dataSource);
  final SupabaseEstablishmentDataSource dataSource;

  @override
  Future<List<Establishment>> myEstablishments() async {
    final rows = await dataSource.myEstablishments();
    return rows.map(_establishmentFromRow).toList();
  }

  @override
  Future<Establishment?> establishment(String id) async {
    final row = await dataSource.establishment(id);
    return row == null ? null : _establishmentFromRow(row);
  }

  @override
  Future<List<EstablishmentMember>> members(String establishmentId) async {
    final rows = await dataSource.members(establishmentId);
    return rows.map(_memberFromRow).toList();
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
    await dataSource.updateEstablishment(id, {
      'name': name,
      'description': description,
      'address': address,
      'phone': ?phone,
      'image_url': ?imageUrl,
      'latitude': ?latitude,
      'longitude': ?longitude,
    });
  }

  Establishment _establishmentFromRow(Map<String, dynamic> row) =>
      Establishment(
        id: row['id'] as String,
        name: row['name'] as String,
        description: row['description'] as String,
        address: row['address'] as String,
        latitude: (row['latitude'] as num?)?.toDouble(),
        longitude: (row['longitude'] as num?)?.toDouble(),
        phone: row['phone'] as String?,
        imageUrl: row['image_url'] as String?,
        status: row['status'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
        updatedAt: DateTime.parse(row['updated_at'] as String),
      );

  EstablishmentMember _memberFromRow(Map<String, dynamic> row) {
    final profileRow = row['profiles'] as Map<String, dynamic>?;
    return EstablishmentMember(
      establishmentId: row['establishment_id'] as String,
      userId: row['user_id'] as String,
      role: EstablishmentRole.values.firstWhere(
        (e) => e.name == (row['membership_role'] as String),
        orElse: () => EstablishmentRole.staff,
      ),
      createdAt: DateTime.parse(row['created_at'] as String),
      profile: profileRow == null
          ? null
          : EstablishmentMemberProfile(
              id: profileRow['id'] as String,
              fullName: profileRow['full_name'] as String? ?? '',
              phone: profileRow['phone'] as String?,
              avatarUrl: profileRow['avatar_url'] as String?,
              status: profileRow['status'] as String? ?? 'active',
            ),
    );
  }
}
