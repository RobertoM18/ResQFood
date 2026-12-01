import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resqfood/app/app.dart';
import 'package:resqfood/app/router/app_router.dart';
import 'package:resqfood/app/providers/startup_view_model.dart';
import 'package:resqfood/core/services/app_initializer.dart';
import 'package:resqfood/core/errors/app_failure.dart';
import 'package:resqfood/core/theme/app_theme.dart';
import 'package:resqfood/core/widgets/app_button.dart';
import 'package:resqfood/core/widgets/app_text_field.dart';
import 'package:resqfood/core/widgets/app_scaffold.dart';
import 'package:resqfood/core/widgets/app_empty_state.dart';
import 'package:resqfood/core/widgets/app_error_state.dart';
import 'package:resqfood/core/widgets/app_loading.dart';
import 'package:resqfood/core/widgets/network_image_placeholder.dart';
import 'package:resqfood/core/widgets/price_display.dart';
import 'package:resqfood/core/widgets/section_header.dart';
import 'package:resqfood/core/utils/form_validators.dart';

class RetryInitializer extends AppInitializer {
  int attempts = 0;
  @override
  Future<void> initialize() async {
    if (++attempts == 1) throw TimeoutException('private details');
  }
}

class PendingInitializer extends AppInitializer {
  final pending = Completer<void>();
  @override
  Future<void> initialize() => pending.future;
}

void main() {
  testWidgets('Navegación y recuperación de ruta desconocida', (tester) async {
    final router = createAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(ResQFoodApp(router: router));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Conoce ResQFood'));
    await tester.tap(find.text('Conoce ResQFood'));
    await tester.pumpAndSettle();
    expect(find.text('Nuestro propósito'), findsOneWidget);
    await tester.tap(find.text('Volver al inicio'));
    await tester.pumpAndSettle();
    expect(find.text('ResQFood'), findsOneWidget);
    router.go('/missing');
    await tester.pumpAndSettle();
    expect(find.text('Página no encontrada'), findsOneWidget);
    await tester.tap(find.text('Volver al inicio'));
    await tester.pumpAndSettle();
    expect(find.text('ResQFood'), findsOneWidget);
  });

  testWidgets('Arranque fallido permite reintentar sin revelar detalles', (
    tester,
  ) async {
    await tester.pumpWidget(ResQFoodApp(initializer: RetryInitializer()));
    await tester.pumpAndSettle();
    expect(find.textContaining('La conexión tardó'), findsOneWidget);
    expect(find.textContaining('private details'), findsNothing);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('ResQFood'), findsOneWidget);
  });

  test(
    'Inicialización evita duplicados y notificaciones tras dispose',
    () async {
      final initializer = PendingInitializer();
      final vm = StartupViewModel(initializer);
      final first = vm.initialize();
      await vm.initialize();
      vm.dispose();
      initializer.pending.complete();
      await first;
    },
  );

  testWidgets('Formulario valida y botón ocupado bloquea pulsaciones', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AppScaffold(
          child: Form(
            key: form,
            child: Column(
              children: [
                AppTextField(
                  label: 'Nombre',
                  validator: FormValidators.requiredText,
                ),
                AppButton(
                  label: 'Guardar',
                  isLoading: true,
                  onPressed: () => taps++,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(form.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Este campo es obligatorio.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Roberto');
    expect(form.currentState!.validate(), isTrue);
    await tester.tap(find.byType(FilledButton));
    expect(taps, 0);
  });

  for (final width in [320.0, 600.0, 1280.0]) {
    testWidgets('Componentes a ancho $width con texto 2x', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: AppScaffold(
            child: Column(
              children: [
                const SectionHeader(
                  title: 'Alimentos con una nueva oportunidad',
                  subtitle: 'Texto accesible',
                ),
                const AppTextField(label: 'Nombre del establecimiento'),
                AppButton(
                  label: 'Una acción con una etiqueta larga',
                  onPressed: () {},
                ),
                const AppLoading(),
                const AppEmptyState(
                  title: 'Sin resultados',
                  message: 'Vuelve a consultar más adelante.',
                ),
                AppErrorState(
                  failure: const AppFailure(
                    FailureKind.network,
                    'Revisa tu conexión.',
                  ),
                  onRetry: () {},
                ),
                const PriceDisplay(
                  priceInCents: 250,
                  originalPriceInCents: 500,
                ),
                const NetworkImagePlaceholder(
                  url: null,
                  semanticLabel: 'Producto',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.ensureVisible(find.byType(NetworkImagePlaceholder));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      expect(find.text('\$2.50'), findsOneWidget);
    });
  }
}
