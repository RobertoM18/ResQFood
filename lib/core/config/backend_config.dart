import '../errors/app_failure.dart';

class BackendConfig {
  const BackendConfig({
    required this.url,
    required this.publishableKey,
    required this.environment,
  });
  factory BackendConfig.fromEnvironment() => const BackendConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    publishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    environment: String.fromEnvironment('APP_ENV', defaultValue: 'development'),
  );
  final String url;
  final String publishableKey;
  final String environment;
  void validate() {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        !publishableKey.startsWith('sb_publishable_') ||
        publishableKey.contains('YOUR_') ||
        !const ['development', 'production'].contains(environment)) {
      throw const AppException(
        AppFailure(
          FailureKind.validation,
          'Configura la URL HTTPS y la clave pública de Supabase mediante --dart-define-from-file.',
        ),
      );
    }
  }
}
