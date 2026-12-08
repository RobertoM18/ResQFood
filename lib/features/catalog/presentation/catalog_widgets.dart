import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_bottom_navigation.dart';
import '../../../core/widgets/network_image_placeholder.dart';
import '../../../core/widgets/price_display.dart';
import '../domain/catalog.dart';

class CatalogScaffold extends StatelessWidget {
  const CatalogScaffold({super.key, required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(title: Text(title)),
    bottomNavigationBar: const AppBottomNavigation(),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth < AppLayout.compactBreakpoint
              ? AppSpacing.medium
              : constraints.maxWidth < 1100
              ? AppSpacing.large
              : 32.0;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 24),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: SizedBox(width: double.infinity, child: child),
              ),
            ),
          );
        },
      ),
    ),
  );
}

String localDate(DateTime instant) {
  final value = instant.toLocal();
  String pad(int n) => n.toString().padLeft(2, '0');
  return '${pad(value.day)}/${pad(value.month)}/${value.year} ${pad(value.hour)}:${pad(value.minute)}';
}

String? demoAssetForProduct(String productName) {
  final name = productName.toLowerCase();
  if (name.contains('baguette')) return 'assets/images/demo_baguette.jpg';
  if (name.contains('croissant')) return 'assets/images/demo_croissant.jpg';
  if (name.contains('pan de yuca') || name.contains('yuca')) {
    return 'assets/images/demo_pan_yuca.jpg';
  }
  if (name.contains('brioche')) return 'assets/images/demo_pan_brioche.jpg';
  if (name.contains('campesino')) return 'assets/images/demo_pan_campesino.jpg';
  if (name.contains('focaccia')) return 'assets/images/demo_focaccia.jpg';
  if (name.contains('bagel')) return 'assets/images/demo_bagel.jpg';
  if (name.contains('chocolate')) return 'assets/images/demo_pan_chocolate.jpg';
  if (name.contains('maÃƒÆ’Ã‚Â­z') || name.contains('maiz')) {
    return 'assets/images/demo_pan_maiz.jpg';
  }
  if (name.contains('rollo de canela') || name.contains('canela')) {
    return 'assets/images/demo_rollo_canela.jpg';
  }
  if (name.contains('avena')) return 'assets/images/demo_pan_avena.jpg';
  if (name.contains('centeno')) return 'assets/images/demo_pan_centeno.jpg';
  if (name.contains('pan integral') || name.contains('integral')) {
    return 'assets/images/demo_pan_integral.jpg';
  }
  if (name.contains('uvas')) return 'assets/images/demo_uvas.jpg';
  if (name.contains('manzana verde')) {
    return 'assets/images/demo_manzana_verde.jpg';
  }
  if (name.contains('mango')) return 'assets/images/demo_mango.jpg';
  if (name.contains('piÃƒÆ’Ã‚Â±a') || name.contains('pina')) {
    return 'assets/images/demo_pina.jpg';
  }
  if (name.contains('mandarina')) return 'assets/images/demo_mandarina.jpg';
  if (name.contains('papaya')) return 'assets/images/demo_papaya.jpg';
  if (name.contains('kiwi')) return 'assets/images/demo_kiwi.jpg';
  if (name.contains('fresa')) return 'assets/images/demo_fresas.jpg';
  if (name.contains('manzana')) return 'assets/images/demo_manzanas.jpg';
  if (name.contains('banano') ||
      name.contains('plÃƒÆ’Ã‚Â¡tano') ||
      name.contains('platano') ||
      name.contains('banana')) {
    return 'assets/images/demo_bananas.jpg';
  }
  if (name.contains('pera')) return 'assets/images/demo_peras.jpg';
  if (name.contains('fruta de temporada') || name.contains('temporada')) {
    return 'assets/images/demo_fruta_temporada.jpg';
  }
  if (name.contains('jabÃƒÆ’Ã‚Â³n') || name.contains('jabon')) {
    return 'assets/images/demo_jabon_manos.jpg';
  }
  if (name.contains('detergente')) return 'assets/images/demo_detergente.jpg';
  if (name.contains('lavavajillas')) {
    return 'assets/images/demo_lavavajillas.jpg';
  }
  if (name.contains('limpiador')) return 'assets/images/demo_limpiador.jpg';
  if (name.contains('esponja')) return 'assets/images/demo_esponjas.jpg';
  if (name.contains('papel hig')) {
    return 'assets/images/demo_papel_higienico.jpg';
  }
  if (name.contains('bolsa')) return 'assets/images/demo_bolsas_basura.jpg';
  if (name.contains('paÃƒÆ’Ã‚Â±o') ||
      name.contains('pano') ||
      name.contains('microfibra')) {
    return 'assets/images/demo_panos_microfibra.jpg';
  }
  return null;
}

String? demoAssetForEstablishment(String name) {
  final value = name.toLowerCase();
  if (value.contains('fruter')) return 'assets/images/demo_fruteria.jpg';
  if (value.contains('panader')) return 'assets/images/demo_panaderia.jpg';
  if (value.contains('super')) return 'assets/images/demo_supermercado.jpg';
  return null;
}

class OfferInformation extends StatelessWidget {
  const OfferInformation({
    super.key,
    required this.value,
    this.compact = false,
  });
  final AvailableOffer value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final discount = _discountPercent(
      original: value.product.originalPriceInCents,
      offer: value.offer.priceInCents,
    );
    final bodyStyle = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: const Color(0xFF556158), height: 1.35);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: PriceDisplay(
                priceInCents: value.offer.priceInCents,
                originalPriceInCents: value.product.originalPriceInCents,
              ),
            ),
            if (discount > 0)
              Text(
                '-$discount%',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _MetaLine(
          icon: Icons.inventory_2_outlined,
          text: '${value.offer.quantity} unidades disponibles',
          style: bodyStyle,
        ),
        const SizedBox(height: 4),
        _MetaLine(
          icon: Icons.schedule_outlined,
          text:
              'Retiro: ${localDate(value.offer.pickupStart)} - ${localDate(value.offer.pickupEnd)}',
          style: bodyStyle,
        ),
        const SizedBox(height: 4),
        _MetaLine(
          icon: Icons.event_available_outlined,
          text: 'Consumir hasta: ${localDate(value.offer.consumptionDeadline)}',
          style: bodyStyle,
        ),
        if (!compact) ...[
          const SizedBox(height: 4),
          Text(
            'Horarios en la zona horaria de tu dispositivo.',
            style: bodyStyle,
          ),
        ],
      ],
    );
  }
}

int _discountPercent({required int original, required int offer}) {
  if (original <= 0 || offer >= original) return 0;
  return (((original - offer) / original) * 100).round();
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text, this.style});
  final IconData icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 15, color: const Color(0xFF6B766F)),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

class CatalogCard extends StatelessWidget {
  const CatalogCard({super.key, required this.value});
  final Object value;
  @override
  Widget build(BuildContext context) {
    final (name, image, url, subtitle, assetImage) = switch (value) {
      Establishment e => (
        e.name,
        e.imageUrl,
        '/establishments/${e.id}',
        e.address,
        demoAssetForEstablishment(e.name),
      ),
      Product p => (
        p.name,
        p.imageUrl,
        '/products/${p.id}',
        '${p.establishment.name}  ${p.category.name}',
        demoAssetForProduct(p.name),
      ),
      AvailableOffer o => (
        o.product.name,
        o.product.imageUrl,
        '/offers/${o.offer.id}',
        '${o.product.establishment.name}  ${o.product.category.name}',
        demoAssetForProduct(o.product.name),
      ),
      _ => throw StateError('Unsupported catalog item'),
    };

    final isOffer = value is AvailableOffer;
    final discount = switch (value) {
      AvailableOffer(:final product, :final offer) => _discountPercent(
        original: product.originalPriceInCents,
        offer: offer.priceInCents,
      ),
      _ => 0,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppLayout.radius),
        side: const BorderSide(color: Color(0xFFE8E2D8)),
      ),
      child: InkWell(
        onTap: () => context.push(url),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                NetworkImagePlaceholder(
                  url: image,
                  assetPath: assetImage,
                  semanticLabel: name,
                  aspectRatio: 4 / 3,
                  borderRadius: BorderRadius.zero,
                  preferAsset:
                      assetImage != null &&
                      name.toLowerCase().contains('[demo]'),
                ),
                if (discount > 0)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.offer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '-$discount%',
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF5B655F)),
                  ),
                  const SizedBox(height: 14),
                  if (value case AvailableOffer offer)
                    OfferInformation(value: offer, compact: true),
                  if (value case Product product) ...[
                    const Text('Precio original'),
                    const SizedBox(height: 4),
                    PriceDisplay(priceInCents: product.originalPriceInCents),
                    const SizedBox(height: 8),
                    const Text(
                      'Consulta las ofertas disponibles en el detalle.',
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      // Flexible text keeps the call to action readable with
                      // large font scales on narrow cards.
                      Flexible(
                        child: Text(
                          isOffer ? 'Ver oferta' : 'Ver detalle',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
      final width = constraints.maxWidth;
      final columns = width >= 980
          ? 3
          : width >= 640
          ? 2
          : 1;
      final gap = 20.0;
      final cardWidth = columns == 1
          ? width
          : (width - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final item in items)
            SizedBox(
              width: cardWidth,
              child: CatalogCard(value: item),
            ),
        ],
      );
    },
  );
}
