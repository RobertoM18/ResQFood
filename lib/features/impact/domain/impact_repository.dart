import 'impact_summary.dart';

abstract interface class ImpactRepository {
  Future<ImpactSummary> consumerImpact();
  Future<ImpactSummary> businessImpact(String establishmentId);
}
