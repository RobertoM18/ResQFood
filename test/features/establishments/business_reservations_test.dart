import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resqfood/features/establishments/domain/business_reservation.dart';
import 'package:resqfood/features/establishments/domain/business_reservation_repository.dart';
import 'package:resqfood/features/establishments/presentation/business_reservation_view_model.dart';
import 'package:resqfood/features/establishments/presentation/business_reservations_screen.dart';

final start = DateTime.utc(2026, 12, 6, 12);
final end = start.add(const Duration(hours: 1));
BusinessReservation reservation({
  String status = 'confirmed',
  bool ready = false,
}) => BusinessReservation(
  id: '12345678-1234-4123-8123-123456789012',
  establishmentId: 'shop',
  status: status,
  total: 5,
  pickupStart: start,
  pickupEnd: end,
  createdAt: start.subtract(const Duration(days: 1)),
  readyAt: ready ? start : null,
);

class FakeReservations implements BusinessReservationRepository {
  FakeReservations(this.rows);
  final List<BusinessReservation> rows;
  int changes = 0, deliveries = 0;
  @override
  Future<bool> canManage(String id) async => true;
  @override
  Future<List<BusinessReservation>> listReservations(String id) async => rows;
  @override
  Future<void> changeReservation(
    String id,
    String reservationId,
    bool cancel,
  ) async {
    changes++;
  }

  @override
  Future<void> confirmDelivery(
    String id,
    String reservationId,
    String code,
  ) async {
    deliveries++;
  }
}

void main() {
  test('expiration overrides preparation at the exact boundary, not terminal states', () {
    for (final ready in [false, true]) {
      final r = reservation(ready: ready);
      expect(
        r.statusAt(end.subtract(const Duration(microseconds: 1))),
        ready ? 'ready' : 'confirmed',
      );
      expect(r.statusAt(end), 'expired');
      expect(r.canManageAt(end), isFalse);
      expect(r.canDeliverAt(end), isFalse);
    }
    for (final status in ['cancelled', 'delivered']) {
      expect(reservation(status: status, ready: true).statusAt(end), status);
    }
    expect(
      reservation().canDeliverAt(
        start.subtract(const Duration(microseconds: 1)),
      ),
      isFalse,
    );
    expect(reservation().canDeliverAt(start), isTrue);
  });

  test('expired dialog cannot send a mutation; active actions still reach repository', () async {
    var clock = start;
    final r = reservation();
    final repo = FakeReservations([r]);
    final vm = BusinessReservationViewModel(repo, clock: () => clock);
    addTearDown(vm.dispose);
    await vm.load('shop');
    expect(await vm.changeStatus('shop', r, false), isTrue);
    expect(await vm.deliver('shop', r, r.id), isTrue);
    clock = end;
    expect(await vm.changeStatus('shop', r, false), isFalse);
    expect(await vm.changeStatus('shop', r, true), isFalse);
    expect(await vm.deliver('shop', r, r.id), isFalse);
    expect(repo.changes, 1);
    expect(repo.deliveries, 1);
  });

  testWidgets('open screen expires automatically and removes all actions', (
    tester,
  ) async {
    var clock = end.subtract(const Duration(seconds: 1));
    final vm = BusinessReservationViewModel(
      FakeReservations([reservation(ready: true)]),
      clock: () => clock,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => vm,
        child: const MaterialApp(
          home: BusinessReservationsScreen(establishmentId: 'shop'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Estado: Lista para retirar'), findsOneWidget);
    expect(find.text('Cancelar reserva'), findsOneWidget);
    clock = end;
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Estado: Expirada'), findsOneWidget);
    for (final label in [
      'Marcar como lista',
      'Cancelar reserva',
      'Escanear QR',
      'Confirmar entrega',
    ]) {
      expect(find.text(label), findsNothing);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'delivery stays disabled before pickup and enables at its start',
    (tester) async {
      var clock = start.subtract(const Duration(seconds: 1));
      final vm = BusinessReservationViewModel(
        FakeReservations([reservation()]),
        clock: () => clock,
      );
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => vm,
          child: const MaterialApp(
            home: BusinessReservationsScreen(establishmentId: 'shop'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = find.widgetWithText(FilledButton, 'Confirmar entrega');
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      clock = start;
      await tester.pump(const Duration(seconds: 1));
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
