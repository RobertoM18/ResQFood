class ImpactSummary {
  const ImpactSummary({
    required this.rescuedUnits,
    required this.deliveredReservations,
    required this.savings,
    required this.revenue,
    this.exhaustedOffers = 0,
    this.uncollectedReservations = 0,
  });

  final int rescuedUnits;
  final int deliveredReservations;
  final double savings;
  final double revenue;
  final int exhaustedOffers;
  final int uncollectedReservations;
}
