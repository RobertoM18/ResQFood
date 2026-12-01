import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.message = 'Preparando ResQFood…'});
  final String message;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: AppSpacing.large),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}
