class BusinessReservation {
  const BusinessReservation({
    required this.id,
    required this.establishmentId,
    required this.status,
    required this.total,
    required this.pickupStart,
    required this.pickupEnd,
    required this.createdAt,
    this.readyAt,
  });

  final String id;
  final String establishmentId;
  final String status;
  final double total;
  final DateTime pickupStart;
  final DateTime pickupEnd;
  final DateTime createdAt;
  final DateTime? readyAt;

  bool get isConfirmed => status == 'confirmed';

  factory BusinessReservation.fromJson(Map<String, dynamic> json) {
    return BusinessReservation(
      id: json['id'] as String,
      readyAt: DateTime.tryParse(json['ready_at'].toString()),
      establishmentId: json['establishment_id'] as String,
      status: json['status'] as String,
      total: (json['total'] as num).toDouble(),
      pickupStart: DateTime.parse(json['pickup_start'] as String),
      pickupEnd: DateTime.parse(json['pickup_end'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
