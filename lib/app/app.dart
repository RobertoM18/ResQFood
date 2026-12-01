import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/services/app_initializer.dart';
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
  });
  final AppInitializer initializer;

  /// An injected router is owned by its caller.
  final GoRouter? router;
  @override
  State<ResQFoodApp> createState() => _ResQFoodAppState();
}

class _ResQFoodAppState extends State<ResQFoodApp> {
  late final GoRouter _router = widget.router ?? createAppRouter();
  @override
  void dispose() {
    if (widget.router == null) _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppProviders(
    initializer: widget.initializer,
    child: MaterialApp.router(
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
