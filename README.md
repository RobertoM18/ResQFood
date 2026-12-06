# ResQFood
**Rescata alimentos. Genera impacto.**

Aplicación Flutter Android para aprovechar excedentes alimentarios aptos. El código se desarrolla en lib; Chrome ejecuta el mismo código.

## Estado
Desarrollo autorizado hasta la fase 10. Consultar docs/PHASE_STATUS.md para conocer las funcionalidades verificadas y los requisitos pendientes.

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
Versiones resueltas en pubspec.lock. SharedPreferences se utiliza para preferencias de recordatorios, no para almacenar sesiones ni PKCE. Chrome usa memoria, no persistencia experimental.
Referencias: [SDK](https://pub.dev/packages/supabase_flutter), [almacenamiento seguro](https://pub.dev/packages/flutter_secure_storage), [Provider](https://pub.dev/packages/provider), [router](https://pub.dev/packages/go_router).

## Documentación
Leer AGENTS.md, docs/HANDOFF.md y PHASE_STATUS.md. DATABASE_SCHEMA.md, SECURITY.md, SUPABASE_SETUP.md y ADR-003 describen infraestructura y permisos.
GitHub: trabajar y subir directamente a main por instrucción del propietario; no crear ramas. No comenzar otra fase sin autorización.

Auth y sesiones: docs/decisions/ADR-004-secure-auth.md. app_links 7.2.2 ahora directa (misma versión resuelta), para callbacks nativos. Sin nuevas migraciones ni cambios RLS en fase 3.

Catálogo: ADR-005 describe consultas, filtros, disponibilidad e imágenes. Prueba remota de solo lectura: `flutter test test/live_catalog_test.dart --dart-define-from-file=config/development.json --dart-define=RUN_LIVE_CATALOG_TEST=true`. Un catálogo vacío muestra un estado vacío real; no se cargan demos automáticamente.

Reservas: ver ADR-006. Desde el detalle de oferta, Reservar con pago presencial; historial en Mis reservas. No se procesan pagos electrónicos.


## Actualización del desarrollo — 2026-12-05

Rama vigente: main.
Último commit de implementación: b376a10.
Repositorio: RobertoM18/ResQFood.

### Fase 6 — Panel comercial
- Gestión de establecimientos, productos e imágenes.
- Creación y administración de ofertas de excedentes.
- Consulta de reservas recibidas y confirmación de entregas.
- Control de acceso mediante membresías y permisos comerciales.
- Implementados marcado explícito de pedidos listos y cancelación comercial en 6845497; validación remota pendiente de confirmar.

### Fase 7 — Retiro mediante QR
- Generación de QR para las reservas.
- Escáner QR y alternativa de ingreso manual.
- Confirmación de entrega mediante validación transaccional.
- Entrega manual comprobada con una cuenta consumidora diferente.
- Pendiente: prueba física del escáner y reutilización de códigos.

### Fase 8 — Impacto y descuentos
- Indicadores de unidades rescatadas, entregas, ahorro e ingresos.
- Indicadores de ofertas agotadas y reservas no recogidas.
- Acceso al historial de actividad.
- Descuentos dinámicos calculados en el servidor.
- Activación y desactivación comercial de descuentos.
- Precio mínimo y conservación del precio histórico reservado.
- Descuento del 10% comprobado.
- Pendiente: validar indicadores adicionales, descuento del 20% y límites.

### Fase 9 — Validación técnica
- flutter analyze: sin errores.
- flutter test: 69 pruebas aprobadas, 4 omitidas y 0 fallidas.
- APK Android debug generado correctamente.
- Ajuste de memoria Gradle a 4 GB y dos workers.
- Pendiente: pruebas específicas nuevas, seguridad integral,
  accesibilidad y ejecución del APK en un dispositivo físico.

### Fase 10 — Geolocalización y notificaciones
- Mapa de establecimientos mediante OpenStreetMap.
- Ubicación del consumidor bajo solicitud de permiso.
- Coordenadas comerciales almacenadas en Supabase.
- Marcadores y cálculo de distancias en línea recta.
- Recordatorios locales de retiro en Android.
- Preferencias para activar y desactivar recordatorios.
- Cancelación local de recordatorios al cancelar reservas.
- Pendiente: prueba real de notificaciones, distancias y
  notificaciones remotas de ofertas y cancelaciones externas.

### Backend
Proyecto de desarrollo resqfood-dev.
Migración 20261206011425_dynamic_discounts.sql aplicada.
Se conservan las reglas de seguridad y los contratos transaccionales.
No utilizar credenciales administrativas dentro de Flutter.
Los establecimientos y productos DEMO no representan negocios reales.

### Publicaciones
- b2afd3f: gestión comercial, QR e impacto.
- cf4aabc: descuentos dinámicos e indicadores.
- b376a10: mapas, geolocalización y recordatorios.

### Resultado
Aplicación funcional de desarrollo con APK generado.
Las fases 6 a 10 tienen avances publicados, pero mantienen
requisitos pendientes de implementación o validación.
Este apartado sustituye las declaraciones anteriores de estado vigente.

