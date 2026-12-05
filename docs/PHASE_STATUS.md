# Estado de fases
Fases 0, 1 y 2 completadas y aprobadas como dependencia de la fase 3 solicitada.
Fase 3 aceptada como dependencia al autorizar explícitamente la fase 4. Las comprobaciones manuales históricas siguientes siguen sin evidencia nueva; no se declaran ejecutadas.

## Implementado
- AuthDataSource, AuthRepository y AuthViewModel; SDK Supabase real y Provider.
- Bienvenida, registro, login, verificación/reenvío de correo, recuperación/cambio de contraseña y perfil editable.
- Validaciones, errores seguros, observación de sesiones y restauración con verificación remota de identidad/permisos.
- go_router protege rutas, bloquea contenido privado durante comprobación y dirige según roles/membresías del servidor.
- Logout limpia datos y espera borrado de sesión. Android cifrado/PKCE; Chrome solo memoria.
- Pruebas de repositorio/ViewModel/widgets y prueba remota opt-in. Ver TESTING.md.

## Evidencia manual pendiente de fase 3
- Verificación de correo aplazada por el propietario (2026-12-02). Registro inmediato habilitado y configuración remota comprobada; pendiente de nueva prueba integral de alta sin confirmación.
- Verificar recuperación por enlace y nueva contraseña sin compartir secretos.
- Verificar recarga/reinicio Chrome (vuelve a login por política de memoria).
- Verificar persistencia tras reinicio Android con almacenamiento real: hasta ahora mock y nueva instancia SDK.
- APK final verificado tras retirar el botón (77,5 s); resultado en TESTING.md. No se declara una nueva compilación web en ese cambio.
- Eliminar fixture QA temporal: solicitud de borrado del conector cancelada; sesiones revocadas globalmente.

Rama vigente: main. Fase 5 autorizada explícitamente; fase 4 aceptada como dependencia.

- 2026-12-02: retirado el botón «Reenviar correo de confirmación» del inicio de sesión por solicitud del propietario.

## Fase 4 — inicio, establecimientos y catálogo
Implementadas capas domain/data/presentation, consultas SDK reales, búsqueda por nombre, categorías remotas, paginación, disponibilidad, precios, retiro, alérgenos, conservación, imágenes, reintento y actualización. Rutas protegidas con UUID validado; consumidor entra a /discover.
Sin nuevas dependencias, migraciones ni persistencia local de negocio. Supabase de desarrollo contiene, con autorización expresa del propietario, 2 categorías, 2 establecimientos, 2 productos y 3 ofertas [DEMO] (la tercera añadida en fase 5 para cancelación). No representan disponibilidad comercial real.
Verificación automática satisfactoria: análisis limpio, 38 pruebas locales, lectura real Supabase, 7 escenarios RLS y APK debug final compilado. Resultados y límites en TESTING.md. El propietario acepta la fase 4 como dependencia al autorizar la fase 5.

Fase 4 publicada directamente en main. Commit de implementación: 7cc0977; documentación posterior conserva evidencias y límites. Chrome iniciado desde lib en puerto 7358. Fase 5 autorizada posteriormente por el propietario.
## Fase 5 — reservas e inventario
Implementadas selección/resumen/confirmación, historial y detalle; ReservationRepository, ReservationViewModel y PrepareReservation. Mutaciones por RPC, inventario atómico, snapshots, idempotencia, cancelación y regeneración autorizada de código. Los cinco estados se interpretan en el servidor según ADR-006. Pago presencial, sin pago electrónico.
Migración nueva aplicada en resqfood-dev; pruebas SQL remotas y concurrencia local aprobadas. 48 pruebas Flutter aprobadas, análisis limpio, SDK remoto anónimo rechazado, SQL remoto aprobado y APK debug compilado; Chrome iniciado. Resultados en TESTING.md. Revisión visual autenticada y aceptación final del propietario pendientes. No comenzar la siguiente fase.

Ajuste visual autorizado: detalle de reserva organizado en tarjetas con estado, retiro, productos, pago, código y gestión. Se conservan permisos y reglas transaccionales.

Mejora visual autorizada: todos los detalles de establecimientos, productos, ofertas y reservas utilizan tarjetas consistentes. Alcance vigente permanece en fase 5.

Mejora autorizada de navegación: barra inferior de iconos en las pantallas autenticadas de catálogo, reservas y perfil. Se mantienen rutas protegidas y alcance de fase 5.

## Fase actual: 6 — Panel comercial de establecimientos

Estado: implementada y validada técnicamente. Pendiente aceptación y publicación.

- Arquitectura Clean Architecture y MVVM con Provider.
- Repositorio y fuente de datos Supabase para establecimientos.
- Listado, detalle, edición y consulta de membresía.
- Control de acceso mediante autenticación, membresías y roles comerciales.
- Edición exclusiva de owner y manager; staff sin permisos de edición.
- Sin nuevas migraciones ni modificaciones de políticas RLS durante la implementación.

### Evidencia técnica
- Flutter analyze sin observaciones.
- 69 pruebas aprobadas y 4 omitidas.
- 14 pruebas unitarias y 6 pruebas de interfaz incorporadas.
- Edición con owner, actualización automática y consulta de membresía verificadas en Chrome.

### Validaciones finales
- MANAGER: edición habilitada. STAFF: edición deshabilitada.
- Acceso directo a establecimientos ajenos: bloqueado.
- Membresía temporal eliminada y verificada.
- Validación final aprobada. Pendiente aceptación del propietario y publicación.

Arranque F5 comprobado. Fase 6 validada técnicamente, pendiente aceptación y publicación. No avanzar a fase 7 sin autorización expresa.
