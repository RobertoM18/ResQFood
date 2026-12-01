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

## Ejecución en Chrome — 2026-12-01
Soporte web añadido por solicitud del propietario. flutter run -d chrome --web-port 7357 arrancó correctamente; pantalla inicial verificada visualmente en Chrome, sin desbordamientos visibles en la ventana observada. flutter analyze --no-pub: sin incidencias. La prueba manual Android sigue pendiente; esta comprobación corresponde a web.

## Fase 1 — arquitectura y diseño (2026-12-01)
- Base anterior: dos pruebas aprobadas antes de instalar dependencias.
- flutter pub get: correcto; provider 6.1.5+1, go_router 18.1.5 y transitivas resueltas; sin actualización general.
- dart format lib test: correcto.
- flutter analyze --no-pub: sin incidencias en la ejecución final.
- flutter test --no-pub: 9 aprobadas. Incluye bienvenida/texto ampliado, rutas y fallback, reintento del arranque sin revelar detalles, dispose/concurrencia, formulario/botón ocupado y nueve componentes a 320/600/1280 px con texto 2x.
- Se corrigió una observación de estilo y un fallo de interpolación de PriceDisplay detectado por las pruebas; la repetición completa pasó.
- flutter build apk --debug: correcto (primera compilación de fase 145,8 s); repetición final con la corrección de formato también correcta (99,4 s).
- flutter build web: correcto (219,8 s). Advertencia de fuente CupertinoIcons transitiva: la interfaz implementada usa iconos Material; requiere observación si se incorporan iconos Cupertino. No se agregó dependencia solo para ocultar la advertencia.
- flutter run -d chrome --web-port 7358: inició y conectó (159,6 s).
- Inspección visual final: no realizada; Computer Use se detuvo por no poder verificar la URL de Chrome en Windows. Validación manual pendiente. Las rutas sí pasaron pruebas widget.
- No hay integración remota ni SQL en esta fase. No se probaron flujos Auth inexistentes.

## Cierre de fase 1 — 2026-12-01
El propietario confirmó la revisión visual manual en Chrome: «Ya lo revise, esta correcto». Se acepta como evidencia manual y se cierra la fase 1. No se repitieron pruebas automáticas: solo cambió documentación; se conservan los resultados anteriores.
