import 'package:flutter/material.dart';

class BusinessProductImage extends StatelessWidget {
  const BusinessProductImage({
    super.key,
    required this.url,
    this.height = 180,
    this.width,
  });

  final String? url;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;

    if (imageUrl == null || imageUrl.isEmpty) {
      return const Icon(Icons.inventory_2_outlined);
    }

    return Image.network(
      imageUrl,
      height: height,
      width: width,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
    );
  }
}
