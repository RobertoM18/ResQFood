import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/services/app_initializer.dart';
import 'startup_view_model.dart';

class AppProviders extends StatelessWidget {
  const AppProviders({
    super.key,
    required this.child,
    this.initializer = const AppInitializer(),
  });
  final Widget child;
  final AppInitializer initializer;
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<AppInitializer>.value(value: initializer),
      ChangeNotifierProvider(
        create: (context) =>
            StartupViewModel(context.read<AppInitializer>())..initialize(),
      ),
    ],
    child: child,
  );
}
