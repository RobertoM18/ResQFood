/// Representa una oferta comercial (oferta de producto).
/// - [id]: UUID único de la oferta.
/// - [product_id]: ID del producto ofertado (foreign key a products).
/// - [initial_quantity]: Cantidad inicial (total disponible al publicarse).
/// - [available_quantity]: Cantidad disponible para reserva.
/// - [offer_price]: Precio por unidad en esta oferta.
/// - [minimum_price]: Precio mínimo garantizado de venta.
/// - [pickup_start]: Hora mínima de retiro (timestamptz).
/// - [pickup_end]: Hora máxima de retiro (timestamptz).
/// - [consumption_deadline]: Límite obligatorio de consumo (timestamptz).
/// - [status]: Estado activo/inactivo del servidor.
class Offer {
  const Offer({
    required this.id,
    required this.productId,
    required this.initialQuantity,
    required this.availableQuantity,
    required this.offerPrice,
    required this.minimumPrice,
    required this.pickupStart,
    required this.pickupEnd,
    required this.consumptionDeadline,
    required this.status,
    this.dynamicDiscountEnabled = false,
  });

  final String id;
  final String productId;
  final int initialQuantity;
  final int availableQuantity;
  final double offerPrice;
  final double minimumPrice;
  final DateTime pickupStart;
  final DateTime pickupEnd;
  final DateTime consumptionDeadline;
  final bool dynamicDiscountEnabled;
  final String status; // 'active' | 'inactive'

  bool get isActive => status == 'active';

  /// Calcula el precio total para una cantidad específica.
  double totalPrice(int quantity) => offerPrice * quantity;

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      initialQuantity: (json['initial_quantity'] as num).toInt(),
      availableQuantity: (json['available_quantity'] as num).toInt(),
      offerPrice: ((json['offer_price'] as num).toDouble()),
      minimumPrice: ((json['minimum_price'] as num).toDouble()),
      pickupStart: DateTime.parse(json['pickup_start'] as String),
      pickupEnd: DateTime.parse(json['pickup_end'] as String),
      consumptionDeadline: DateTime.parse(
        json['consumption_deadline'] as String,
      ),
      status: json['status'] as String,
      dynamicDiscountEnabled: json['dynamic_discount_enabled'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'initial_quantity': initialQuantity,
      'available_quantity': availableQuantity,
      'offer_price': offerPrice,
      'minimum_price': minimumPrice,
      'pickup_start': pickupStart.toIso8601String(),
      'pickup_end': pickupEnd.toIso8601String(),
      'consumption_deadline': consumptionDeadline.toIso8601String(),
      'status': status,
      'dynamic_discount_enabled': dynamicDiscountEnabled,
    };
  }
}

/// Representa un ítem en una reserva (cantidad de unidades de una oferta).
class ReservationItem {
  const ReservationItem({
    required this.reservationId,
    required this.offerId,
    required this.quantity,
    required this.originalUnitPrice, // Precio original del producto
    required this.unitPrice, // Precio actual de la oferta
    required this.allergensSnapshot,
    required this.storageConditionsSnapshot,
  });

  final String reservationId;
  final String offerId;
  final int quantity;
  final double originalUnitPrice;
  final double unitPrice;
  final String allergensSnapshot; // Copia de alergénos en el momento de reserva
  final String
  storageConditionsSnapshot; // Copia de condiciones de almacenamiento

  factory ReservationItem.fromJson(Map<String, dynamic> json) {
    return ReservationItem(
      reservationId: json['reservation_id'] as String,
      offerId: json['offer_id'] as String,
      quantity: (json['quantity'] as num).toInt(),
      originalUnitPrice: ((json['original_unit_price'] as num).toDouble()),
      unitPrice: ((json['unit_price'] as num).toDouble()),
      allergensSnapshot: json['allergens_snapshot'] as String,
      storageConditionsSnapshot: json['storage_conditions_snapshot'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reservation_id': reservationId,
      'offer_id': offerId,
      'quantity': quantity,
      'original_unit_price': originalUnitPrice,
      'unit_price': unitPrice,
      'allergens_snapshot': allergensSnapshot,
      'storage_conditions_snapshot': storageConditionsSnapshot,
    };
  }
}
