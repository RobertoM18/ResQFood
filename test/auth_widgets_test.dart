import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resqfood/features/auth/presentation/auth_view_model.dart';
import 'package:resqfood/features/auth/presentation/auth_form_screen.dart';
import 'package:resqfood/features/auth/presentation/profile_screen.dart';
import 'package:resqfood/features/auth/data/supabase_auth_repository.dart';
import 'package:resqfood/app/router/app_router.dart';
import 'package:resqfood/core/theme/app_theme.dart';

import 'auth_test.dart' show FakeAuthSource, profileRow;

void main() {
  testWidgets(
    'Rutas privadas no se dibujan durante comprobación o sin sesión',
    (tester) async {
      final source = FakeAuthSource();
      final vm = AuthViewModel(SupabaseAuthRepository(source));
      final router = createAppRouter(
        auth: vm,
        initialLocation: '/account/admin',
      );
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: vm,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
      expect(find.byType(ProfileScreen), findsNothing);
      await vm.initialize();
      await tester.pumpAndSettle();
      expect(find.text('Entrar'), findsOneWidget);
      expect(find.byType(ProfileScreen), findsNothing);
      await tester.pumpWidget(const SizedBox());
      router.dispose();
      vm.dispose();
    },
  );
  for (final width in [320.0, 600.0, 1280.0]) {
    testWidgets('Formularios y perfil sin overflow a $width texto 2x', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final source = FakeAuthSource();
      final vm = AuthViewModel(SupabaseAuthRepository(source));
      await vm.initialize();
      for (final kind in AuthFormKind.values) {
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: vm,
            child: MaterialApp(
              theme: AppTheme.light,
              home: AuthFormScreen(key: ValueKey(kind), kind: kind),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (kind == AuthFormKind.login) {
          expect(
            tester.widget<AppBar>(find.byType(AppBar)).centerTitle,
            isTrue,
          );
          expect(
            tester
                .widget<Text>(find.text('Bienvenido de nuevo a ResQFood.'))
                .textAlign,
            TextAlign.center,
          );
        }
      }
      source.row = profileRow();
      await vm.refresh();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: vm,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.widget<AppBar>(find.byType(AppBar)).centerTitle, isTrue);
      expect(
        tester
            .widget<Text>(find.text('Acceso autorizado: consumidor'))
            .textAlign,
        TextAlign.center,
      );
      await tester.pumpWidget(const SizedBox());
      vm.dispose();
    });
  }
  testWidgets('Registro vacío valida y no llama al backend', (tester) async {
    final source = FakeAuthSource();
    final vm = AuthViewModel(SupabaseAuthRepository(source));
    await vm.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: MaterialApp(
          home: const AuthFormScreen(kind: AuthFormKind.register),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Crear cuenta'));
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();
    expect(source.receivedPassword, isNull);
    expect(find.text('Ingresa tu nombre.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    vm.dispose();
  });
}
