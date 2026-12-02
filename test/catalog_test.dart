import 'dart:async';

import 'package:resqfood/app/router/app_router.dart';
import 'package:resqfood/features/auth/presentation/auth_view_model.dart';
import 'package:resqfood/features/auth/data/supabase_auth_repository.dart';

import 'auth_test.dart' show FakeAuthSource, profileRow;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resqfood/core/theme/app_theme.dart';
import 'package:resqfood/core/errors/app_failure.dart';
import 'package:resqfood/features/catalog/domain/catalog.dart';
import 'package:resqfood/features/catalog/data/catalog_data_source.dart';
import 'package:resqfood/features/catalog/data/remote_catalog_repository.dart';
import 'package:resqfood/features/catalog/presentation/catalog_view_models.dart';
import 'package:resqfood/features/catalog/presentation/catalog_browse_screen.dart';
import 'package:resqfood/features/catalog/presentation/catalog_detail_screen.dart';

const fixtureId = '00000000-0000-4000-8000-000000000001';
Map<String, dynamic> businessRow() => {
  'id': fixtureId,
  'name': 'Panadería de prueba',
  'description': 'Descripción del establecimiento',
  'address': 'Avenida de prueba',
  'phone': null,
  'image_url': null,
};
Map<String, dynamic> productRow() => {
  'id': fixtureId,
  'name': 'Pan integral de prueba',
  'description': 'Producto de prueba con descripción extensa',
  'original_price': '12.90',
  'allergens': 'Contiene trigo y leche.',
  'storage_conditions': 'Mantener refrigerado a menos de 5 °C.',
  'image_url': null,
  'establishments': businessRow(),
  'categories': {'id': fixtureId, 'name': 'Panadería'},
};
Map<String, dynamic> offerRow() => {
  'id': fixtureId,
  'product_id': fixtureId,
  'offer_price': 6.45,
  'available_quantity': 3,
  'pickup_start': '2030-01-01T12:00:00Z',
  'pickup_end': '2030-01-01T14:00:00Z',
  'consumption_deadline': '2030-01-02T14:00:00Z',
  'products': productRow(),
};

// Fixtures exist only in tests; production always uses the remote repository.
class CatalogFixtureSource implements CatalogDataSource {
  List<Map<String, dynamic>> rows = [offerRow()];
  List<Map<String, dynamic>> categoryRows = [
    {'id': fixtureId, 'name': 'Panadería'},
  ];
  final filters = <CatalogFilter>[];
  Object? error;
  Completer<List<Map<String, dynamic>>>? pending;
  int detailCalls = 0;
  @override
  Future<List<Map<String, dynamic>>> categories() async => categoryRows;
  Future<List<Map<String, dynamic>>> read(
    CatalogFilter f,
    String? id,
    List<Map<String, dynamic>> values,
  ) async {
    filters.add(f);
    if (id != null) detailCalls++;
    if (error != null) throw error!;
    return pending?.future ?? values;
  }

  @override
  Future<List<Map<String, dynamic>>> offers(CatalogFilter f, {String? id}) =>
      read(f, id, rows);
  @override
  Future<List<Map<String, dynamic>>> products(CatalogFilter f, {String? id}) =>
      read(f, id, [productRow()]);
  @override
  Future<List<Map<String, dynamic>>> establishments(
    CatalogFilter f, {
    String? id,
  }) => read(f, id, [businessRow()]);
  @override
  Future<String?> image(
    String? url, {
    required String bucket,
    required String prefix,
  }) async => null;
}

void main() {
  testWidgets(
    'real router validates detail params and removes catalog after logout',
    (tester) async {
      final authSource = FakeAuthSource()..row = profileRow();
      final auth = AuthViewModel(SupabaseAuthRepository(authSource));
      final source = CatalogFixtureSource();
      final router = createAppRouter(auth: auth, initialLocation: '/discover');
      await auth.initialize();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: auth),
            Provider<CatalogRepository>.value(
              value: RemoteCatalogRepository(source),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ofertas disponibles'), findsOneWidget);
      await tester.ensureVisible(find.text('Ver detalle'));
      await tester.tap(find.text('Ver detalle'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<CatalogDetailScreen>(find.byType(CatalogDetailScreen)).id,
        fixtureId,
      );
      expect(find.text('Alérgenos'), findsOneWidget);
      for (final path in [
        '/products/$fixtureId',
        '/establishments/$fixtureId',
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, path);
        expect(tester.takeException(), isNull);
      }
      final calls = source.detailCalls;
      router.go('/offers/invalid');
      await tester.pumpAndSettle();
      expect(find.text('Dirección no válida'), findsOneWidget);
      expect(source.detailCalls, calls);
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/login');
      expect(find.byType(CatalogDetailScreen), findsNothing);
      await tester.pumpWidget(const SizedBox());
      router.dispose();
      auth.dispose();
    },
  );
  test(
    'repository maps money, relationships, safety and pagination sentinel',
    () async {
      final source = CatalogFixtureSource()
        ..rows = List.generate(21, (_) => offerRow());
      final repo = RemoteCatalogRepository(source);
      final page = await repo.offers(const CatalogFilter());
      expect(page.items.length, 20);
      expect(page.hasMore, isTrue);
      final item = page.items.first;
      expect(item.offer.priceInCents, 645);
      expect(item.product.originalPriceInCents, 1290);
      expect(item.product.establishment.address, 'Avenida de prueba');
      expect(item.product.allergens, contains('trigo'));
      expect(item.offer.pickupEnd.isUtc, isTrue);
      expect(item.product.imageUrl, isNull);
      expect(() => page.items.clear(), throwsUnsupportedError);
      expect(await repo.offer(fixtureId), isNotNull);
      source.rows = [];
      expect(await repo.offer(fixtureId), isNull);
    },
  );
  test(
    'invalid IDs never reach source and corrupt offers fail safely',
    () async {
      final source = CatalogFixtureSource();
      final repo = RemoteCatalogRepository(source);
      await expectLater(repo.offer('bad-id'), throwsA(isA<AppException>()));
      expect(source.detailCalls, 0);
      for (final invalid in [0, -1]) {
        source.rows = [offerRow()..['available_quantity'] = invalid];
        await expectLater(
          repo.offers(const CatalogFilter()),
          throwsA(isA<AppException>()),
        );
      }
      source.rows = [offerRow()..['offer_price'] = 100];
      await expectLater(
        repo.offers(const CatalogFilter()),
        throwsA(isA<AppException>()),
      );
    },
  );
  test(
    'VM forwards filters, paginates, retries and removes vanished categories',
    () async {
      final source = CatalogFixtureSource()
        ..rows = List.generate(21, (_) => offerRow());
      final vm = CatalogListViewModel(
        RemoteCatalogRepository(source),
        CatalogKind.offers,
      );
      addTearDown(vm.dispose);
      await vm.load();
      await vm.next();
      expect(source.filters.last.offset, 20);
      await vm.setCategory(fixtureId);
      expect(source.filters.last.categoryId, fixtureId);
      expect(source.filters.last.offset, 0);
      source.error = StateError('private diagnostic');
      await vm.load();
      expect(vm.status, CatalogStatus.error);
      expect(vm.items, isEmpty);
      expect(vm.failure!.message, isNot(contains('private diagnostic')));
      source.error = null;
      source.categoryRows = [];
      await vm.load();
      expect(vm.status, CatalogStatus.ready);
      expect(vm.categoryId, isNull);
      expect(source.filters.last.categoryId, isNull);
      source.rows = [];
      await vm.load();
      expect(vm.status, CatalogStatus.empty);
    },
  );
  testWidgets(
    'new search invalidates old response before debounce; dispose cancels work',
    (tester) async {
      final source = CatalogFixtureSource()..pending = Completer();
      final vm = CatalogListViewModel(
        RemoteCatalogRepository(source),
        CatalogKind.offers,
      );
      final first = vm.load();
      vm.setSearch('pan');
      source.pending!.complete([offerRow()]);
      await first;
      expect(vm.status, CatalogStatus.loading);
      expect(vm.items, isEmpty);
      source.pending = null;
      await tester.pump(const Duration(milliseconds: 351));
      expect(source.filters.last.search, 'pan');
      expect(vm.status, CatalogStatus.ready);
      vm.setSearch('nuevo');
      final count = source.filters.length;
      vm.dispose();
      await tester.pump(const Duration(seconds: 1));
      expect(source.filters.length, count);
    },
  );
  test('detail discards late data after disposal', () async {
    final pending = Completer<Product?>();
    final vm = CatalogDetailViewModel<Product>(() => pending.future);
    final request = vm.load();
    vm.dispose();
    pending.complete(null);
    await request;
    expect(vm.data, isNull);
  });
  for (final width in [320.0, 600.0, 1280.0]) {
    testWidgets('catalog and detail fit width $width with text scale 2', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = RemoteCatalogRepository(CatalogFixtureSource());
      Widget host(Widget child) => Provider<CatalogRepository>.value(
        value: repo,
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
      for (final kind in CatalogKind.values) {
        await tester.pumpWidget(
          host(CatalogBrowseScreen(key: ValueKey(kind), kind: kind)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      for (final kind in CatalogDetailKind.values) {
        await tester.pumpWidget(
          host(
            CatalogDetailScreen(key: ValueKey(kind), id: fixtureId, kind: kind),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (kind != CatalogDetailKind.establishment) {
          expect(find.text('Alérgenos'), findsOneWidget);
          expect(find.text('Condiciones de conservación'), findsOneWidget);
        }
      }
    });
  }
  testWidgets(
    'bad route ID makes no request; error offers retry and empty state',
    (tester) async {
      final source = CatalogFixtureSource();
      final repo = RemoteCatalogRepository(source);
      Widget host(Widget child) => Provider<CatalogRepository>.value(
        value: repo,
        child: MaterialApp(theme: AppTheme.light, home: child),
      );
      await tester.pumpWidget(
        host(
          const CatalogDetailScreen(id: 'bad', kind: CatalogDetailKind.offer),
        ),
      );
      expect(find.text('Dirección no válida'), findsOneWidget);
      expect(source.detailCalls, 0);
      source.error = StateError('network');
      await tester.pumpWidget(
        host(const CatalogBrowseScreen(kind: CatalogKind.offers)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
      source.error = null;
      source.rows = [];
      await tester.ensureVisible(find.text('Reintentar'));
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('No hay resultados'), findsOneWidget);
    },
  );
}
