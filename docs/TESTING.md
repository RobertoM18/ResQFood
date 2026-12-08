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

## Fase 2 — backend y seguridad inicial (2026-12-01)
- Flutter 3.47.8 / Dart 3.13.7 verificados antes de instalar. Base de fase 1: 9 pruebas aprobadas.
- Dependencias resueltas: supabase_flutter 2.18.3 y flutter_secure_storage 11.2.0, sin upgrade general.
- dart format lib test: correcto. flutter analyze: sin incidencias.
- flutter test: 13 aprobadas y 1 omitida intencionalmente (prueba remota opt-in).
- flutter test test/live_backend_test.dart --dart-define-from-file=config/development.json --dart-define=RUN_LIVE_BACKEND_TEST=true: 1 aprobada. SDK oficial contra Supabase real, clave pública, backend_health correcto y escritura anónima de roles rechazada. El almacenamiento nativo se simula en esta prueba; no se afirma validación de Keystore físico.
- HTTP directo con clave pública: backend_health correcto; intento de escritura anónima rechazado con 401/403.
- SQL remoto: 46 aserciones aprobadas con rollback. Incluyen perfil seguro, roles, columnas protegidas, membresías, reservas ajenas, inventario, idempotencia, cancelación, expiración, precios congelados/NaN, entrega y políticas Storage reales.
- Seed remoto: dos cargas dentro de una transacción dan exactamente dos productos demo; rollback. Recuento posterior: cero usuarios, productos y reservas permanentes de prueba.
- tools/verify_database.py: reproducción de las cuatro migraciones sobre PostgreSQL 17.5 vacío, 46 aserciones aprobadas, seed sin opt-in rechazado, carga repetida sin duplicados y dos pruebas concurrentes correctas (última unidad y mismo idempotency key). Se observó espera por locks en pg_stat_activity; una sola reserva/detalle y stock cero en ambos casos. Clúster detenido al terminar.
- Iteraciones del arnés: se corrigió herencia de handles Windows, codificación de SQL vía archivo UTF-8 y un orden de locks artificial que difería del contrato de la RPC. No se alteraron migraciones aplicadas para silenciar estas fallas del arnés.
- Auditor Supabase: cobertura security/performance/health completa; cinco advertencias intencionales sobre RPC SECURITY DEFINER autenticadas, documentadas en ADR-003. No se declara que no existan advertencias.
- La compilación inicial Android falló por cachés Kotlin entre C: y D:. Se desactiva incremental en android/gradle.properties según https://kotlinlang.org/docs/gradle-compilation-and-caches.html y la compilación final terminó correctamente (441,1 s), generando build/app/outputs/flutter-apk/app-debug.apk.
- La compilación inicial web se interrumpió al perder acceso a D:. La repetición final terminó correctamente (207,8 s), generando build/web.
- Revisión de Android limitada al permiso INTERNET, launcher existente y backup deshabilitado; no se añadieron permisos peligrosos ni servicios propios expuestos.

- Compilaciones finales con --dart-define-from-file=config/development.json; pub get también completado. Web mantiene advertencia de CupertinoIcons transitivo, sin error de compilación; la interfaz usa MaterialIcons. No se ejecutó una nueva revisión visual ni prueba física Android en esta fase.

## Registro inmediato — 2026-12-02
Confirm email desactivado con autorización explícita. GET /auth/v1/settings devuelve mailer_autoconfirm=true y disable_signup=false. Solo configuración remota/documentación; sin cambios Dart ni nueva compilación. No se afirma una nueva prueba end-to-end de registro.
## Retirada del botón de confirmación — 2026-12-02
Eliminado «Reenviar correo de confirmación» del login en lib/features/auth/presentation/auth_form_screen.dart. flutter pub get y dart format correctos; flutter analyze sin incidencias; flutter test: 27 aprobadas, 2 remotas omitidas por opt-in; flutter build apk --debug --dart-define-from-file=config/development.json correcto (77,5 s). Sin nueva revisión visual ni nueva prueba remota en este cambio.
## Fase 4 — catálogo remoto (2026-12-02)
- Base anterior: 27 pruebas locales aprobadas, 2 remotas omitidas por opt-in.
- flutter pub get y dart format lib test correctos; sin cambios en dependencias ni pubspec.lock.
- flutter analyze --no-pub: sin incidencias después de resolver importación ambigua de Category y reglas de estilo.
- flutter test --no-pub: 38 aprobadas, 3 remotas omitidas por opt-in. Incluye conversión monetaria/relaciones, validación, paginación, filtros, respuesta obsoleta, dispose, reintento/vacío, rutas reales y limpieza por logout.
- Listas y los tres detalles sin overflow a 320/600/1280 px con texto 2x y fixtures solo de prueba.
- Servidor HTTP local de prueba verifica parámetros SDK: relaciones !inner, publicación, stock, fechas con now del servidor, categorías, búsqueda y paginación; validación y firma de imágenes.
- Prueba real test/live_catalog_test.dart con RUN_LIVE_CATALOG_TEST=true y configuración pública de desarrollo: aprobada. Consultas, relaciones, filtros y UUID inexistente correctos; recuentos categorías/establecimientos/productos/ofertas = 0/0/0/0. No es evidencia de renderizado de datos remotos positivos.
- supabase/tests/catalog_visibility_test.sql: 7 escenarios RLS aprobados en Supabase remoto y PostgreSQL local: oferta válida, agotada, oferta/producto/categoría inactivos, negocio suspendido y vencida. Fixtures íntegramente revertidos con rollback; no se cambió esquema ni se cargó seed permanente.
- tools/verify_database.py: cuatro migraciones reproducidas, 46 aserciones de seguridad, los 7 escenarios de catálogo, seed controlado y dos escenarios concurrentes correctos. Clúster local detenido al terminar.
- Correcciones del arnés: oferta vencida creada aparte para respetar horarios inmutables; navegación push comprobada por UUID recibido en el detalle, pues RouteInformationProvider conserva la ubicación declarativa. Suite completa repetida y aprobada.
- Compilaciones y ejecución Chrome: resultados finales se registran a continuación. La revisión visual manual de fase 4 todavía no está confirmada.
- Compilación Android inicial correcta (165,0 s); APK final tras reforzar rutas de imágenes correcto (116,1 s), en build/app/outputs/flutter-apk/app-debug.apk.
- Compilación web correcta (267,6 s), iniciada antes del último ajuste de imágenes. Advertencia conocida de CupertinoIcons transitivo, sin error. La ejecución Chrome compila el código final desde lib.
- Tras el ajuste final: dart format correcto, flutter analyze sin incidencias y suite repetida con 38 aprobadas/3 remotas opt-in omitidas. No se modificó pubspec.lock.
- Ejecución final: flutter run -d chrome --web-port 7358 --no-pub --dart-define-from-file=config/development.json inició y conectó en 61,3 s. Chrome abierto. No se afirma inspección visual autenticada; requiere iniciar sesión y revisar manualmente el catálogo, que actualmente está vacío.
## Carga de demostración autorizada — 2026-12-02
- Supabase desarrollo: 2 categorías, 2 establecimientos, 2 productos y 2 ofertas [DEMO] persistidos con autorización expresa. Sin cambios de esquema, RLS, cuentas ni roles.
- Lectura bajo rol anon confirma las dos ofertas y precios; lectura SDK con clave pública: 2/2/2/2. Prueba remota ampliada aprobada: detalles existentes, búsqueda por nombre y filtros por categoría, establecimiento y producto; se mantienen casos de UUID inexistente.
- Segunda ejecución de ambos scripts dentro de transacción con rollback: siguen exactamente 2/2/2/2, sin duplicados. UUID fijos no reponen stock ni prolongan ventanas.
- flutter pub get y dart format correctos. No cambió el código de lib ni las dependencias. Imágenes opcionales ausentes: se utilizan placeholders. Revisión visual manual todavía pendiente.
- Verificación final tras la carga: flutter analyze sin incidencias; flutter test 38 aprobadas/3 opt-in omitidas; prueba remota de catálogo ejecutada por separado y aprobada; APK debug compilado correctamente (76,0 s).
## Fase 5 — reservas transaccionales (2026-12-02, Ecuador)
- Base de fase 4: 38 pruebas aprobadas y 3 remotas opt-in omitidas antes del desarrollo.
- Migración nueva aplicada primero a PostgreSQL aislado y después a resqfood-dev; versión remota/local 20261203001923. No se editaron migraciones previas ni se reinició el proyecto.
- SQL local y remoto reservation_flow_test.sql aprobado con rollback: precio esperado, idempotencia, stock, lectura de recibos con catálogo oculto, snapshots, aislamiento de comprador, rotación propia/ajena, cancelación antes/después de inicio, restitución única y cinco estados.
- tools/verify_database.py: cinco migraciones reproducidas, 46 aserciones anteriores, siete escenarios de catálogo y nuevos contratos de reservas aprobados. Dos conexiones concurrentes llaman reserve_offer, observando contención de locks: última unidad reservada una sola vez y otro comprador recibe disponibilidad; misma clave concurrente devuelve una sola reserva. Stock final cero, nunca negativo. Clúster temporal detenido.
- flutter test test/live_reservations_test.dart con RUN_LIVE_RESERVATIONS_TEST=true y configuración pública: aprobado, tres RPC denegadas a anon por 42501. Pruebas positivas remotas ejercitadas en SQL con identidades de fixture; no se afirma una sesión UI real con cuenta del propietario.
- flutter analyze sin incidencias. flutter test: 48 aprobadas, 4 remotas opt-in omitidas. Incluye composición AuthenticatedApp/Provider/router, confirmación y logout; validación, UUID seguros, reintentos idénticos, doble clic, respuestas tras logout, rotación con respuesta incierta y lectura de snapshots.
- Pantallas de selección/resumen, historial y detalle con los cinco estados sin overflow a 320/600/1280 px y texto 2x; fixtures solo en test.
- El auditor reporta ocho RPC elevadas autenticadas intencionales, pickup_codes sin políticas de lectura intencional y protección de contraseñas filtradas desactivada. Detalles y enlaces en SECURITY.md.
- No se consumió inventario demo permanentemente durante SQL; fixtures remotos revertidos. No cambios en dependencias o lockfile. Compilación y ejecución Chrome finales se registran a continuación; revisión visual autenticada y aprobación final manual pendientes.

- Verificación final: pub get/dart format correctos (sin cambios de dependencias); análisis limpio y suite completa repetida con 48 aprobadas/4 opt-in omitidas. APK debug correcto (128,7 s). Chrome inició y conectó con código final de lib (122,2 s). No se declara compilación web release ni inspección visual autenticada.
- Cargada una tercera oferta [DEMO] con inicio futuro mediante script opt-in para permitir revisión manual de cancelación; no se hicieron reservas permanentes de prueba.
- Prueba SDK de catálogo repetida tras añadir oferta futura: aprobada; recuentos remotos 2 categorías / 2 establecimientos / 2 productos / 3 ofertas, detalles y filtros correctos.
## Detalle de reservas en tarjetas — 2026-12-02
- Ajuste de presentación en reservation_screens.dart: estado, establecimiento/horario, productos individuales, pago, código y gestión separados en tarjetas Material.
- flutter pub get y dart format correctos; flutter analyze sin incidencias; flutter test: 48 aprobadas y 4 remotas opt-in omitidas. Pruebas existentes cubren los cinco estados a 320/600/1280 px con texto 2x, sin overflow.
- Chrome actualizado mediante hot reload correcto (32,7 s). No se afirma revisión visual manual autenticada. No cambios en datos, RPC ni dependencias; no fue necesario repetir SQL remoto.
- flutter build apk --debug con configuración pública de desarrollo: correcto (77,9 s).
## Tarjetas compartidas en todos los detalles — 2026-12-02
- AppDetailCard centraliza la presentación de establecimientos, productos, ofertas y reservas. Catálogo agrupa imagen/descripción, contacto, precios, disponibilidad, retiro, alérgenos, conservación y acciones.
- Pub get y formato correctos, análisis final limpio y 48 pruebas aprobadas/4 remotas opt-in omitidas. Los detalles y los cinco estados de reserva pasan a 320/600/1280 px con texto 2x sin overflow.
- Hot reload Chrome correcto. No se declara inspección visual manual autenticada. Cambio de presentación, sin modificar datos, RPC, dependencias ni reglas de reserva.
- APK debug final compilado correctamente (68,8 s); último hot reload de Chrome correcto (4,5 s).


## Corrección FAIL ready state — 2026-12-06
- La prueba estaba desactualizada respecto a 6845497: ready requiere marcado comercial, no solo horario abierto. Ahora comprueba confirmed antes del marcado, rechazo de buyer/staff, marcado por manager, idempotencia de ready_at y precedencia de delivered/expired.
- PostgreSQL local aislado: replay de todas las migraciones, 46 aserciones de seguridad, 7 escenarios de catálogo, flujo de reservas, seed controlado y dos escenarios concurrentes aprobados. Fixtures revertidos y clúster detenido.
- flutter pub get correcto; dart format lib test: 99 archivos, 0 cambios; flutter analyze --no-pub: sin observaciones.
- flutter test --no-pub: 69 aprobadas, 4 pruebas remotas opt-in omitidas. Los plugins de recordatorios no están disponibles en los tests y sus errores se capturan; no acredita notificaciones físicas.
- flutter build apk --debug --no-pub --dart-define-from-file=config/development.json: correcto (93,4 s). Aviso de acceso nativo Java, sin fallo.
- No se aplicaron migraciones remotas ni se realizó una nueva inspección Chrome; cambio limitado a pruebas y documentación. Sigue pendiente corregir la representación de reservas vencidas en el panel comercial.


## Panel comercial: reservas vencidas — 2026-12-06
- Cuatro pruebas nuevas cubren el límite exacto pickup_end (con/sin ready_at), conservación de estados terminales, entrega desde pickup_start, bloqueo de mutaciones tras vencer un diálogo y actualización de pantalla/limpieza del temporizador mediante Provider.
- flutter pub get correcto; dart format lib test correcto; flutter analyze --no-pub sin observaciones. Se corrigió una codificación UTF-8 inválida detectada antes del análisis.
- Suite final: 73 aprobadas y 4 pruebas remotas opt-in omitidas. La primera ejecución detectó un temporizador pendiente en el montaje de prueba con Provider.value; se corrigió usando Provider propietario y la suite completa pasó.
- APK debug con config/development.json: compilado correctamente (63,6 s); advertencia Java de acceso nativo sin error.
- PostgreSQL local aislado: replay, 46 aserciones de seguridad, 7 escenarios de catálogo, reservas, seed y dos escenarios concurrentes aprobados. Sin cambios remotos.
- La proyección visual usa reloj del dispositivo y actualiza al volver al primer plano; las RPC autorizan con hora del servidor. Un reloj incorrecto puede adelantar/retrasar la representación, pero no permite operaciones inválidas en PostgreSQL.
- No se realizó inspección manual autenticada en Chrome ni dispositivo; comportamiento de pantalla comprobado mediante widgets.

## Corrección de errores 2 — 2026-12-08
- Base remota: main 13ffda2. Se reprodujeron un lint en test_driver y tres pruebas fallidas: llamada obsoleta a «Ver detalle» y desbordamientos del pie de tarjeta y del placeholder de imagen a 320/1280 px con texto 2x.
- Correcciones de presentación en catalog_widgets.dart y network_image_placeholder.dart; prueba de catálogo actualizada a «Ver oferta»; llaves añadidas en test_driver.
- flutter pub get correcto. dart format lib test test_driver: 101 archivos, 0 cambios.
- flutter analyze: No issues found (92,3 s).
- flutter test: 73 aprobadas, 4 pruebas remotas opt-in omitidas y 0 fallidas (27 s).
- flutter build web: correcto (133,1 s); se conserva la advertencia conocida de CupertinoIcons transitiva, sin error de compilación.
- flutter build apk --debug: correcto (594,9 s); APK en build/app/outputs/flutter-apk/app-debug.apk. Advertencias Java/SDK sin error.
- Sin migraciones, cambios RLS, backend ni dependencias. No se realizó inspección visual manual.

## Rediseño de la portada — 2026-12-08
- Base anterior: main 4d21ff6 («correccion de errores 2»), 73 pruebas aprobadas y 4 remotas opt-in omitidas.
- Se reescribió lib/features/home/presentation/screens/welcome_screen.dart con cabecera, hero responsive, paleta local y tres tarjetas ilustrativas. La imagen del hero y la del yogur se añadieron a assets/images; docs/ASSET_CREDITS.md registra sus fuentes. pubspec.yaml declara la carpeta de assets, lo que también empaqueta las imágenes demo locales que el catálogo ya referenciaba.
- La prueba de navegación de diseño se actualizó de «Conoce ResQFood» a «Cómo funciona». test/app_test.dart detectó un desbordamiento de 19 px en la cabecera de escritorio con texto 2x; se corrigió con marca expandible y ancho completo, y la prueba volvió a pasar.
- flutter pub get correcto; dart format lib test: 100 archivos, 0 cambios.
- flutter analyze: No issues found (40,1 s).
- flutter test: 73 aprobadas, 4 remotas opt-in omitidas y 0 fallidas (23 s).
- flutter build web con config/development.json: correcto; build/web servido localmente para la comprobación. Se conserva la advertencia conocida de CupertinoIcons transitiva.
- flutter build apk --debug con config/development.json: correcto (200,3 s); APK en build/app/outputs/flutter-apk/app-debug.apk. Advertencias Java/SDK sin error.
- Chrome, 390x844: cabecera apilada, hero en una columna y tarjetas en una columna; documentElement.scrollWidth = clientWidth = 390 y ningún elemento semántico fuera del ancho. Botones en x=32..296 con etiquetas correctas.
- Chrome, 1366x900: cabecera con acciones alineadas a la derecha, hero en dos columnas (texto a la izquierda, imagen de 462 px a la derecha) y tres tarjetas por fila (x=148/512/876, ancho 342). Sin desbordamiento horizontal.
- Destinos comprobados en Chrome: «Iniciar sesión» abre el login, «Crear cuenta» abre el registro, «Inicia sesión para ver ofertas» abre el login y «Cómo funciona» abre la página de propósito existente (/about).
- Navegación por teclado: Tab recorre los cuatro botones en orden y vuelve al primero. El foco cambia el relleno del botón a verde suave (diferencia de píxeles limitada al rectángulo del control), por lo que el indicador de foco es visible.
- Los ejemplos de fresas, pan y yogur son ilustrativos y no ejecutan reservas ni consultan el catálogo privado. No se modificaron auth, roles, reservas, pago presencial, RLS, migraciones ni dependencias. Queda pendiente la revisión visual final del propietario sobre la fotografía y la composición estética.
