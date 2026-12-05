import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:resqfood/features/establishments/domain/establishment.dart';
import 'package:resqfood/features/establishments/presentation/establishment_view_model.dart';
import 'package:resqfood/features/establishments/presentation/my_establishments_screen.dart';
import 'package:resqfood/core/widgets/app_loading.dart';
import 'package:resqfood/core/widgets/app_error_state.dart';

import 'fake_establishment_repository.dart';

void main() {
  late FakeEstablishmentRepository repository;
  late EstablishmentViewModel vm;

  setUp(() {
    repository = FakeEstablishmentRepository();
    vm = EstablishmentViewModel(repository);
  });

  tearDown(() {
    vm.dispose();
  });

  Future<void> openScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: const MaterialApp(home: MyEstablishmentsScreen()),
      ),
    );
  }

  testWidgets('Muestra los establecimientos asignados', (tester) async {
    final date = DateTime(2026, 12, 5);

    repository.establishments.add(
      Establishment(
        id: 'est-1',
        name: 'Panaderia de prueba',
        description: 'Descripcion de prueba',
        address: 'Direccion de prueba',
        status: 'approved',
        createdAt: date,
        updatedAt: date,
      ),
    );

    await openScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text('Panaderia de prueba'), findsOneWidget);
    expect(find.text('Direccion de prueba'), findsOneWidget);
  });

  testWidgets('Muestra estado vacio', (tester) async {
    await openScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text('Sin establecimientos'), findsOneWidget);
  });

  testWidgets('Muestra carga y error del repositorio', (tester) async {
    repository.shouldFail = true;
    repository.delay = const Duration(seconds: 1);

    await openScreen(tester);
    await tester.pump();

    expect(find.byType(AppLoading), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(AppErrorState), findsOneWidget);
  });
}
