class ImpactSummary {
  const ImpactSummary({
    required this.rescuedUnits,
    required this.deliveredReservations,
    required this.savings,
    required this.revenue,
  });

  final int rescuedUnits;
  final int deliveredReservations;
  final double savings;
  final double revenue;
}
