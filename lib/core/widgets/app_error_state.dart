import 'package:flutter/material.dart';

import '../errors/app_failure.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';
import 'app_empty_state.dart';

class AppErrorState extends StatelessWidget {
  const AppErrorState({super.key, required this.failure, this.onRetry});
  final AppFailure failure;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppEmptyState(
          title: 'Algo no salió bien',
          message: failure.message,
          icon: Icons.error_outline,
        ),
        if (onRetry != null) ...[
          const SizedBox(height: AppSpacing.large),
          AppButton(label: 'Reintentar', onPressed: onRetry),
        ],
      ],
    ),
  );
}
