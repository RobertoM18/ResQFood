import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Amounts are integer cents to avoid floating point rounding in presentation.
class PriceDisplay extends StatelessWidget {
  const PriceDisplay({
    super.key,
    required this.priceInCents,
    this.originalPriceInCents,
  }) : assert(priceInCents >= 0),
       assert(
         originalPriceInCents == null || originalPriceInCents >= priceInCents,
       );
  final int priceInCents;
  final int? originalPriceInCents;
  String _format(int value) =>
      '\$${value ~/ 100}.${(value % 100).toString().padLeft(2, "0")}';
  @override
  Widget build(BuildContext context) {
    final discounted =
        originalPriceInCents != null && originalPriceInCents! > priceInCents;
    return Semantics(
      label:
          'Precio: ${_format(priceInCents)} dólares${discounted ? ', precio original: ${_format(originalPriceInCents!)} dólares' : ''}',
      child: ExcludeSemantics(
        child: Wrap(
          spacing: AppSpacing.medium,
          runSpacing: AppSpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              _format(priceInCents),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: AppColors.primary),
            ),
            if (discounted)
              Text(
                _format(originalPriceInCents!),
                style: const TextStyle(decoration: TextDecoration.lineThrough),
              ),
          ],
        ),
      ),
    );
  }
}
