# Continuidad del proyecto — fases 0 a 10
## Alcance autorizado
Autenticación real y gestión de sesiones. Fase 2 aprobada como dependencia. Sin inventario/reservas ni paneles comerciales simulados.
## Implementación
lib/features/auth/{domain,data,presentation}: AuthRepository/AuthProfile, AuthDataSource/SupabaseAuthRepository, AuthViewModel y formularios/perfil.
main inyecta fábrica del repositorio después de SupabaseInitializer. AppProviders mantiene arranque; AuthenticatedApp posee ViewModel/router y refresca identidad al volver al primer plano.
Consultar ADR-004 para decisiones de almacenamiento, enlaces y acceso por roles. RLS existente no alterada; no hay migraciones nuevas.
## Verificación
27 pruebas locales aprobadas (2 remotas opt-in omitidas). Análisis limpio. Prueba remota Auth aprobada tras corregir consulta a membership_role: login incorrecto/correcto, perfil, RLS contra autoasignación admin, edición, restauración nueva instancia SDK y logout.
El mock nativo no demuestra Keystore en dispositivo. Registro/correo/recuperación/reinicio Android requieren comprobación manual real. Compilaciones finales en TESTING.md; no declarar fase cerrada mientras falte esa evidencia.
## Ejecutar
flutter run -d chrome --web-port 7358 --dart-define-from-file=config/development.json
Puerto fijo coincide con Site URL remoto. Android utiliza ec.edu.resqfood://auth-callback (PKCE). Chrome usa implicit y memoria; recarga pierde sesión. No pegar tokens o enlaces de correo en documentación/logs.
## QA y limpieza
Fixture remoto: id 1f68dddf-ff22-4c27-a8e4-f03b5d78b43d, correo qa-1f68dddf-ff22-4c27-a8e4-f03b5d78b43d@example.invalid. Password aleatorio nunca incorporado a archivos/Git. Sesiones revocadas con logout global. La solicitud de borrar fixture por el conector fue cancelada antes de ejecutarse; no confundir con limpieza exitosa. Borrar solo ese fixture cuando se confirme; nunca tocar la cuenta real del propietario.
Prueba test/live_auth_test.dart requiere RUN_LIVE_AUTH_TEST=true y variables de proceso RESQFOOD_QA_EMAIL/RESQFOOD_QA_PASSWORD de un fixture confirmado @example.invalid. Nunca usar credenciales administrativas en Flutter.
El propietario autorizó subir los cambios a origin (RobertoM18/ResQFood) el 2026-12-02, en feature/autenticacion-segura. Próxima fase exige autorización expresa.

## Ajuste autorizado — 2026-12-02
El propietario aplaza la verificación de correo. Confirm email desactivado en resqfood-dev y comprobado por /auth/v1/settings: mailer_autoconfirm=true, disable_signup=false. Las cuentas nuevas se activan al registrarse; el flujo Flutter existente acepta la sesión devuelta por signUp y navega al perfil tras consultar identidad/roles. No se modificaron RLS ni privilegios. Recuperación de contraseña sigue usando correo. No se creó otra cuenta de prueba en esta comprobación.

- 2026-12-02: retirado el botón «Reenviar correo de confirmación» del inicio de sesión por solicitud del propietario.

## Flujo Git vigente — 2026-12-02
Fases desarrolladas integradas y publicadas en main (2f575eb). El propietario solicita trabajar y subir directamente a main desde ahora, sin crear ramas. Esta instrucción reemplaza el flujo anterior por ramas/PR; conservar verificaciones y no forzar pushes.

## Fase 4 autorizada — 2026-12-02
El encargo explícito acepta fase 3 como dependencia, sin convertir las pruebas manuales pendientes en resultados ejecutados. Ahora features/catalog implementa domain puro, fuente Supabase, repositorio y ViewModels Provider. /discover, /establishments, /products y detalles UUID protegidos; consumidores llegan a /discover, otros roles conservan su perfil y acceden mediante Explorar catálogo.
No hay reservas ni gestión de inventario en la UI. No hay nuevas migraciones/dependencias. El propietario autorizó la carga permanente en desarrollo de contenido [DEMO] el 2026-12-02: 2 categorías, 2 establecimientos, 2 productos y 2 ofertas. Las pruebas con fixtures viven solo en test o transacciones SQL con rollback.
ADR-005 recoge contratos y límites. TESTING.md registra evidencia final. Trabajar directamente en main, sin ramas ni force push; Publicación por Git CLI resuelta seleccionando explícitamente la cuenta RobertoM18 de Git Credential Manager. Había dos cuentas guardadas; se configuró el usuario solo para este repositorio. No se expusieron tokens. main local rastrea origin/main. El conector rechazó escritura con 403; no se utilizó para modificar GitHub.

Verificación fase 4: 38 pruebas locales aprobadas y 3 opt-in omitidas; prueba remota de catálogo ejecutada aparte y aprobada, siete escenarios RLS remotos/locales con rollback, reproducción SQL/seguridad/concurrencia correctas y APK final compilado. Pendiente revisión visual manual con contenido real; catálogo ahora poblado con demostración autorizada.

## Fase 5 — alcance vigente
Fase 4 aprobada como dependencia por encargo explícito. Implementación en lib/features/reservations y composición Provider/router. Ver ADR-006 para estados derivados, idempotencia, códigos y límites de reinicio. Solo pago presencial.
Nueva migración 20261203001923_reservation_history_and_pickup_recovery.sql aplicada al proyecto de desarrollo; no editarla. RPC reserve_offer/get_my_reservations/rotate_pickup_code; cancel_reservation y confirm_delivery conservan contratos anteriores.
Las pruebas SQL remotas crean y consultan reservas reales dentro de una transacción revertida. No se descontó stock demo permanentemente. Las dos primeras ofertas demo ya iniciaron su ventana y no permiten cancelación. Se añadió una tercera oferta demo de pan (UUID terminado en 032), 4 unidades a USD 2, con retiro entre el 2026-12-03 21:35:44 y el 2026-12-04 21:35:44, hora de Ecuador: permite revisar cancelación antes de su inicio. Script opt-in seed_reservation_offer.sql, sin duplicación ni renovación automática.
No guardar códigos/solicitudes localmente. Tras reiniciar, consultar historial antes de una nueva confirmación; generar un código nuevo desde el detalle si se perdió. Siguiente fase requiere autorización. Ver TESTING.md para comprobaciones finales y límites manuales.

Verificación final fase 5: análisis limpio, 48 pruebas locales/4 opt-in omitidas, SDK remoto de permisos aprobado, SQL remoto y concurrencia local aprobados, APK debug correcto (128,7 s), Chrome iniciado con código final (122,2 s). Pendiente revisión visual autenticada del propietario y aceptación final.

Último ajuste visual: _ReservationCard en reservation_screens.dart agrupa las secciones del detalle, con altura según contenido y títulos que se ajustan al ancho. No cambios en repositorios/RPC. Ver TESTING.md para verificación.

Última mejora: AppDetailCard extraída a core/widgets y reutilizada en catalog_detail_screen.dart y reservation_screens.dart. Detalles de establecimiento/producto/oferta agrupados por información, precio, retiro y acciones; sin cambios de datos ni contratos.

Último ajuste: AppBottomNavigation en core/widgets reemplaza los enlaces superiores de CatalogScaffold y está integrada en ProfileScreen. Navegación por iconos siempre debajo del contenido; selección por ruta, tooltips y semántica.

## Fase 6 — Panel comercial de establecimientos

### Estado actual
Implementación y validación técnica completadas. Pendiente aceptación y publicación.

### Implementación
- Módulo lib/features/establishments con 9 archivos distribuidos en domain, data y presentation.
- Listado de establecimientos asignados al usuario.
- Consulta de detalle y edición del perfil comercial.
- Permisos de edición exclusivos de owner y manager.
- Consulta de membresías de solo lectura.
- Protección de rutas comerciales y aislamiento por establecimiento.
- Control de operaciones simultáneas, respuestas obsoletas, guardados duplicados y notificaciones después de dispose.
- Actualización automática del listado después de editar.

### Verificaciones realizadas
- Flutter analyze: sin observaciones.
- Flutter test: 69 pruebas aprobadas, 4 omitidas.
- 14 pruebas unitarias y 6 pruebas de interfaz nuevas.
- Chrome: acceso comercial, edición con owner, actualización del detalle y listado, consulta de membresía.
- Consumidor sin membresía: acceso comercial restringido.

### Resultados finales y cierre
- MANAGER: edición habilitada, guardado no confirmado.
- STAFF: edición deshabilitada, comprobado.
- Acceso directo a establecimientos ajenos: bloqueado.
- Membresía temporal eliminada y verificada.
- Validación final: 69 pruebas aprobadas, 4 omitidas y analyze limpio. Pendiente aprobación y publicación.

### Entorno de desarrollo
Flutter SDK: C:\Users\gamep\flutter\bin\flutter.bat

Ejecutar desde la raíz del proyecto:
flutter run -d chrome --web-port 7358 --dart-define-from-file=config/development.json

### Instrucciones para agentes de IA
Leer AGENTS.md y los apartados vigentes de HANDOFF.md y PHASE_STATUS.md. Trabajar en tareas pequeñas. No repetir bloques completados. No modificar reservas, RLS, credenciales ni contratos existentes sin autorización. No inventar resultados. No avanzar a fase 7 ni publicar cambios sin autorización.

### Siguiente tarea exacta
Obtener autorización del propietario y publicar la fase 6.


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



## Corrección del contrato de preparación — 2026-12-06
La prueba SQL conserva confirmed al abrirse el horario y verifica ready solo después del marcado comercial autorizado. Comprueba rechazo de comprador/staff, permiso de manager, reintento estable y precedencia de delivered/expired. ADR-006 actualizado. Sin modificaciones de migraciones ni del entorno remoto. Resultados en TESTING.md.


## Reservas comerciales vencidas — 2026-12-06
El panel muestra Expirada al alcanzar pickup_end, incluso con ready_at; conserva Entregada y Cancelada. Oculta acciones al vencer y deshabilita entrega/QR antes del inicio. El ViewModel revisa el horario nuevamente al confirmar y actualiza la pantalla en los límites de retiro y al volver al primer plano. Proyección visual con reloj del dispositivo; las RPC mantienen la autoridad temporal y de permisos del servidor. No cambia estados persistidos, inventario ni migraciones. Ver TESTING.md para resultados.

## Corrección de errores 2 — 2026-12-08
Se corrigieron el lint de test_driver y los desbordamientos del catálogo con texto ampliado: pie de tarjeta flexible y placeholder de imagen adaptativo. La prueba de navegación usa el texto real «Ver oferta». Verificación: analyze limpio, 73 pruebas aprobadas/4 omitidas, build web y APK debug correctos. Sin cambios de backend, dependencias ni migraciones; la configuración local config/development.json sigue siendo necesaria para ejecutar contra Supabase y no se versiona.

## Rediseño de la portada — 2026-12-08
welcome_screen.dart se reescribió con la nueva composición (cabecera, hero responsive, CTA y tarjetas de ejemplo). El catálogo exige autenticación, por lo que el CTA principal dice «Inicia sesión para ver ofertas» y abre /login; «Cómo funciona» conserva /about. Se usan imágenes locales declaradas en pubspec.yaml; la declaración también empaqueta los assets demo ya referenciados por el catálogo. Fuentes y licencias en docs/ASSET_CREDITS.md. La prueba de diseño apunta a «Cómo funciona».
Verificación real: dart format sin cambios, analyze limpio, 73 pruebas aprobadas/4 opt-in omitidas, build web y APK debug correctos. Chrome a 390 y 1366 px sin scroll horizontal, tres tarjetas por fila en escritorio, destinos de los cuatro accesos comprobados y orden de Tab con foco visible. Pendiente: revisión visual final del propietario. Sin cambios de auth, roles, reservas, pago presencial, RLS ni migraciones. Mantener config/development.json fuera de Git.

## Alineación de acceso y perfil — 2026-12-08
Se centran los títulos de pantalla y encabezados/descripciones de login y perfil; los campos mantienen alineación izquierda para legibilidad. En main se verificaron pub get, dart format, flutter analyze sin incidencias, 73 pruebas aprobadas/4 omitidas, arranque conectado en Chrome con configuración local y APK debug. config/development.json está ignorado y no se incluye. Cambio solo de presentación: no modifica autenticación, rutas, permisos ni backend.
