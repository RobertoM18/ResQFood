import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_button.dart';
import '../../core/theme/app_tokens.dart';
import '../../features/home/presentation/screens/welcome_screen.dart';
import '../../features/home/presentation/screens/about_screen.dart';

abstract final class AppRoutes {
  static const welcome = '/';
  static const about = '/about';
}

GoRouter createAppRouter() => GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.about,
      builder: (context, state) => const AboutScreen(),
    ),
  ],
  errorBuilder: (context, state) => AppScaffold(
    child: Column(
      children: [
        const AppEmptyState(
          title: 'Página no encontrada',
          message: 'Esta dirección no está disponible.',
        ),
        const SizedBox(height: AppSpacing.large),
        AppButton(
          label: 'Volver al inicio',
          onPressed: () => context.go(AppRoutes.welcome),
        ),
      ],
    ),
  ),
);
