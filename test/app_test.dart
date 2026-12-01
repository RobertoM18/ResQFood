import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resqfood/app/app.dart';

void main() {
  testWidgets('Identidad y alcance inicial visibles', (tester) async {
    await tester.pumpWidget(const ResQFoodApp());
    await tester.pumpAndSettle();
    expect(find.text('ResQFood'), findsOneWidget);
    expect(find.textContaining('todavía no están disponibles'), findsOneWidget);
  });
  testWidgets('Pantalla estrecha y texto ampliado', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const ResQFoodApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.textContaining('todavía no están disponibles'),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.textContaining('todavía no están disponibles').hitTestable(),
      findsOneWidget,
    );
  });
}
