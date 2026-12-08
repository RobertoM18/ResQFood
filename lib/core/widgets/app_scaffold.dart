import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.child,
    this.title,
    this.centerTitle = false,
    this.bottomNavigationBar,
  });
  final Widget child;
  final String? title;
  final bool centerTitle;
  final Widget? bottomNavigationBar;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: title == null
        ? null
        : AppBar(title: Text(title!), centerTitle: centerTitle),
    bottomNavigationBar: bottomNavigationBar,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(AppLayout.padding(constraints.maxWidth)),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.contentWidth,
                ),
                child: SizedBox(width: double.infinity, child: child),
              ),
            ),
          );
        },
      ),
    ),
  );
}
