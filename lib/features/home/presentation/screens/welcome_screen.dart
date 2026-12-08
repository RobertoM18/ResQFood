import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/network_image_placeholder.dart';

/// Landing palette. The welcome page keeps the product palette local so the
/// rest of the application can evolve without changing the public home.
abstract final class _WelcomeColors {
  static const cream = Color(0xFFFFF8ED);
  static const green = Color(0xFF174634);
  static const greenSoft = Color(0xFFE7F0EA);
  static const orange = Color(0xFFF6A447);
  static const muted = Color(0xFF52645A);
  static const border = Color(0xFFE9E0D2);
}

const double _welcomeMaxWidth = 1200;

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _WelcomeColors.cream,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const _WelcomeHeader(),
            SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _welcomeMaxWidth),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final horizontal = constraints.maxWidth < 600
                            ? 16.0
                            : constraints.maxWidth < 1100
                            ? 32.0
                            : 48.0;
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: horizontal),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(height: 56),
                              _HeroSection(),
                              SizedBox(height: 72),
                              _ExamplesSection(),
                              SizedBox(height: 48),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _welcomeMaxWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 760;
                  final horizontal = constraints.maxWidth < 600
                      ? 16.0
                      : constraints.maxWidth < 1100
                      ? 32.0
                      : 48.0;
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontal,
                      vertical: 14,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: compact
                          ? const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Brand(),
                                SizedBox(height: 12),
                                _HeaderActions(compact: true),
                              ],
                            )
                          : const Row(
                              children: [
                                Expanded(child: _Brand()),
                                SizedBox(width: 16),
                                _HeaderActions(compact: false),
                              ],
                            ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: _WelcomeColors.greenSoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.eco_outlined,
            color: _WelcomeColors.green,
            semanticLabel: 'Alimentación sostenible',
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'ResQFood',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: _WelcomeColors.green,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderActions extends StatelessWidget {
  const _HeaderActions({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: compact ? WrapAlignment.start : WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        TextButton(
          onPressed: () => context.go('/login'),
          style: TextButton.styleFrom(
            foregroundColor: _WelcomeColors.green,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          child: const Text('Iniciar sesión'),
        ),
        FilledButton(
          onPressed: () => context.go('/register'),
          style: _primaryButtonStyle(),
          child: const Text('Crear cuenta'),
        ),
      ],
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 900;
        final copy = _HeroCopy(desktop: desktop);
        final image = const _HeroImage();
        if (!desktop) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [copy, const SizedBox(height: 36), image],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: 6, child: copy),
            const SizedBox(width: 56),
            Expanded(flex: 5, child: image),
          ],
        );
      },
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _WelcomeColors.orange,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Rescata comida. Ahorra dinero.',
            style: theme.textTheme.labelLarge?.copyWith(
              color: _WelcomeColors.green,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Ahorra en alimentos. Reduce el desperdicio.',
          style: theme.textTheme.headlineLarge?.copyWith(
            color: _WelcomeColors.green,
            fontSize: desktop ? 52 : 38,
            height: 1.08,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            'Encuentra ofertas en productos próximos a vencer. Reserva en línea, retira y paga en tienda.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: _WelcomeColors.muted,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              // The catalog is protected by the current auth flow.
              onPressed: () => context.go('/login'),
              style: _primaryButtonStyle(),
              child: const Text(
                'Inicia sesión para ver ofertas',
                textAlign: TextAlign.center,
              ),
            ),
            TextButton.icon(
              onPressed: () => context.go(AppRoutes.about),
              style: TextButton.styleFrom(
                foregroundColor: _WelcomeColors.green,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Cómo funciona'),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroImage extends StatelessWidget {
  const _HeroImage();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _WelcomeColors.green.withValues(alpha: 0.10),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: NetworkImagePlaceholder(
        url: null,
        assetPath: 'assets/images/welcome_grocery_bag.jpg',
        semanticLabel: 'Bolsa de supermercado con frutas y verduras frescas',
        aspectRatio: 4 / 3,
        borderRadius: BorderRadius.circular(32),
      ),
    );
  }
}

class _ExamplesSection extends StatelessWidget {
  const _ExamplesSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Así se ven las ofertas',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: _WelcomeColors.green,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Ejemplos ilustrativos',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: _WelcomeColors.muted,
          ),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 600
                ? 2
                : 1;
            const gap = 20.0;
            final cardWidth = columns == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final example in _offerExamples)
                  SizedBox(
                    width: cardWidth,
                    child: _SampleOfferCard(example: example),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.payments_outlined,
              size: 18,
              color: _WelcomeColors.green,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'El pago presencial se realiza al retirar en tienda.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _WelcomeColors.muted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SampleOfferCard extends StatelessWidget {
  const _SampleOfferCard({required this.example});

  final _SampleOffer example;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _WelcomeColors.border),
        boxShadow: [
          BoxShadow(
            color: _WelcomeColors.green.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              NetworkImagePlaceholder(
                url: null,
                assetPath: example.imageAsset,
                semanticLabel: example.name,
                aspectRatio: 4 / 3,
                borderRadius: BorderRadius.zero,
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _WelcomeColors.orange,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    example.discount,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: _WelcomeColors.green,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  example.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: _WelcomeColors.green,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  example.supermarket,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _WelcomeColors.muted,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      example.offerPrice,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: _WelcomeColors.green,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      example.previousPrice,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _WelcomeColors.muted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.event_busy_outlined,
                      size: 18,
                      color: _WelcomeColors.green,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Vence: ${example.expiry}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _WelcomeColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleOffer {
  const _SampleOffer({
    required this.imageAsset,
    required this.name,
    required this.supermarket,
    required this.offerPrice,
    required this.previousPrice,
    required this.discount,
    required this.expiry,
  });

  final String imageAsset;
  final String name;
  final String supermarket;
  final String offerPrice;
  final String previousPrice;
  final String discount;
  final String expiry;
}

const List<_SampleOffer> _offerExamples = [
  _SampleOffer(
    imageAsset: 'assets/images/demo_fresas.jpg',
    name: 'Fresas frescas',
    supermarket: 'Supermercado La Esquina',
    offerPrice: '\$2.50',
    previousPrice: '\$4.20',
    discount: '-40%',
    expiry: '10/12/2026',
  ),
  _SampleOffer(
    imageAsset: 'assets/images/demo_pan_integral.jpg',
    name: 'Pan integral',
    supermarket: 'Panadería del Valle',
    offerPrice: '\$1.80',
    previousPrice: '\$3.00',
    discount: '-40%',
    expiry: '09/12/2026',
  ),
  _SampleOffer(
    imageAsset: 'assets/images/demo_yogur.jpg',
    name: 'Yogur natural',
    supermarket: 'Mercado Central',
    offerPrice: '\$1.20',
    previousPrice: '\$1.80',
    discount: '-33%',
    expiry: '11/12/2026',
  ),
];

ButtonStyle _primaryButtonStyle() => FilledButton.styleFrom(
  backgroundColor: _WelcomeColors.green,
  foregroundColor: Colors.white,
  minimumSize: const Size(0, 48),
  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
);
