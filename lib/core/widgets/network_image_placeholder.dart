import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class NetworkImagePlaceholder extends StatelessWidget {
  const NetworkImagePlaceholder({
    super.key,
    required this.url,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
  }) : assert(aspectRatio > 0);
  final String? url;
  final String semanticLabel;
  final double aspectRatio;
  Widget _placeholder(String label, IconData icon) => Semantics(
    label: label,
    child: ColoredBox(
      color: AppColors.background,
      child: Center(child: Icon(icon, size: AppLayout.touchTarget)),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url ?? '');
    final valid = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppLayout.radius),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: valid
            ? Image.network(
                url!,
                fit: BoxFit.cover,
                semanticLabel: semanticLabel,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : _placeholder('Cargando imagen', Icons.image_outlined),
                errorBuilder: (context, error, stack) => _placeholder(
                  'Imagen no disponible: $semanticLabel',
                  Icons.broken_image_outlined,
                ),
              )
            : _placeholder(
                'Imagen no disponible: $semanticLabel',
                Icons.image_outlined,
              ),
      ),
    );
  }
}
