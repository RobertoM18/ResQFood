# Pruebas y verificación
Fecha: 2026-12-01. Entorno: docs/ENVIRONMENT.md.
- flutter pub get: correcto; lockfile conservado, sin upgrades.
- dart format lib test: correcto.
- flutter analyze: correcto, No issues found; repetición final tras ajustar la prueba también correcta (10,7 s).
- flutter test: última ejecución correcta, 2 pruebas aprobadas. Bienvenida y alcance visible; viewport 320x568 con escala de texto 2, desplazamiento al aviso sin excepciones.
- Primera prueba adaptable falló al intentar un arrastre fijo que no dejaba visible el texto. Se sustituyó por ensureVisible y se volvió a ejecutar satisfactoriamente. No se ocultó ni eliminó la aserción de visibilidad.
- flutter build apk --debug: correcto, APK generado en build/app/outputs/flutter-apk/app-debug.apk (209,9 s).
- Comprobación de exclusiones: config/development.json, .env y android/key.properties ignorados; pubspec.lock y ejemplo de entorno incluidos. Búsqueda de patrones de claves administrativas/JWT en código y configuración sin coincidencias. No sustituye una auditoría completa de secretos.
- Integración remota/SQL: no aplica a fase 0, no existen backend ni migraciones. Prueba manual en Android todavía no ejecutada.

## Protocolo de fases siguientes
Pruebas unitarias de reglas y ViewModels; widgets de carga/datos/vacío/error/reintento, validación y accesibilidad; integración Auth real y rutas; SQL de RLS por roles, concurrencia, rollback, idempotencia, cancelación y código de retiro. Requieren proyecto Supabase de desarrollo identificado y Android disponible.
No registrar credenciales ni PII en evidencias. Pruebas con datos ficticios separados. Repetir checks cuando cambie implementación; no afirmar resultados no ejecutados.
