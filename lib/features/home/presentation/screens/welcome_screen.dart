import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/section_header.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScaffold(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.eco_outlined,
          size: 64,
          color: AppColors.primary,
          semanticLabel: 'Alimentación sostenible',
        ),
        const SizedBox(height: AppSpacing.large),
        Text('ResQFood', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: AppSpacing.large),
        const SectionHeader(
          title: 'Rescata alimentos.\nGenera impacto.',
          subtitle: 'Una nueva oportunidad para los alimentos, tu comunidad y el planeta.',
        ),
        const SizedBox(height: AppSpacing.section),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.large),
            child: SectionHeader(
              title: 'Descubre alimentos en tu comunidad',
              subtitle: 'Inicia sesión para explorar establecimientos y ofertas. Las reservas todavía no están disponibles.',
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.large),
        AppButton(
          label: 'Iniciar sesión',
          onPressed: () => context.go('/login'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => context.go('/register'),
          child: const Text('Crear cuenta'),
        ),
        const SizedBox(height: 12),
        AppButton(
          label: 'Conoce ResQFood',
          onPressed: () => context.push(AppRoutes.about),
        ),
      ],
    ),
  );
}
