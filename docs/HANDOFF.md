# Continuidad — fase 2
## Alcance
Backend y seguridad inicial autorizados. Fases 0/1 aprobadas. No iniciar la siguiente fase.
## Implementación
SDK supabase_flutter estable, BackendConfig, SupabaseInitializer real inyectado mediante Provider y RPC backend_health. main.dart usa el inicializador real; el inicializador vacío se usa en pruebas aisladas.
Sesión y PKCE: adaptadores explícitos con flutter_secure_storage en Android; memoria en Chrome. No negocio local ni adaptadores predeterminados SharedPreferences.
Cuatro migraciones: diez tablas, RLS, perfiles seguros, roles/membresías protegidos, RPC de publicación/reserva/cancelación/entrega, Storage y seed separado con opt-in.
## Archivos relevantes
lib/core/config/backend_config.dart, core/security/session_storage.dart, core/services/supabase_initializer.dart, main.dart; supabase/migrations y tests; tools/verify_database.py; test/backend_config_storage_test.dart y live_backend_test.dart. Ver ADR-003 y DATABASE_SCHEMA.md.
## Dependencias y remoto
supabase_flutter 2.18.3 y flutter_secure_storage 11.2.0 fijadas; lockfile conservado sin upgrade general.
Proyecto resqfood-dev / zdfvzywralbmaxltmtio / HACK / us-east-1 verificado antes de aplicar. Versiones locales/remotas alineadas. Ningún reset remoto ni credencial administrativa en Flutter. Pruebas con rollback; cero usuarios/productos/reservas permanentes de QA.
## Resultados
Consultar TESTING.md y PHASE_STATUS.md para cierre final. El arnés PostgreSQL 17 reprodujo las cuatro migraciones y pasó 46 aserciones, seed protegido/repetible y dos pruebas concurrentes con contención observada. Las 46 aserciones también pasaron en Supabase real.
Flutter: 13 pruebas locales y una prueba remota opt-in del SDK aprobadas; almacenamiento nativo se prueba con mock, no demuestra Keystore en dispositivo. Las compilaciones finales de fase 2 pasaron: APK debug (441,1 s) y web (207,8 s), ambas con config/development.json. Implementación lista para revisión del propietario.
## Ejecutar
flutter run -d chrome --dart-define-from-file=config/development.json
Android: flutter run -d <id-android> --dart-define-from-file=config/development.json
Sin configuración se muestra error. Chrome no persiste sesión tras recarga.
## Precauciones
No editar migraciones aplicadas. Administrar roles/membresías por canal de confianza. Storage privado necesita descargas autorizadas/URL firmada; validación de contenido al implementar subida.
Futuro cliente de reservas: UUID v4 criptográficamente aleatorio para secreto de retiro, conservado durante reintentos; servidor solo guarda hash, sin recuperación del secreto.
Kotlin incremental desactivado por fallo de cachés entre Pub en C: y proyecto D:. Se puede reactivar al resolver ese problema o unificar raíces; no se cambiaron versiones para ocultarlo.
Siguiente fase por autorizar: Auth y pantallas, sin inferir permiso para iniciarla.
