import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:resqfood/app/app.dart';
import 'package:resqfood/features/auth/presentation/auth_view_model.dart';
import 'package:resqfood/features/auth/data/supabase_auth_repository.dart';
import 'package:resqfood/features/catalog/presentation/catalog_browse_screen.dart';

import 'auth_test.dart' show FakeAuthSource, profileRow;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:resqfood/core/theme/app_theme.dart';
import 'package:resqfood/core/errors/app_failure.dart';
import 'package:resqfood/features/catalog/data/remote_catalog_repository.dart';
import 'package:resqfood/features/reservations/data/reservation_data_source.dart';
import 'package:resqfood/features/reservations/data/remote_reservation_repository.dart';
import 'package:resqfood/features/reservations/domain/reservation.dart';
import 'package:resqfood/features/reservations/presentation/reservation_view_model.dart';
import 'package:resqfood/features/reservations/presentation/reservation_checkout_screen.dart';
import 'package:resqfood/features/reservations/presentation/reservation_screens.dart';
import 'package:resqfood/features/catalog/domain/catalog.dart';

import 'catalog_test.dart' show CatalogFixtureSource, fixtureId;

Map<String, dynamic> reservationRow({
  String status = 'confirmed',
  bool cancellable = true,
}) => {
  'id': fixtureId,
  'establishment_name': 'Establecimiento de prueba',
  'address': 'Dirección de prueba',
  'total': '12.90',
  'status': status,
  'created_at': '2030-01-01T00:00:00Z',
  'pickup_start': '2030-01-01T12:00:00Z',
  'pickup_end': '2030-01-01T14:00:00Z',
  'can_cancel': cancellable,
  'can_rotate_code': status == 'confirmed' || status == 'ready',
  'items': [
    {
      'name': 'Producto de prueba',
      'quantity': 2,
      'original_unit_price': '12.90',
      'unit_price': '6.45',
      'allergens': 'Contiene trigo y leche',
      'storage_conditions': 'Refrigerar a menos de 5 °C',
    },
  ],
};

class ReservationFixtureSource implements ReservationDataSource {
  final calls = <(String, Map<String, dynamic>)>[];
  List<Map<String, dynamic>> rows = [reservationRow()];
  Object? createError, actionError;
  Completer<Object?>? pending;
  @override
  Future<Object?> call(String function, Map<String, dynamic> parameters) async {
    calls.add((function, Map.of(parameters)));
    if (function == 'reserve_offer') {
      if (createError != null) throw createError!;
      return pending?.future ?? fixtureId;
    }
    if (function == 'get_my_reservations') {
      return {'reservations': rows, 'server_now': '2030-01-01T00:00:00Z'};
    }
    if (actionError != null) throw actionError!;
    if (function == 'cancel_reservation') {
      rows = [reservationRow(status: 'cancelled', cancellable: true)];
    }
    return null;
  }
}

void main() {
  testWidgets(
    'bottom navigation opens all destinations and disappears after logout',
    (tester) async {
      final authSource = FakeAuthSource()..row = profileRow();
      await tester.pumpWidget(
        AuthenticatedApp(
          factory: () => SupabaseAuthRepository(authSource),
          catalogFactory: () => RemoteCatalogRepository(CatalogFixtureSource()),
          reservationFactory: () =>
              RemoteReservationRepository(ReservationFixtureSource()),
        ),
      );
      await tester.pumpAndSettle();
      final router = GoRouter.of(tester.element(find.byType(NavigationBar)));
      for (final destination in [
        'Establecimientos',
        'Productos',
        'Mis reservas',
        'Mi perfil',
        'Inicio',
      ]) {
        await tester.tap(find.byTooltip(destination));
        await tester.pumpAndSettle();
        final path = switch (destination) {
          'Establecimientos' => '/establishments',
          'Productos' => '/products',
          'Mis reservas' => '/reservations',
          'Mi perfil' => '/account',
          _ => '/discover',
        };
        expect(router.routeInformationProvider.value.uri.path, path);
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      router.go('/reservations/$fixtureId');
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        3,
      );
      final auth = tester
          .element(find.byType(NavigationBar))
          .read<AuthViewModel>();
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'complete authenticated app reserves through routes and clears state on logout',
    (tester) async {
      final source = ReservationFixtureSource();
      final authSource = FakeAuthSource()..row = profileRow();
      await tester.pumpWidget(
        AuthenticatedApp(
          factory: () => SupabaseAuthRepository(authSource),
          catalogFactory: () => RemoteCatalogRepository(CatalogFixtureSource()),
          reservationFactory: () => RemoteReservationRepository(source),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(CatalogBrowseScreen));
      final router = GoRouter.of(context);
      router.go('/reserve/$fixtureId');
      await tester.pumpAndSettle();
      final checkoutContext = tester.element(
        find.byType(ReservationCheckoutScreen),
      );
      final vm = checkoutContext.read<ReservationViewModel>();
      vm.acknowledge(true);
      vm.review();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Confirmar reserva'));
      await tester.tap(find.text('Confirmar reserva'));
      await tester.pumpAndSettle();
      expect(
        find.text('Reserva registrada. Pago presencial pendiente.'),
        findsOneWidget,
      );
      expect(source.calls.where((c) => c.$1 == 'reserve_offer').length, 1);
      final detailContext = tester.element(
        find.byType(ReservationDetailScreen),
      );
      final auth = detailContext.read<AuthViewModel>();
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(vm.intent, isNull);
      expect(vm.codes, isEmpty);
      expect(find.byType(ReservationDetailScreen), findsNothing);
      router.go('/reservations/$fixtureId');
      await tester.pumpAndSettle();
      expect(find.text('Entrar'), findsOneWidget);
      expect(find.byType(ReservationDetailScreen), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
  test('RPC repository maps frozen prices and server states; sends only allowed arguments', () async {
    final source = ReservationFixtureSource();
    final repo = RemoteReservationRepository(source);
    final offer = (await RemoteCatalogRepository(
      CatalogFixtureSource(),
    ).offers(const CatalogFilter())).items.first;
    final intent = PrepareReservation()(offer, 2, true);
    expect(await repo.create(intent), fixtureId);
    final args = source.calls.single.$2;
    expect(args['p_quantity'], 2);
    expect(args['p_expected_price'], '6.45');
    expect(args.containsKey('user_id'), isFalse);
    expect(args.containsKey('status'), isFalse);
    for (final status in ReservationStatus.values) {
      source.rows = [reservationRow(status: status.name)];
      final detail = await repo.get(fixtureId);
      expect(detail!.status, status);
      expect(detail.total, 1290);
      expect(detail.items.single.unitPrice, 645);
    }
    source.rows = List.generate(21, (_) => reservationRow());
    final page = await repo.list();
    expect(page.items.length, 20);
    expect(page.hasMore, isTrue);
    source.rows = [];
    expect(await repo.get(fixtureId), isNull);
    final count = source.calls.length;
    await expectLater(repo.get('invalid'), throwsA(isA<AppException>()));
    expect(source.calls.length, count);
  });
  test('secure UUIDs and quantity/food acknowledgement validation', () async {
    final offer = (await RemoteCatalogRepository(
      CatalogFixtureSource(),
    ).offers(const CatalogFilter())).items.first;
    for (final q in [0, -1, 4, 100000]) {
      expect(() => PrepareReservation()(offer, q, true), throwsFormatException);
    }
    expect(() => PrepareReservation()(offer, 1, false), throwsFormatException);
    final ids = List.generate(100, (_) => newReservationUuid());
    expect(ids.toSet().length, 100);
    for (final id in ids) {
      expect(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(id),
        isTrue,
      );
    }
  });
  test('ambiguous failure locks payload and reuses identical key across navigation', () async {
    final source = ReservationFixtureSource()
      ..createError = TimeoutException('private');
    final vm = ReservationViewModel(
      RemoteReservationRepository(source),
      RemoteCatalogRepository(CatalogFixtureSource()),
    );
    addTearDown(vm.dispose);
    vm.bindUser('buyer');
    await vm.loadOffer(fixtureId);
    vm.acknowledge(true);
    vm.review();
    expect(await vm.submit(), isNull);
    expect(vm.uncertain, isTrue);
    final payload = source.calls.last.$2;
    vm.setQuantity(2);
    vm.edit();
    await vm.loadOffer('different');
    expect(vm.quantity, 1);
    expect(vm.reviewing, isTrue);
    source.createError = null;
    expect(await vm.submit(), fixtureId);
    expect(source.calls.last.$2, payload);
    final count = source.calls.length;
    expect(await vm.submit(), fixtureId);
    expect(source.calls.length, count);
  });
  test(
    'double click and logout cannot restore stale transaction or secret',
    () async {
      final source = ReservationFixtureSource()..pending = Completer();
      final vm = ReservationViewModel(
        RemoteReservationRepository(source),
        RemoteCatalogRepository(CatalogFixtureSource()),
      );
      addTearDown(vm.dispose);
      vm.bindUser('buyer');
      await vm.loadOffer(fixtureId);
      vm.acknowledge(true);
      vm.review();
      final request = vm.submit();
      expect(await vm.submit(), isNull);
      vm.bindUser(null);
      source.pending!.complete(fixtureId);
      expect(await request, isNull);
      expect(vm.intent, isNull);
      expect(vm.reservationId, isNull);
      expect(vm.codes, isEmpty);
    },
  );
  test('known server rejection permits refreshing quantity; arbitrary errors remain private', () async {
    final source = ReservationFixtureSource()
      ..createError = const PostgrestException(
        message: 'Oferta no disponible.',
        code: '22023',
      );
    final vm = ReservationViewModel(
      RemoteReservationRepository(source),
      RemoteCatalogRepository(CatalogFixtureSource()),
    );
    addTearDown(vm.dispose);
    vm.bindUser('buyer');
    await vm.loadOffer(fixtureId);
    vm.acknowledge(true);
    vm.review();
    await vm.submit();
    expect(vm.uncertain, isFalse);
    expect(vm.failure!.message, 'Oferta no disponible.');
    vm.edit();
    vm.setQuantity(2);
    expect(vm.intent, isNull);
    source.createError = StateError('database password');
    vm.review();
    await vm.submit();
    expect(vm.failure!.message, isNot(contains('password')));
  });
  test(
    'rotation retries same secret and cancellation re-queries server state',
    () async {
      final source = ReservationFixtureSource();
      final repo = RemoteReservationRepository(source);
      final session = ReservationViewModel(
        repo,
        RemoteCatalogRepository(CatalogFixtureSource()),
      )..bindUser('buyer');
      final vm = ReservationDetailViewModel(repo, fixtureId, session);
      addTearDown(vm.dispose);
      addTearDown(session.dispose);
      await vm.load();
      source.actionError = TimeoutException('network');
      await vm.rotate();
      final first = source.calls.last.$2['p_pickup_code'];
      expect(session.codes, isEmpty);
      source.actionError = null;
      await vm.rotate();
      expect(session.codes[fixtureId], first);
      await vm.cancel();
      expect(vm.data!.status, ReservationStatus.cancelled);
      expect(session.codes, isEmpty);
    },
  );
  for (final width in [320.0, 600.0, 1280.0]) {
    testWidgets('reservation screens fit $width and text 2x', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final source = ReservationFixtureSource();
      final repo = RemoteReservationRepository(source);
      final vm = ReservationViewModel(
        repo,
        RemoteCatalogRepository(CatalogFixtureSource()),
      )..bindUser('buyer');
      Widget host(Widget child) => MultiProvider(
        providers: [
          Provider<ReservationRepository>.value(value: repo),
          ChangeNotifierProvider.value(value: vm),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: child,
        ),
      );
      await tester.pumpWidget(
        host(const ReservationCheckoutScreen(offerId: fixtureId)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Revisar reserva'), findsOneWidget);
      expect(tester.takeException(), isNull);
      vm.acknowledge(true);
      vm.review();
      await tester.pumpAndSettle();
      expect(find.text('Confirmar reserva'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(host(const ReservationsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Ver reserva'), findsOneWidget);
      expect(tester.takeException(), isNull);
      for (final status in ReservationStatus.values) {
        source.rows = [reservationRow(status: status.name)];
        await tester.pumpWidget(
          host(
            ReservationDetailScreen(
              key: ValueKey(status),
              id: fixtureId,
              justConfirmed: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(reservationStatusLabel(status)), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox());
      vm.dispose();
    });
  }
}
