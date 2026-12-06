import 'package:flutter/foundation.dart';

import '../domain/establishment.dart';
import '../domain/establishment_repository.dart';
import '../../../core/errors/app_failure.dart';

class EstablishmentViewModel extends ChangeNotifier {
  EstablishmentViewModel(this._repository);

  final EstablishmentRepository _repository;

  List<Establishment> _establishments = [];
  Establishment? _selectedEstablishment;
  List<EstablishmentMember> _members = [];

  AppFailure? _failure;
  String? _successMessage;

  bool _disposed = false;
  bool _isUpdating = false;

  int _activeOperations = 0;
  int _contextVersion = 0;
  int _detailRequest = 0;
  int _membersRequest = 0;
  int _listRequest = 0;

  String? _currentEstablishmentId;

  List<Establishment> get establishments => _establishments;
  Establishment? get selectedEstablishment => _selectedEstablishment;
  List<EstablishmentMember> get members => _members;
  bool get isLoading => _activeOperations > 0;
  AppFailure? get failure => _failure;
  String? get successMessage => _successMessage;

  bool canEdit(String userId, String establishmentId) {
    return _members.any(
      (member) =>
          member.userId == userId &&
          member.establishmentId == establishmentId &&
          (member.role == EstablishmentRole.owner ||
              member.role == EstablishmentRole.manager),
    );
  }

  Future<void> loadMyEstablishments() async {
    if (_disposed) return;

    final request = ++_listRequest;
    _beginOperation();

    try {
      final result = await _repository.myEstablishments();

      if (!_disposed && request == _listRequest) {
        _establishments = result;
      }
    } catch (error) {
      if (!_disposed && request == _listRequest) {
        _establishments = [];
        _setFailure(error);
      }
    } finally {
      _endOperation();
    }
  }

  Future<void> loadEstablishment(String id) async {
    if (_disposed) return;

    _prepareContext(id);
    final version = _contextVersion;
    final request = ++_detailRequest;

    _selectedEstablishment = null;
    _beginOperation();

    try {
      final result = await _repository.establishment(id);

      if (_isCurrentContext(id, version) && request == _detailRequest) {
        _selectedEstablishment = result;
      }
    } catch (error) {
      if (_isCurrentContext(id, version) && request == _detailRequest) {
        _selectedEstablishment = null;
        _setFailure(error);
      }
    } finally {
      _endOperation();
    }
  }

  Future<void> loadMembers(String establishmentId) async {
    if (_disposed) return;

    _prepareContext(establishmentId);
    final version = _contextVersion;
    final request = ++_membersRequest;

    _members = [];
    _beginOperation();

    try {
      final result = await _repository.members(establishmentId);

      if (_isCurrentContext(establishmentId, version) &&
          request == _membersRequest) {
        _members = result;
      }
    } catch (error) {
      if (_isCurrentContext(establishmentId, version) &&
          request == _membersRequest) {
        _members = [];
        _setFailure(error);
      }
    } finally {
      _endOperation();
    }
  }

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
    if (_disposed || _isUpdating) return;

    _prepareContext(id);
    final version = _contextVersion;

    _isUpdating = true;
    _beginOperation();

    try {
      await _repository.updateEstablishment(
        id: id,
        name: name,
        description: description,
        address: address,
        phone: phone,
        imageUrl: imageUrl,
        latitude: latitude,
        longitude: longitude,
      );

      if (!_isCurrentContext(id, version)) return;

      final request = ++_detailRequest;
      final result = await _repository.establishment(id);

      if (_isCurrentContext(id, version) && request == _detailRequest) {
        _selectedEstablishment = result;
        _successMessage = 'Establecimiento actualizado correctamente.';
      }
    } catch (error) {
      if (_isCurrentContext(id, version)) {
        _setFailure(error);
      }
    } finally {
      _isUpdating = false;
      _endOperation();
    }
  }

  void _prepareContext(String id) {
    if (_currentEstablishmentId != id) {
      _currentEstablishmentId = id;
      _contextVersion++;
      _selectedEstablishment = null;
      _members = [];
      _failure = null;
      _successMessage = null;
    }
  }

  bool _isCurrentContext(String id, int version) {
    return !_disposed &&
        _currentEstablishmentId == id &&
        _contextVersion == version;
  }

  void clearEstablishmentContext() {
    _contextVersion++;
    _currentEstablishmentId = null;
    _selectedEstablishment = null;
    _members = [];
    notifyListenersSafe();
  }

  void _beginOperation() {
    if (_activeOperations == 0) {
      _failure = null;
      _successMessage = null;
    }

    _activeOperations++;
    notifyListenersSafe();
  }

  void _endOperation() {
    if (_activeOperations > 0) {
      _activeOperations--;
    }
    notifyListenersSafe();
  }

  void clearMessages() {
    _failure = null;
    _successMessage = null;
    notifyListenersSafe();
  }

  void _setFailure(Object error) {
    if (_disposed) return;

    if (error is AppException) {
      _failure = error.failure;
    } else {
      _failure = AppFailure.from(error);
    }

    notifyListenersSafe();
  }

  void notifyListenersSafe() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
