import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:resqfood/main.dart' as app;
import 'package:resqfood/core/widgets/app_error_state.dart';

const offerId = 'd0000000-0000-4000-8000-000000000034';
Future<void> until(
  WidgetTester tester,
  bool Function() done,
  String step,
) async {
  final deadline = DateTime.now().add(const Duration(seconds: 70));
  while (!done() && DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 250));
  }
  expect(done(), isTrue, reason: step);
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> field(WidgetTester tester, String label, String value) async {
  final finder = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
}

GoRouter router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first));
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Real Chrome journey against development Supabase', (
    tester,
  ) async {
    expect(const String.fromEnvironment('APP_ENV'), 'development');
    expect(
      const String.fromEnvironment('SUPABASE_URL'),
      'https://zdfvzywralbmaxltmtio.supabase.co',
    );
    final mode = Uri.base.queryParameters['qa_mode'];
    app.main();
    if (mode == 'offline') {
      await until(
        tester,
        () => find.byType(AppErrorState).evaluate().isNotEmpty,
        'real blocked network error',
      );
      debugPrint('QA_NETWORK_ERROR_VISIBLE');
      // The host driver restores network and presses the real retry button.
      await until(
        tester,
        () => find.text('Crear cuenta').evaluate().isNotEmpty,
        'retry after network recovery',
      );
      expect(find.byType(AppErrorState), findsNothing);
      debugPrint('QA_NETWORK_RETRY_OK');
      return;
    }
    if (mode == 'reload') {
      await until(
        tester,
        () => find.text('Crear cuenta').evaluate().isNotEmpty,
        'welcome after browser reload',
      );
      expect(Supabase.instance.client.auth.currentSession, isNull);
      router(tester).go('/reservations');
      await until(
        tester,
        () => find.text('Entrar').evaluate().isNotEmpty,
        'private route blocked after reload',
      );
      expect(find.byType(NavigationBar), findsNothing);
      debugPrint('QA_BROWSER_RELOAD_CLEARS_SESSION_OK');
      return;
    }
    await until(
      tester,
      () =>
          find.text('Crear cuenta').evaluate().isNotEmpty ||
          find.byType(NavigationBar).evaluate().isNotEmpty,
      'startup',
    );
    final client = Supabase.instance.client;
    {
      expect(
        client.auth.currentSession,
        isNull,
        reason: 'Use a dedicated Chrome session without an existing user',
      );
      final nonce = DateTime.now().microsecondsSinceEpoch;
      final email = 'qa-e2e-$nonce@example.com';
      final random = Random.secure();
      final password =
          'Qa!${List.generate(24, (_) => random.nextInt(36).toRadixString(36)).join()}A7';
      await tap(tester, find.text('Crear cuenta'));
      await until(
        tester,
        () => find.text('Nombre').evaluate().isNotEmpty,
        'register form',
      );
      await field(tester, 'Nombre', 'QA recorrido Chrome');
      await field(tester, 'Correo electrónico', email);
      await field(tester, 'Nueva contraseña', password);
      await field(tester, 'Confirma la contraseña', password);
      await tap(tester, find.text('Crear cuenta'));
      await until(
        tester,
        () => find.byType(NavigationBar).evaluate().isNotEmpty,
        'real signup',
      );
      debugPrint('QA_SIGNUP_OK');
      await tap(tester, find.byTooltip('Mi perfil'));
      await tap(tester, find.text('Cerrar sesión'));
      await until(
        tester,
        () => find.text('Entrar').evaluate().isNotEmpty,
        'logout',
      );
      await field(tester, 'Correo electrónico', email);
      await field(tester, 'Contraseña', password);
      await tap(tester, find.text('Entrar'));
      await until(
        tester,
        () => find.byType(NavigationBar).evaluate().isNotEmpty,
        'real login',
      );
      debugPrint('QA_LOGIN_OK');
      await tap(tester, find.byTooltip('Establecimientos'));
      await until(
        tester,
        () => find.text('[DEMO] Panadería Amanecer').evaluate().isNotEmpty,
        'remote establishments',
      );
      await tap(tester, find.byTooltip('Productos'));
      await until(
        tester,
        () => find.text('[DEMO] Pan integral').evaluate().isNotEmpty,
        'remote products',
      );
      debugPrint('QA_MASTERS_OK');
      router(tester).go('/reserve/$offerId');
      await until(
        tester,
        () => find.byType(CheckboxListTile).evaluate().isNotEmpty,
        'offer checkout',
      );
      await tap(tester, find.byType(CheckboxListTile));
      await tap(tester, find.text('Revisar reserva'));
      await tap(tester, find.text('Confirmar reserva'));
      await until(
        tester,
        () =>
            router(tester).routeInformationProvider.value.uri.path
                .startsWith('/reservations/'),
        'reservation created',
      );
      final result = await client.rpc('get_my_reservations') as Map;
      final rows = result['reservations'] as List;
      expect(rows, hasLength(1));
      expect(rows.first['status'], 'confirmed');
      final id = rows.first['id'] as String;
      expect((rows.first['items'] as List).first['offer_id'], offerId);
      await tap(tester, find.byTooltip('Mis reservas'));
      await until(
        tester,
        () => find.text('Confirmada').evaluate().isNotEmpty,
        'fresh history',
      );
      debugPrint('QA_RESERVATION_OK id=$id');
      debugPrint('QA_FRESH_REMOTE_HISTORY_OK');
      router(tester).go('/reservations/$id');
      await until(
        tester,
        () => find.text('Cancelar reserva').evaluate().isNotEmpty,
        'cancellable detail',
      );
      await tap(tester, find.text('Cancelar reserva'));
      await tap(tester, find.widgetWithText(TextButton, 'Cancelar reserva'));
      await until(
        tester,
        () => find.text('Cancelada').evaluate().isNotEmpty,
        'cancelled receipt',
      );
      final refreshed =
          await client.rpc('get_my_reservations', params: {'p_id': id}) as Map;
      expect((refreshed['reservations'] as List).first['status'], 'cancelled');
      await tap(tester, find.byTooltip('Mi perfil'));
      await tap(tester, find.text('Cerrar sesión'));
      await until(
        tester,
        () => find.text('Entrar').evaluate().isNotEmpty,
        'final logout',
      );
      expect(client.auth.currentSession, isNull);
      router(tester).go('/reservations');
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Entrar'), findsOneWidget);
      debugPrint('QA_CANCEL_LOGOUT_PROTECTED_ROUTE_OK');
      await field(tester, 'Correo electrónico', email);
      await field(tester, 'Contraseña', password);
      await tap(tester, find.text('Entrar'));
      await until(
        tester,
        () => find.byType(NavigationBar).evaluate().isNotEmpty,
        'signed in before real reload',
      );
      debugPrint('QA_SIGNED_IN_BEFORE_RELOAD');
    }
  }, timeout: const Timeout(Duration(minutes: 8)));
}
