import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/home/presentation/screens/welcome_screen.dart';

class ResQFoodApp extends StatelessWidget {
  const ResQFoodApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ResQFood',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: const WelcomeScreen(),
  );
}
