import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/section_header.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScaffold(
    title: 'Nuestro propósito',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Cada alimento merece una oportunidad',
          subtitle: 'ResQFood busca conectar los excedentes aptos para consumo de negocios locales con personas que quieran aprovecharlos a precios accesibles.',
        ),
        const SizedBox(height: AppSpacing.large),
        const Text(
          'Estamos construyendo esta experiencia paso a paso. Las funciones comerciales estarán disponibles en próximas etapas.',
        ),
        const SizedBox(height: AppSpacing.large),
        AppButton(
          label: 'Volver al inicio',
          onPressed: () => context.go(AppRoutes.welcome),
        ),
      ],
    ),
  );
}
