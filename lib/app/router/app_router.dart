import '../../features/location/presentation/establishment_map_screen.dart';
import '../../features/impact/domain/impact_repository.dart';
import '../../features/impact/presentation/impact_view_model.dart';
import '../../features/impact/presentation/impact_screen.dart';

import '../../features/establishments/domain/business_reservation_repository.dart';
import '../../features/establishments/presentation/business_reservation_view_model.dart';
import '../../features/establishments/presentation/business_reservations_screen.dart';

import '../../features/establishments/domain/business_product_repository.dart';
import '../../features/establishments/presentation/business_product_view_model.dart';
import '../../features/establishments/presentation/business_products_screen.dart';

// Business offers imports
import '../../features/establishments/domain/business_offer_repository.dart';
import '../../features/establishments/presentation/business_offer_view_model.dart';
import '../../features/establishments/presentation/business_offers_screen.dart';

import '../../features/establishments/presentation/establishment_detail_screen.dart';

import 'package:provider/provider.dart';

import '../../features/establishments/domain/establishment_repository.dart';
import '../../features/establishments/presentation/establishment_view_model.dart';
import '../../features/establishments/presentation/my_establishments_screen.dart';

import 'package:flutter/material.dart';

import '../../features/reservations/presentation/reservation_checkout_screen.dart';
import '../../features/reservations/presentation/reservation_screens.dart';

import '../../features/auth/presentation/auth_view_model.dart';
import '../../features/auth/presentation/auth_form_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../core/widgets/app_loading.dart';
import '../../features/catalog/presentation/catalog_browse_screen.dart';
import '../../features/catalog/presentation/catalog_detail_screen.dart';
import '../../features/catalog/presentation/catalog_view_models.dart';
import '../../core/widgets/app_error_state.dart';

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

String? authRedirect(AuthViewModel auth, String path) {
  if (auth.status == AuthStatus.checking || auth.status == AuthStatus.failure) {
    return path == '/session' ? null : '/session';
  }
  if (auth.status == AuthStatus.recovery) {
    return path == '/reset-password' ? null : '/reset-password';
  }
  if (auth.status == AuthStatus.signedOut) {
    if (path == '/session' && auth.confirmationEmail != null) {
      return '/verify-email';
    }
    return path.startsWith('/reserve') ||
            path.startsWith('/reservations') ||
            path.startsWith('/account') ||
            path == '/discover' ||
            path.startsWith('/establishments') ||
            path.startsWith('/products') ||
            path.startsWith('/offers') ||
            path == '/reset-password' ||
            path == '/session'
        ? '/login'
        : null;
  }
  final target = auth.profile!.initialRoute;
  if (const [
    '/',
    '/login',
    '/register',
    '/verify-email',
    '/recover',
    '/reset-password',
    '/session',
  ].contains(path)) {
    return target;
  }
  if (path == '/account/admin' && !auth.profile!.roles.contains('admin')) {
    return target;
  }
  if (path.startsWith('/account/business') &&
      auth.profile!.memberRoles.isEmpty) {
    return target;
  }
  return null;
}

GoRouter createAppRouter({
  AuthViewModel? auth,
  String? initialLocation,
}) => GoRouter(
  initialLocation: initialLocation,
  overridePlatformDefaultLocation: initialLocation != null,
  refreshListenable: auth,
  redirect: (context, state) =>
      auth == null ? null : authRedirect(auth, state.uri.path),
  routes: [
    if (auth != null) ...[
      GoRoute(
        path: '/account/map',
        builder: (context, state) => const EstablishmentMapScreen(),
      ),

      GoRoute(
        path: '/account/impact',
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey('${auth.profile?.id}:${state.uri.path}'),
          create: (context) =>
              ImpactViewModel(context.read<ImpactRepository>()),
          child: const ImpactScreen(),
        ),
      ),
      GoRoute(
        path: '/account/business/establishments/:id/impact',
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey('${auth.profile?.id}:${state.uri.path}'),
          create: (context) =>
              ImpactViewModel(context.read<ImpactRepository>()),
          child: ImpactScreen(establishmentId: state.pathParameters['id']!),
        ),
      ),

      GoRoute(
        path: '/account/business/establishments/:id/reservations',
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey('${auth.profile?.id}:${state.uri.path}'),
          create: (context) => BusinessReservationViewModel(
            context.read<BusinessReservationRepository>(),
          ),
          child: BusinessReservationsScreen(
            establishmentId: state.pathParameters['id']!,
          ),
        ),
      ),

      GoRoute(
        path: '/account/business/establishments/:id/offers',
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey('${auth.profile?.id}:${state.uri.path}'),
          create: (context) =>
              BusinessOfferViewModel(context.read<BusinessOfferRepository>()),
          child: BusinessOffersScreen(
            establishmentId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: '/account/business/establishments/:id/products',
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey('${auth.profile?.id}:${state.uri.path}'),
          create: (context) => BusinessProductViewModel(
            context.read<BusinessProductRepository>(),
          ),
          child: BusinessProductsScreen(
            establishmentId: state.pathParameters['id']!,
            canEdit: false,
          ),
        ),
      ),
      GoRoute(
        path: '/account/business/establishments/:id',
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey(state.uri.path),
          create: (context) =>
              EstablishmentViewModel(context.read<EstablishmentRepository>()),
          child: EstablishmentDetailScreen(
            establishmentId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: '/account/business/establishments',
        builder: (context, state) => ChangeNotifierProvider(
          key: ValueKey(auth.profile?.id),
          create: (context) =>
              EstablishmentViewModel(context.read<EstablishmentRepository>()),
          child: const MyEstablishmentsScreen(),
        ),
      ),
      GoRoute(
        path: '/reserve/:id',
        builder: (context, state) => ReservationCheckoutScreen(
          key: ValueKey(state.uri.path),
          offerId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/reservations',
        builder: (context, state) => const ReservationsScreen(),
      ),
      GoRoute(
        path: '/reservations/:id',
        builder: (context, state) => ReservationDetailScreen(
          key: ValueKey(state.uri.path),
          id: state.pathParameters['id'] ?? '',
          justConfirmed: state.uri.queryParameters['confirmed'] == '1',
        ),
      ),

      GoRoute(
        path: '/discover',
        builder: (context, state) =>
            const CatalogBrowseScreen(kind: CatalogKind.offers),
      ),
      GoRoute(
        path: '/establishments',
        builder: (context, state) =>
            const CatalogBrowseScreen(kind: CatalogKind.establishments),
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) =>
            const CatalogBrowseScreen(kind: CatalogKind.products),
      ),
      for (final entry in {
        '/establishments/:id': CatalogDetailKind.establishment,
        '/products/:id': CatalogDetailKind.product,
        '/offers/:id': CatalogDetailKind.offer,
      }.entries)
        GoRoute(
          path: entry.key,
          builder: (context, state) => CatalogDetailScreen(
            key: ValueKey(state.uri.path),
            id: state.pathParameters['id'] ?? '',
            kind: entry.value,
          ),
        ),
      GoRoute(
        path: '/session',
        builder: (context, state) => AppScaffold(
          child: auth.status == AuthStatus.failure
              ? Column(
                  children: [
                    AppErrorState(
                      failure: auth.failure!,
                      onRetry: auth.initialize,
                    ),
                    TextButton(
                      onPressed: auth.busy ? null : auth.signOut,
                      child: const Text('Cerrar sesión y volver'),
                    ),
                  ],
                )
              : const AppLoading(),
        ),
      ),
      for (final entry in {
        '/login': AuthFormKind.login,
        '/register': AuthFormKind.register,
        '/verify-email': AuthFormKind.verify,
        '/recover': AuthFormKind.recover,
        '/reset-password': AuthFormKind.reset,
      }.entries)
        GoRoute(
          path: entry.key,
          builder: (context, state) =>
              AuthFormScreen(key: ValueKey(entry.key), kind: entry.value),
        ),
      for (final path in ['/account', '/account/admin', '/account/business'])
        GoRoute(
          path: path,
          builder: (context, state) =>
              ProfileScreen(key: ValueKey(auth.profile?.id)),
        ),
    ],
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
