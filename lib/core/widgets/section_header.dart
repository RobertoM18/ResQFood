import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.centered = false,
  });
  final String title;
  final String? subtitle;
  final bool centered;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          textAlign: centered ? TextAlign.center : null,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: AppSpacing.small),
        Text(subtitle!, textAlign: centered ? TextAlign.center : null),
      ],
    ],
  );
}
