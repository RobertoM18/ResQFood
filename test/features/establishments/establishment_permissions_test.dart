import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:resqfood/features/auth/presentation/auth_view_model.dart';
import 'package:resqfood/features/auth/data/supabase_auth_repository.dart';
import 'package:resqfood/features/establishments/domain/establishment.dart';
import 'package:resqfood/features/establishments/presentation/establishment_view_model.dart';
import 'package:resqfood/features/establishments/presentation/establishment_detail_screen.dart';

import '../../auth_test.dart' show FakeAuthSource, profileRow;
import 'fake_establishment_repository.dart';

void main() {
  for (final role in EstablishmentRole.values) {
    testWidgets('Permisos de edicion para ${role.name}', (tester) async {
      final date = DateTime(2026, 12, 5);

      final source = FakeAuthSource()..row = profileRow(member: true);

      final auth = AuthViewModel(SupabaseAuthRepository(source));

      await auth.initialize();

      final repository = FakeEstablishmentRepository();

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

      repository.memberships.add(
        EstablishmentMember(
          establishmentId: 'est-1',
          userId: 'test-user',
          role: role,
          createdAt: date,
        ),
      );

      final vm = EstablishmentViewModel(repository);

      addTearDown(auth.dispose);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: vm),
          ],
          child: const MaterialApp(
            home: EstablishmentDetailScreen(establishmentId: 'est-1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Panaderia de prueba'), findsOneWidget);

      final editButton = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) => widget is IconButton && widget.tooltip == 'Editar perfil',
        ),
      );

      final canEdit =
          role == EstablishmentRole.owner || role == EstablishmentRole.manager;

      expect(editButton.onPressed != null, canEdit);

      final editFormButton = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Editar perfil'),
      );

      expect(editFormButton.onPressed != null, canEdit);

      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
    });
  }
}
