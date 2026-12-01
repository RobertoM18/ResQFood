import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppTheme.contentWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.eco_outlined,
                    size: 64,
                    color: AppTheme.primary,
                    semanticLabel: 'Alimentación sostenible',
                  ),
                  const SizedBox(height: AppTheme.spacing),
                  Text('ResQFood', style: text.headlineLarge),
                  const SizedBox(height: AppTheme.spacing),
                  Text(
                    'Rescata alimentos.\nGenera impacto.',
                    style: text.headlineSmall,
                  ),
                  const SizedBox(height: AppTheme.spacing),
                  Text(
                    'Una nueva oportunidad para los alimentos, tu comunidad y el planeta.',
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: AppTheme.spacing * 2),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacing),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estamos preparando el primer rescate',
                            style: text.headlineSmall,
                          ),
                          const SizedBox(height: AppTheme.spacing),
                          Text(
                            'Versión inicial en desarrollo. El registro, las ofertas y las reservas todavía no están disponibles.',
                            style: text.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
