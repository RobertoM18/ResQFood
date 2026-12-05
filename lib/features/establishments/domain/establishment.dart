enum EstablishmentRole { owner, manager, staff }

class Establishment {
  const Establishment({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    this.latitude,
    this.longitude,
    this.phone,
    this.imageUrl,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String address;
  final double? latitude;
  final double? longitude;
  final String? phone;
  final String? imageUrl;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class EstablishmentMember {
  const EstablishmentMember({
    required this.establishmentId,
    required this.userId,
    required this.role,
    required this.createdAt,
    this.profile,
  });

  final String establishmentId;
  final String userId;
  final EstablishmentRole role;
  final DateTime createdAt;
  final EstablishmentMemberProfile? profile;
}

class EstablishmentMemberProfile {
  const EstablishmentMemberProfile({
    required this.id,
    required this.fullName,
    this.phone,
    this.avatarUrl,
    required this.status,
  });

  final String id;
  final String fullName;
  final String? phone;
  final String? avatarUrl;
  final String status;
}
