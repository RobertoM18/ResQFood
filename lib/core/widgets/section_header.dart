import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: AppSpacing.small),
        Text(subtitle!),
      ],
    ],
  );
}
