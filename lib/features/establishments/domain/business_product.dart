class BusinessProduct {
  const BusinessProduct({
    required this.id,
    required this.establishmentId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.allergens,
    required this.storageConditions,
    required this.status,
    this.imageUrl,
  });

  final String id;
  final String establishmentId;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final String allergens;
  final String storageConditions;
  final String status;
  final String? imageUrl;

  bool get isActive => status == 'active';

  factory BusinessProduct.fromJson(Map<String, dynamic> json) {
    return BusinessProduct(
      id: json['id'] as String,
      establishmentId: json['establishment_id'] as String,
      categoryId: json['category_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['original_price'] as num).toDouble(),
      allergens: json['allergens'] as String,
      storageConditions: json['storage_conditions'] as String,
      status: json['status'] as String,
      imageUrl: json['image_url'] as String?,
    );
  }
}

class BusinessCategory {
  const BusinessCategory({required this.id, required this.name});

  final String id;
  final String name;

  factory BusinessCategory.fromJson(Map<String, dynamic> json) {
    return BusinessCategory(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
}
