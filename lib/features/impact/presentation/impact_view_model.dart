import 'package:flutter/foundation.dart';

import '../domain/impact_summary.dart';
import '../domain/impact_repository.dart';

class ImpactViewModel extends ChangeNotifier {
  ImpactViewModel(this.repository);

  final ImpactRepository repository;

  ImpactSummary? summary;
  bool isLoading = false;
  String? errorMessage;
  bool _disposed = false;

  Future<void> load({String? establishmentId}) async {
    if (_disposed || isLoading) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      summary = establishmentId == null
          ? await repository.consumerImpact()
          : await repository.businessImpact(establishmentId);
    } catch (_) {
      errorMessage = 'No se pudieron cargar las estadisticas.';
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
