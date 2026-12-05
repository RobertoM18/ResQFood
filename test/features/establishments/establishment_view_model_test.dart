import 'package:flutter_test/flutter_test.dart';
import 'package:resqfood/features/establishments/domain/establishment.dart';
import 'package:resqfood/features/establishments/presentation/establishment_view_model.dart';

import 'fake_establishment_repository.dart';

void main() {
  late FakeEstablishmentRepository repository;
  late EstablishmentViewModel vm;

  final date = DateTime(2026, 12, 5);

  setUp(() {
    repository = FakeEstablishmentRepository();

    repository.establishments.add(
      Establishment(
        id: 'est-1',
        name: 'Panaderia de prueba',
        description: 'Establecimiento de prueba',
        address: 'Direccion original',
        status: 'approved',
        createdAt: date,
        updatedAt: date,
      ),
    );

    repository.memberships.addAll([
      EstablishmentMember(
        establishmentId: 'est-1',
        userId: 'owner-1',
        role: EstablishmentRole.owner,
        createdAt: date,
      ),
      EstablishmentMember(
        establishmentId: 'est-1',
        userId: 'manager-1',
        role: EstablishmentRole.manager,
        createdAt: date,
      ),
      EstablishmentMember(
        establishmentId: 'est-1',
        userId: 'staff-1',
        role: EstablishmentRole.staff,
        createdAt: date,
      ),
    ]);

    vm = EstablishmentViewModel(repository);
  });

  tearDown(() {
    vm.dispose();
  });

  test('Carga establecimientos correctamente', () async {
    await vm.loadMyEstablishments();

    expect(vm.establishments.length, 1);
    expect(vm.failure, isNull);
    expect(vm.isLoading, isFalse);
  });

  test('Carga el detalle del establecimiento', () async {
    await vm.loadEstablishment('est-1');

    expect(vm.selectedEstablishment?.id, 'est-1');
    expect(vm.failure, isNull);
  });

  test('Owner puede editar', () async {
    await vm.loadMembers('est-1');

    expect(vm.canEdit('owner-1', 'est-1'), isTrue);
  });

  test('Manager puede editar', () async {
    await vm.loadMembers('est-1');

    expect(vm.canEdit('manager-1', 'est-1'), isTrue);
  });

  test('Staff no puede editar', () async {
    await vm.loadMembers('est-1');

    expect(vm.canEdit('staff-1', 'est-1'), isFalse);
  });

  test('No reutiliza permisos de otro establecimiento', () async {
    await vm.loadMembers('est-1');

    expect(vm.canEdit('owner-1', 'est-2'), isFalse);
  });

  test('Usuario sin membresia no puede editar', () async {
    await vm.loadMembers('est-1');

    expect(vm.canEdit('consumer-1', 'est-1'), isFalse);
  });

  test('Controla errores del repositorio', () async {
    repository.shouldFail = true;

    await vm.loadMyEstablishments();

    expect(vm.failure, isNotNull);
    expect(vm.isLoading, isFalse);
  });

  test('Actualiza los datos del establecimiento', () async {
    await vm.updateEstablishment(
      id: 'est-1',
      name: 'Panaderia actualizada',
      description: 'Descripcion actualizada',
      address: 'Nueva direccion',
    );

    expect(vm.selectedEstablishment?.address, 'Nueva direccion');
    expect(vm.successMessage, isNotNull);
    expect(vm.failure, isNull);
  });

  test('Evita guardados duplicados', () async {
    repository.delay = const Duration(milliseconds: 50);

    Future<void> save() => vm.updateEstablishment(
      id: 'est-1',
      name: 'Panaderia',
      description: 'Descripcion',
      address: 'Direccion',
    );

    await Future.wait([save(), save()]);

    expect(repository.updateCalls, 1);
    expect(vm.isLoading, isFalse);
  });

  test('Controla cargas simultaneas', () async {
    final detail = vm.loadEstablishment('est-1');
    final members = vm.loadMembers('est-1');

    expect(vm.isLoading, isTrue);

    await Future.wait([detail, members]);

    expect(vm.isLoading, isFalse);
    expect(vm.selectedEstablishment?.id, 'est-1');
    expect(vm.members.length, 3);
  });
  test('Descarta datos de establecimientos anteriores', () async {
    await vm.loadEstablishment('est-1');
    await vm.loadMembers('est-1');

    await vm.loadEstablishment('est-2');

    expect(vm.selectedEstablishment, isNull);
    expect(vm.members, isEmpty);
    expect(vm.canEdit('owner-1', 'est-1'), isFalse);
  });

  test('Descarta respuestas asincronas obsoletas', () async {
    repository.delay = const Duration(milliseconds: 50);

    final previous = vm.loadEstablishment('est-1');
    final current = vm.loadEstablishment('est-2');

    await Future.wait([previous, current]);

    expect(vm.selectedEstablishment, isNull);
    expect(vm.isLoading, isFalse);
  });

  test('No notifica despues de dispose', () async {
    final isolatedVm = EstablishmentViewModel(repository);

    repository.delay = const Duration(milliseconds: 50);

    final pending = isolatedVm.loadEstablishment('est-1');

    isolatedVm.dispose();

    await expectLater(pending, completes);
  });
}
