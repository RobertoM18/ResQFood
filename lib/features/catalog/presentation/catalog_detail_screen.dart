import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/network_image_placeholder.dart';
import '../../../core/widgets/price_display.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/catalog.dart';
import 'catalog_view_models.dart';
import 'catalog_widgets.dart';
import 'catalog_browse_screen.dart';

enum CatalogDetailKind { establishment, product, offer }

class CatalogDetailScreen extends StatelessWidget {
  const CatalogDetailScreen({super.key, required this.id, required this.kind});
  final String id;
  final CatalogDetailKind kind;
  @override
  Widget build(BuildContext context) {
    if (!CatalogIds.valid(id)) {
      return const CatalogScaffold(
        title: 'Detalle',
        child: AppEmptyState(
          title: 'Dirección no válida',
          message: 'Regresa al catálogo y selecciona un registro válido.',
        ),
      );
    }
    return ChangeNotifierProvider(
      create: (context) {
        final repo = context.read<CatalogRepository>();
        return CatalogDetailViewModel<Object>(
          () => switch (kind) {
            CatalogDetailKind.establishment => repo.establishment(id),
            CatalogDetailKind.product => repo.product(id),
            CatalogDetailKind.offer => repo.offer(id),
          },
        )..load();
      },
      child: _DetailContent(id: id, kind: kind),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.id, required this.kind});
  final String id;
  final CatalogDetailKind kind;
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogDetailViewModel<Object>>();
    return CatalogScaffold(
      title: 'Detalle',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: vm.status == CatalogStatus.loading ? null : vm.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar detalle'),
            ),
          ),
          switch (vm.status) {
            CatalogStatus.loading => const AppLoading(),
            CatalogStatus.error => AppErrorState(
              failure: vm.failure!,
              onRetry: vm.load,
            ),
            CatalogStatus.empty => const AppEmptyState(
              title: 'Ya no está disponible',
              message: 'Este registro no existe o ya no está publicado. Regresa al catálogo para explorar otras opciones.',
            ),
            CatalogStatus.ready => _details(context, vm.data!),
          },
        ],
      ),
    );
  }

  Widget _details(BuildContext context, Object value) {
    if (value case Establishment e) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NetworkImagePlaceholder(
            url: e.imageUrl,
            semanticLabel: e.name,
            aspectRatio: 16 / 7,
          ),
          const SizedBox(height: 20),
          SectionHeader(title: e.name, subtitle: e.description),
          const SizedBox(height: 12),
          Text('Dirección: ${e.address}'),
          if (e.phone != null) Text('Teléfono: ${e.phone}'),
          const SizedBox(height: 24),
          CatalogBrowseScreen(
            key: ValueKey(e.id),
            kind: CatalogKind.products,
            establishmentId: e.id,
            embedded: true,
          ),
        ],
      );
    }
    final product = value is AvailableOffer ? value.product : value as Product;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NetworkImagePlaceholder(
          url: product.imageUrl,
          semanticLabel: product.name,
          aspectRatio: 16 / 7,
        ),
        const SizedBox(height: 20),
        SectionHeader(title: product.name, subtitle: product.description),
        TextButton(
          onPressed: () =>
              context.push('/establishments/${product.establishment.id}'),
          child: Text(product.establishment.name),
        ),
        Text('Categoría: ${product.category.name}'),
        const SizedBox(height: 16),
        if (value case AvailableOffer offer)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OfferInformation(value: offer),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/reserve/${offer.offer.id}'),
                child: const Text('Reservar con pago presencial'),
              ),
            ],
          )
        else ...[
          const Text('Precio original'),
          PriceDisplay(priceInCents: product.originalPriceInCents),
        ],
        const SizedBox(height: 20),
        SectionHeader(title: 'Alérgenos', subtitle: product.allergens),
        const SizedBox(height: 16),
        SectionHeader(
          title: 'Condiciones de conservación',
          subtitle: product.storageConditions,
        ),
        const SizedBox(height: 16),
        Text('Lugar de retiro: ${product.establishment.address}'),
        const SizedBox(height: 24),
        if (value is Product)
          CatalogBrowseScreen(
            key: ValueKey(product.id),
            kind: CatalogKind.offers,
            productId: product.id,
            embedded: true,
          ),
      ],
    );
  }
}
