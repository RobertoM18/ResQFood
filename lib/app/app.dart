import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/services/app_initializer.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/catalog/domain/catalog.dart';
import '../features/auth/presentation/auth_view_model.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/app_error_state.dart';
import '../core/widgets/app_loading.dart';
import '../core/widgets/app_scaffold.dart';
import 'providers/app_providers.dart';
import 'providers/startup_view_model.dart';
import 'router/app_router.dart';

class ResQFoodApp extends StatefulWidget {
  const ResQFoodApp({
    super.key,
    this.initializer = const AppInitializer(),
    this.router,
    this.authRepositoryFactory,
    this.catalogRepositoryFactory,
  });
  final AppInitializer initializer;
  final AuthRepository Function()? authRepositoryFactory;
  final CatalogRepository Function()? catalogRepositoryFactory;

  /// An injected router is owned by its caller.
  final GoRouter? router;
  @override
  State<ResQFoodApp> createState() => _ResQFoodAppState();
}

class _ResQFoodAppState extends State<ResQFoodApp> {
  late final GoRouter? _router = widget.authRepositoryFactory == null
      ? widget.router ?? createAppRouter()
      : null;
  @override
  void dispose() {
    if (widget.router == null) _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppProviders(
    initializer: widget.initializer,
    child: widget.authRepositoryFactory != null
        ? Consumer<StartupViewModel>(
            builder: (context, startup, _) {
              if (startup.status == StartupStatus.ready) {
                return AuthenticatedApp(
                  factory: widget.authRepositoryFactory!,
                  catalogFactory: widget.catalogRepositoryFactory,
                );
              }
              return MaterialApp(
                title: 'ResQFood',
                theme: AppTheme.light,
                debugShowCheckedModeBanner: false,
                home: AppScaffold(
                  child: startup.status == StartupStatus.error
                      ? AppErrorState(
                          failure: startup.failure!,
                          onRetry: startup.initialize,
                        )
                      : const AppLoading(),
                ),
              );
            },
          )
        : MaterialApp.router(
            title: 'ResQFood',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: _router,
            builder: (context, child) {
              final startup = context.watch<StartupViewModel>();
              return switch (startup.status) {
                StartupStatus.loading => const AppScaffold(child: AppLoading()),
                StartupStatus.error => AppScaffold(
                  child: AppErrorState(
                    failure: startup.failure!,
                    onRetry: startup.initialize,
                  ),
                ),
                StartupStatus.ready => child!,
              };
            },
          ),
  );
}

/// Created only after the real backend has initialized. Owns user-scoped state.
class AuthenticatedApp extends StatefulWidget {
  const AuthenticatedApp({
    super.key,
    required this.factory,
    this.catalogFactory,
  });
  final AuthRepository Function() factory;
  final CatalogRepository Function()? catalogFactory;
  @override
  State<AuthenticatedApp> createState() => _AuthenticatedAppState();
}

class _AuthenticatedAppState extends State<AuthenticatedApp>
    with WidgetsBindingObserver {
  late final AuthViewModel _auth = AuthViewModel(widget.factory());
  late final GoRouter _router = createAppRouter(
    auth: _auth,
    initialLocation:
        Uri.base.fragment.contains('access_token=') ||
            Uri.base.queryParameters.containsKey('code') ||
            Uri.base.fragment.contains('error=')
        ? '/'
        : null,
  );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _auth.initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !_auth.busy &&
        _auth.profile != null) {
      _auth.refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: _auth),
      if (widget.catalogFactory != null)
        Provider<CatalogRepository>(create: (_) => widget.catalogFactory!()),
    ],
    child: MaterialApp.router(
      title: 'ResQFood',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      builder: (context, child) {
        final auth = context.watch<AuthViewModel>();
        // Covers even a redirect frame: no private content during verification.
        if (auth.status == AuthStatus.checking) {
          return const AppScaffold(child: AppLoading());
        }
        return child!;
      },
    ),
  );
}
