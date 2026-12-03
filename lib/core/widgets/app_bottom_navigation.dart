import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Main destinations remain reachable below scrolling content on mobile.
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, this.fallbackPath = '/discover'});
  final String fallbackPath;
  @override
  Widget build(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    final path = router == null
        ? fallbackPath
        : GoRouterState.of(context).uri.path;
    final selected = path.startsWith('/account')
        ? 4
        : (path.startsWith('/reservations') || path.startsWith('/reserve/'))
        ? 3
        : path.startsWith('/products')
        ? 2
        : path.startsWith('/establishments')
        ? 1
        : 0;
    const paths = [
      '/discover',
      '/establishments',
      '/products',
      '/reservations',
      '/account',
    ];
    return NavigationBar(
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
      selectedIndex: selected,
      onDestinationSelected: router == null
          ? null
          : (index) => router.go(paths[index]),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Inicio',
          tooltip: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront),
          label: 'Establecimientos',
          tooltip: 'Establecimientos',
        ),
        NavigationDestination(
          icon: Icon(Icons.restaurant_menu_outlined),
          selectedIcon: Icon(Icons.restaurant_menu),
          label: 'Productos',
          tooltip: 'Productos',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'Mis reservas',
          tooltip: 'Mis reservas',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Mi perfil',
          tooltip: 'Mi perfil',
        ),
      ],
    );
  }
}
