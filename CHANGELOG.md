# Changelog
## 0.1.0 — 2026-12-01
- Base Android Flutter y bienvenida ResQFood con tema Material 3.
- Documentación de arquitectura, fases, modelo propuesto, reglas y seguridad.
- Pruebas de bienvenida y adaptación a texto ampliado.
- Configuración ejemplo sin credenciales; no hay backend implementado.
- Verificación final: análisis sin incidencias, dos pruebas aprobadas y APK debug compilado; fase 0 cerrada.
- Proyecto Supabase resqfood-dev creado en HACK/us-east-1 y verificado saludable; configuración pública local excluida de Git. Sin cambios de esquema ni integración Flutter.
- Soporte web y ejecución de bienvenida verificada en Chrome; metadatos web adaptados a ResQFood.

## Fase 1 — arquitectura base y sistema de diseño
- Material 3, paleta, tipografía y medidas centralizadas.
- Nueve componentes reutilizables, validación de formularios y errores seguros.
- Provider/ChangeNotifier para arranque con reintento; go_router para bienvenida, propósito y fallback.
- Pruebas de navegación, inicialización, formularios y componentes con texto 2x.
- Roadmap actualizado según alcance explícito; sin Auth ni cambios de base de datos.
- Fase 1 cerrada: revisión visual manual en Chrome confirmada por el propietario el 2026-12-01.

## Fase 2 — backend y seguridad inicial
- SDK oficial con configuración pública validada y comprobación real del backend.
- Sesión/PKCE seguros en Android y en memoria para Chrome.
- Cuatro migraciones: diez tablas, RLS, perfiles, roles, membresías, RPC transaccionales y Storage.
- Seed controlado, pruebas SQL remotas, reproducción desde cero y concurrencia.
- Ajuste de compilación Kotlin por incompatibilidad de caché entre C: y D:.
- Verificación final: análisis limpio, 13 pruebas locales y una remota aprobadas, 46 aserciones SQL y dos escenarios concurrentes correctos; APK debug y web compilados.
## Fase 3 — autenticación real y gestión de sesiones
- Capas AuthDataSource, AuthRepository y AuthViewModel con Supabase real.
- Registro/login, correo/reenvío, recuperación/cambio y perfil básico.
- Sesión observada, permisos consultados al servidor, rutas privadas y limpieza al salir.
- Retorno web de desarrollo en puerto 7358 y Android PKCE con app_links.
- Escrituras de sesión serializadas para evitar carreras durante logout.
- Pruebas unitarias/widgets y SDK remoto; aceptación manual pendiente según PHASE_STATUS.

- 2026-12-02: por solicitud del propietario se desactiva Confirm email en resqfood-dev; registro inmediato habilitado, verificado mediante configuración pública Auth.

- 2026-12-02: retirado el botón «Reenviar correo de confirmación» del inicio de sesión por solicitud del propietario.

- 2026-12-02: cambios integrados en main; por instrucción del propietario, futuras entregas se trabajan y publican directamente en main sin crear ramas.

## Fase 4 — catálogo remoto (2026-12-02)
- Inicio del consumidor y navegación a establecimientos, productos y ofertas reales.
- Entidades, fuente SDK, repositorio y ViewModels con filtros remotos, búsqueda, paginación, reintento y descarte de respuestas antiguas.
- Disponibilidad, precios, retiro, alérgenos, conservación e imágenes HTTPS/Storage privado.
- Pruebas de capas, rutas, estados, adaptación, consultas reales y visibilidad SQL con rollback.
- Sin nuevas dependencias, migraciones ni almacenamiento local de negocio.

## Contenido de demostración autorizado — 2026-12-02
- Cargadas dos categorías, dos establecimientos, dos productos y dos ofertas [DEMO] en desarrollo, sin venta real.
- Script opcional seed_offers.sql con opt-in e idempotencia; pruebas remotas ampliadas para detalles y filtros con datos positivos.

## Fase 5 — reservas transaccionales
- Selección, resumen, confirmación con pago presencial, Mis reservas y detalle.
- Repository/ViewModel y PrepareReservation; mutaciones por RPC, reintentos con misma clave, estados servidor y limpieza por sesión.
- Migración de historial propio, comprobación de precio esperado y regeneración segura de código.
- Pruebas de aislamiento, snapshots, cancelación, estados, concurrencia y pantallas adaptables.
- Oferta [DEMO] adicional con retiro futuro para revisar cancelaciones antes del inicio.

## Detalle de reservas en tarjetas
- Estado destacado, establecimiento/horario, una tarjeta por producto, resumen de pago, código y gestión de reserva. Cantidades, precio unitario y subtotal separados.

## Tarjetas en todos los detalles
- Establecimientos, productos y ofertas adoptan tarjetas para presentación, ubicación, precio, disponibilidad, retiro, información alimentaria y acciones.
- AppDetailCard compartida con reservas para mantener un diseño consistente.

## Navegación inferior
- Barra inferior de iconos Material para Inicio, Establecimientos, Productos, Reservas y Perfil, con selección según ruta y etiquetas accesibles.


## Corrección del contrato de preparación — 2026-12-06
La prueba SQL conserva confirmed al abrirse el horario y verifica ready solo después del marcado comercial autorizado. Comprueba rechazo de comprador/staff, permiso de manager, reintento estable y precedencia de delivered/expired. ADR-006 actualizado. Sin modificaciones de migraciones ni del entorno remoto. Resultados en TESTING.md.


## Reservas comerciales vencidas — 2026-12-06
El panel muestra Expirada al alcanzar pickup_end, incluso con ready_at; conserva Entregada y Cancelada. Oculta acciones al vencer y deshabilita entrega/QR antes del inicio. El ViewModel revisa el horario nuevamente al confirmar y actualiza la pantalla en los límites de retiro y al volver al primer plano. Proyección visual con reloj del dispositivo; las RPC mantienen la autoridad temporal y de permisos del servidor. No cambia estados persistidos, inventario ni migraciones. Ver TESTING.md para resultados.

## Corrección de errores 2 — 2026-12-08
- Se corrigió el desbordamiento horizontal del pie de las tarjetas del catálogo y el desbordamiento vertical del placeholder de imágenes con texto ampliado o espacios reducidos.
- Se actualizó la prueba de navegación al texto real «Ver oferta» y se corrigió el lint de llaves en test_driver.
- Verificación: formato sin cambios, flutter analyze sin incidencias, 73 pruebas aprobadas/4 omitidas, build web y APK debug correctos.
- Sin cambios de backend, dependencias, migraciones ni reglas de negocio.

## Rediseño de la portada — 2026-12-08
- Nueva portada responsive: cabecera blanca con marca y accesos, hero a dos columnas en escritorio y una en móvil, y tarjetas de ejemplo fuera del flujo de reservas.
- Paleta local crema, verde oscuro y naranja; imágenes locales para el hero y las tarjetas ilustrativas, con créditos en docs/ASSET_CREDITS.md.
- «Inicia sesión para ver ofertas» abre el login porque el catálogo exige autenticación; «Cómo funciona» conserva el destino existente de «Conoce ResQFood» (/about). El encabezado mantiene sus rutas de login y registro.
- Se declaró assets/images en pubspec.yaml y se actualizó la prueba de navegación al nuevo texto. La declaración también permite cargar las imágenes demo locales que el catálogo ya referenciaba, antes no empaquetadas. Sin cambios de auth, roles, reservas, pago presencial, backend, dependencias ni migraciones.
- Verificación: dart format sin cambios, flutter analyze limpio, 73 pruebas aprobadas/4 omitidas, build web y APK debug correctos. Comprobado en Chrome a 390 y 1366 px: sin desbordamiento horizontal, rejilla de tres tarjetas en escritorio y destinos correctos de los cuatro accesos.

## Ajuste de alineación en acceso y perfil — 2026-12-08
- Se centraron los títulos de pantalla y los encabezados/descripciones de inicio de sesión y perfil.
- Los campos conservan la alineación habitual de formularios para facilitar la lectura y captura.
- Verificación en la main actual: pub get y dart format completados, flutter analyze limpio, 73 pruebas aprobadas/4 omitidas, Chrome conectado con config local y APK debug compilado.
- Sin cambios en autenticación, permisos, navegación ni backend; config/development.json sigue ignorado por Git.
