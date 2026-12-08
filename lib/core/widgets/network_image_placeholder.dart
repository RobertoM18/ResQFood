import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class NetworkImagePlaceholder extends StatelessWidget {
  const NetworkImagePlaceholder({
    super.key,
    required this.url,
    required this.semanticLabel,
    this.assetPath,
    this.aspectRatio = 4 / 3,
    this.borderRadius,
    this.referenceLabel,
    this.preferAsset = false,
  }) : assert(aspectRatio > 0);
  final String? url;
  final String? assetPath;
  final String semanticLabel;
  final double aspectRatio;
  final BorderRadius? borderRadius;
  final String? referenceLabel;
  final bool preferAsset;

  Widget _placeholder(String label, IconData icon) => Semantics(
    label: label,
    image: true,
    child: Container(
      color: const Color(0xFFF1EBDD),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.medium),
      // Signed or constrained images can leave little vertical space when
      // text is scaled up, so the placeholder drops secondary content first.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 140;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!compact) ...[
                Icon(icon, size: 40, color: const Color(0xFF8A877F)),
                const SizedBox(height: 8),
              ],
              Flexible(
                child: Text(
                  semanticLabel,
                  maxLines: compact ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF6B766F),
                    fontSize: 12,
                  ),
                ),
              ),
              if (!compact && referenceLabel != null) ...[
                const SizedBox(height: 6),
                Text(
                  referenceLabel!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF7A847E),
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url ?? '');
    final valid = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
    final asset = assetPath;
    final radius = borderRadius ?? BorderRadius.circular(AppLayout.radius);
    Widget assetImage() => Image.asset(
      asset!,
      fit: BoxFit.cover,
      semanticLabel: semanticLabel,
      errorBuilder: (context, error, stack) => _placeholder(
        'Imagen no disponible: ',
        Icons.image_not_supported_outlined,
      ),
    );

    Widget networkImage() => Image.network(
      url!,
      fit: BoxFit.cover,
      semanticLabel: semanticLabel,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : _placeholder('Cargando imagen', Icons.image_outlined),
      errorBuilder: (context, error, stack) => asset != null
          ? assetImage()
          : _placeholder(
              'Imagen no disponible: ',
              Icons.image_not_supported_outlined,
            ),
    );

    final Widget image = (preferAsset && asset != null)
        ? assetImage()
        : valid
        ? networkImage()
        : asset != null
        ? assetImage()
        : _placeholder('Imagen no disponible: ', Icons.image_outlined);

    final framed = ClipRRect(
      borderRadius: radius,
      child: AspectRatio(aspectRatio: aspectRatio, child: image),
    );
    if (referenceLabel == null) return framed;
    return Stack(
      children: [
        framed,
        Positioned(
          left: 10,
          bottom: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              referenceLabel!,
              style: const TextStyle(
                color: Color(0xFF5B655F),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
