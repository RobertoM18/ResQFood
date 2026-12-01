import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/config/backend_config.dart';
import 'core/services/supabase_initializer.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ResQFoodApp(
      initializer: SupabaseInitializer(BackendConfig.fromEnvironment()),
    ),
  );
}
