import 'package:flutter/foundation.dart';

import '../../core/errors/app_failure.dart';
import '../../core/services/app_initializer.dart';

enum StartupStatus { loading, ready, error }

class StartupViewModel extends ChangeNotifier {
  StartupViewModel(this._initializer);
  final AppInitializer _initializer;
  StartupStatus status = StartupStatus.loading;
  AppFailure? failure;
  bool _running = false;
  bool _disposed = false;

  Future<void> initialize() async {
    if (_running || _disposed) return;
    _running = true;
    status = StartupStatus.loading;
    failure = null;
    notifyListeners();
    try {
      await _initializer.initialize();
      if (!_disposed) status = StartupStatus.ready;
    } catch (error) {
      if (!_disposed) {
        failure = AppFailure.from(error);
        status = StartupStatus.error;
      }
    } finally {
      _running = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
