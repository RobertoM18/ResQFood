import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/network_image_placeholder.dart';
import '../../../core/widgets/price_display.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_detail_card.dart';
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
      title: switch (kind) {
        CatalogDetailKind.establishment => 'Detalle del establecimiento',
        CatalogDetailKind.product => 'Detalle del producto',
        CatalogDetailKind.offer => 'Detalle de la oferta',
      },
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
          AppDetailCard(
            title: e.name,
            icon: Icons.storefront_outlined,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: NetworkImagePlaceholder(
                  url: e.imageUrl,
                  assetPath: demoAssetForEstablishment(e.name),
                  semanticLabel: e.name,
                  aspectRatio: 16 / 9,
                  borderRadius: BorderRadius.circular(AppLayout.radius),
                  preferAsset:
                      e.name.toLowerCase().contains('[demo]') &&
                      demoAssetForEstablishment(e.name) != null,
                  referenceLabel:
                      (e.imageUrl == null || e.imageUrl!.isEmpty) &&
                          demoAssetForEstablishment(e.name) == null
                      ? 'Imagen de referencia'
                      : null,
                ),
              ),
              if (e.description.trim().isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(e.description),
              ],
            ],
          ),
          AppDetailCard(
            title: 'Ubicación y contacto',
            icon: Icons.location_on_outlined,
            children: [
              Text('Dirección: ${e.address}'),
              if (e.phone?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 12),
                SelectableText('Teléfono: ${e.phone}'),
              ],
            ],
          ),
          const SizedBox(height: 8),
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
        AppDetailCard(
          title: product.name,
          icon: Icons.restaurant_outlined,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: NetworkImagePlaceholder(
                url: product.imageUrl,
                assetPath: demoAssetForProduct(product.name),
                semanticLabel: product.name,
                aspectRatio: 4 / 3,
                borderRadius: BorderRadius.circular(AppLayout.radius),
                preferAsset:
                    product.name.toLowerCase().contains('[demo]') &&
                    demoAssetForProduct(product.name) != null,
                referenceLabel:
                    (product.imageUrl == null || product.imageUrl!.isEmpty) &&
                        demoAssetForProduct(product.name) == null
                    ? 'Imagen de referencia'
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            Text('Categoría: ${product.category.name}'),
            if (product.description.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(product.description),
            ],
          ],
        ),
        if (value case AvailableOffer offer) ...[
          AppDetailCard(
            title: 'Precio y disponibilidad',
            icon: Icons.local_offer_outlined,
            highlighted: true,
            children: [
              PriceDisplay(
                priceInCents: offer.offer.priceInCents,
                originalPriceInCents: product.originalPriceInCents,
              ),
              const SizedBox(height: 12),
              Text('${offer.offer.quantity} unidades disponibles al consultar'),
              const SizedBox(height: 8),
              const Text(
                'La disponibilidad se verifica nuevamente al confirmar tu reserva.',
              ),
            ],
          ),
          AppDetailCard(
            title: 'Horario de retiro',
            icon: Icons.schedule_outlined,
            children: [
              Text('Desde: ${localDate(offer.offer.pickupStart)}'),
              const SizedBox(height: 8),
              Text('Hasta: ${localDate(offer.offer.pickupEnd)}'),
              const Divider(height: 32),
              Text(
                'Consumir hasta: ${localDate(offer.offer.consumptionDeadline)}',
              ),
              const SizedBox(height: 12),
              const Text('Horarios en la zona horaria de tu dispositivo.'),
            ],
          ),
        ] else
          AppDetailCard(
            title: 'Precio original',
            icon: Icons.sell_outlined,
            children: [
              PriceDisplay(priceInCents: product.originalPriceInCents),
              const SizedBox(height: 12),
              const Text(
                'Consulta las ofertas disponibles más abajo para conocer sus precios y horarios.',
              ),
            ],
          ),
        AppDetailCard(
          title: 'Alérgenos',
          icon: Icons.info_outline,
          children: [Text(product.allergens)],
        ),
        AppDetailCard(
          title: 'Condiciones de conservación',
          icon: Icons.kitchen_outlined,
          children: [Text(product.storageConditions)],
        ),
        AppDetailCard(
          title: 'Establecimiento y lugar de retiro',
          icon: Icons.storefront_outlined,
          children: [
            Text(
              product.establishment.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(product.establishment.address),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () =>
                  context.push('/establishments/${product.establishment.id}'),
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Ver establecimiento'),
            ),
          ],
        ),
        if (value case AvailableOffer offer)
          AppDetailCard(
            title: 'Tu reserva',
            icon: Icons.shopping_bag_outlined,
            children: [
              const Text(
                'Selecciona la cantidad y revisa el resumen antes de confirmar. El pago se realiza presencialmente en el establecimiento.',
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/reserve/${offer.offer.id}'),
                child: const Text('Reservar con pago presencial'),
              ),
            ],
          ),
        if (value is Product) ...[
          const SizedBox(height: 8),
          CatalogBrowseScreen(
            key: ValueKey(product.id),
            kind: CatalogKind.offers,
            productId: product.id,
            embedded: true,
          ),
        ],
      ],
    );
  }
}
