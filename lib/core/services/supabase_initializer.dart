import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/backend_config.dart';
import '../errors/app_failure.dart';
import '../security/session_storage.dart';
import 'app_initializer.dart';

class SupabaseInitializer extends AppInitializer {
  SupabaseInitializer(this.config);
  final BackendConfig config;
  SupabaseClient? _client;
  late SupabaseSessionStorage sessionStorage;
  SupabaseClient get client {
    final value = _client;
    if (value == null) throw StateError('Backend no inicializado.');
    return value;
  }

  @override
  Future<void> initialize() async {
    config.validate();
    if (_client == null) {
      final SessionStore store = kIsWeb
          ? MemorySessionStore()
          : const SecureSessionStore(FlutterSecureStorage());
      final prefix =
          'resqfood.${config.environment}.${Uri.parse(config.url).host}';
      sessionStorage = SupabaseSessionStorage(store, '$prefix.session');
      final instance = await Supabase.initialize(
        url: config.url,
        publishableKey: config.publishableKey,
        debug: false,
        authOptions: FlutterAuthClientOptions(
          localStorage: sessionStorage,
          pkceAsyncStorage: SupabasePkceStorage(store, '$prefix.pkce'),
          detectSessionInUri: false,
          authFlowType: kIsWeb ? AuthFlowType.implicit : AuthFlowType.pkce,
        ),
      );
      _client = instance.client;
    }
    try {
      final version = await client
          .rpc('backend_health')
          .timeout(const Duration(seconds: 15));
      if (version != 'resqfood-mvp-v1') {
        throw const AppException(
          AppFailure(
            FailureKind.validation,
            'El backend no corresponde a la versión esperada.',
          ),
        );
      }
    } on PostgrestException {
      throw const AppException(
        AppFailure(
          FailureKind.network,
          'No se pudo verificar Supabase. Revisa la configuración y reintenta.',
        ),
      );
    }
  }
}
