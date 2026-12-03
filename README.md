# ResQFood
**Rescata alimentos. Genera impacto.**

Aplicación Flutter Android para aprovechar excedentes alimentarios aptos. El código se desarrolla en lib; Chrome ejecuta el mismo código.

## Estado
Fases 0 y 1 aprobadas. Fase 2: SDK oficial, backend remoto, diez tablas MVP, RLS, Storage y funciones transaccionales. Fase 3: autenticación y perfil implementados, aceptada como dependencia por el propietario; se conservan comprobaciones manuales pendientes. Fase 4: inicio del consumidor, establecimientos, productos y ofertas remotos implementados. Fase 5: reservas transaccionales, historial propio y cancelación implementados; verificaciones automáticas aprobadas, pendiente revisión visual del propietario. Ver docs/PHASE_STATUS.md.

## Ejecución
Entorno: Flutter 3.47.8 / Dart 3.13.7, Android SDK 37.
Preparar config/development.json con el formato de config/environment.example.json. Usar URL HTTPS y clave pública sb_publishable_; nunca service_role ni contraseña. El archivo local está ignorado por Git.
```sh
flutter pub get
flutter run -d chrome --web-port 7358 --dart-define-from-file=config/development.json
flutter run -d <id-android> --dart-define-from-file=config/development.json
```
Sin configuración o conexión aparece un error y reintento. SupabaseInitializer verifica backend_health realmente; no se simula éxito.
```sh
dart format lib test
flutter analyze
flutter test
flutter test test/live_backend_test.dart --dart-define-from-file=config/development.json --dart-define=RUN_LIVE_BACKEND_TEST=true
flutter build apk --debug --dart-define-from-file=config/development.json
flutter build web --dart-define-from-file=config/development.json
python tools/verify_database.py --pg-bin "C:/Program Files/PostgreSQL/bin"
```
APK: build/app/outputs/flutter-apk/app-debug.apk. Firma debug, no distribución comercial.

## Dependencias
- flutter/flutter_test: UI y pruebas del SDK.
- flutter_lints ^6.0.0: convenciones.
- provider 6.1.5+1: inyección y ChangeNotifier.
- go_router 18.1.5: navegación declarativa.
- supabase_flutter 2.18.3: SDK oficial estable, sin dio.
- flutter_secure_storage 11.2.0: sesión/PKCE cifrados en Android.
Versiones resueltas en pubspec.lock. SharedPreferences llega transitivamente, pero sus adaptadores de sesión y PKCE no se utilizan. Chrome usa memoria, no persistencia experimental.
Referencias: [SDK](https://pub.dev/packages/supabase_flutter), [almacenamiento seguro](https://pub.dev/packages/flutter_secure_storage), [Provider](https://pub.dev/packages/provider), [router](https://pub.dev/packages/go_router).

## Documentación
Leer AGENTS.md, docs/HANDOFF.md y PHASE_STATUS.md. DATABASE_SCHEMA.md, SECURITY.md, SUPABASE_SETUP.md y ADR-003 describen infraestructura y permisos.
GitHub: trabajar y subir directamente a main por instrucción del propietario; no crear ramas. No comenzar otra fase sin autorización.

Auth y sesiones: docs/decisions/ADR-004-secure-auth.md. app_links 7.2.2 ahora directa (misma versión resuelta), para callbacks nativos. Sin nuevas migraciones ni cambios RLS en fase 3.

Catálogo: ADR-005 describe consultas, filtros, disponibilidad e imágenes. Prueba remota de solo lectura: `flutter test test/live_catalog_test.dart --dart-define-from-file=config/development.json --dart-define=RUN_LIVE_CATALOG_TEST=true`. Un catálogo vacío muestra un estado vacío real; no se cargan demos automáticamente.

Reservas: ver ADR-006. Desde el detalle de oferta, Reservar con pago presencial; historial en Mis reservas. No se procesan pagos electrónicos.
