import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/network_image_placeholder.dart';
import '../../../core/widgets/price_display.dart';
import '../domain/catalog.dart';

class CatalogScaffold extends StatelessWidget {
  const CatalogScaffold({super.key, required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => AppScaffold(
    title: title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final entry in const {
              '/discover': 'Inicio',
              '/establishments': 'Establecimientos',
              '/products': 'Productos',
              '/account': 'Mi perfil',
              '/reservations': 'Mis reservas',
            }.entries)
              TextButton(
                onPressed: () => context.go(entry.key),
                child: Text(entry.value),
              ),
          ],
        ),
        const SizedBox(height: 20),
        child,
      ],
    ),
  );
}

String localDate(DateTime instant) {
  final value = instant.toLocal();
  String pad(int n) => n.toString().padLeft(2, '0');
  return '${pad(value.day)}/${pad(value.month)}/${value.year} ${pad(value.hour)}:${pad(value.minute)}';
}

class OfferInformation extends StatelessWidget {
  const OfferInformation({super.key, required this.value});
  final AvailableOffer value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PriceDisplay(
        priceInCents: value.offer.priceInCents,
        originalPriceInCents: value.product.originalPriceInCents,
      ),
      const SizedBox(height: 8),
      Text('${value.offer.quantity} unidades disponibles al consultar'),
      Text(
        'Retiro: ${localDate(value.offer.pickupStart)} — ${localDate(value.offer.pickupEnd)}',
      ),
      Text('Consumir hasta: ${localDate(value.offer.consumptionDeadline)}'),
      const Text('Horarios en la zona horaria de tu dispositivo.'),
    ],
  );
}

class CatalogCard extends StatelessWidget {
  const CatalogCard({super.key, required this.value});
  final Object value;
  @override
  Widget build(BuildContext context) {
    final (name, image, url, subtitle) = switch (value) {
      Establishment e => (
        e.name,
        e.imageUrl,
        '/establishments/${e.id}',
        e.address,
      ),
      Product p => (
        p.name,
        p.imageUrl,
        '/products/${p.id}',
        '${p.establishment.name} · ${p.category.name}',
      ),
      AvailableOffer o => (
        o.product.name,
        o.product.imageUrl,
        '/offers/${o.offer.id}',
        '${o.product.establishment.name} · ${o.product.category.name}',
      ),
      _ => throw StateError('Unsupported catalog item'),
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(url),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NetworkImagePlaceholder(
                url: image,
                semanticLabel: name,
                aspectRatio: 16 / 9,
              ),
              const SizedBox(height: 12),
              Text(name, style: Theme.of(context).textTheme.titleLarge),
              Text(subtitle),
              const SizedBox(height: 12),
              if (value case AvailableOffer offer)
                OfferInformation(value: offer),
              if (value case Product product) ...[
                const Text('Precio original'),
                PriceDisplay(priceInCents: product.originalPriceInCents),
                const Text('Consulta las ofertas disponibles en el detalle.'),
              ],
              const SizedBox(height: 8),
              const Text(
                'Ver detalle',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CatalogCards extends StatelessWidget {
  const CatalogCards({super.key, required this.items});
  final List<Object> items;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns =
          constraints.maxWidth >= 720 &&
              MediaQuery.textScalerOf(context).scale(16) <= 24
          ? 2
          : 1;
      final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          for (final item in items)
            SizedBox(
              width: width,
              child: CatalogCard(value: item),
            ),
        ],
      );
    },
  );
}
