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

## Fase 6 — Registro histórico de implementación inicial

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
Se corrigieron el lint de test_driver y los desbordamientos de las tarjetas y del placeholder de imágenes con texto 2x en 320/1280 px; la prueba de catálogo se alineó con «Ver oferta». flutter analyze limpio, 73 pruebas aprobadas con 4 omitidas, build web y APK debug correctos. Sin cambios de backend, dependencias ni migraciones. No se declara nueva inspección visual manual.

## Rediseño de la portada — 2026-12-08
Se reemplazó la portada por una composición responsive acorde a la referencia visual: cabecera blanca con marca y accesos, hero a dos columnas en escritorio, CTA de login por catálogo protegido y tres tarjetas ilustrativas fuera del flujo de reservas. «Cómo funciona» mantiene el destino existente (/about). Se añadieron dos imágenes locales y se declaró assets/images en pubspec.yaml.
Verificación: formato sin cambios, analyze limpio, 73 pruebas aprobadas/4 omitidas, build web y APK debug correctos. En Chrome a 390 y 1366 px no hay desbordamiento horizontal; los cuatro accesos abren login, registro, login y propósito respectivamente; Tab recorre los controles con foco visible. Sin cambios de auth, roles, reservas, pago presencial, RLS, migraciones ni dependencias.
Queda pendiente la revisión visual final del propietario. El alcance sigue en fase 5; no se autoriza la fase siguiente.

## Ajuste visual de acceso y perfil — 2026-12-08
Los títulos de las pantallas de autenticación y perfil, y los encabezados/descripciones de ambas vistas, se centran para mejorar la composición. Los campos siguen alineados a la izquierda según el patrón de formularios. Verificación en la main actual: pub get y dart format completados, flutter analyze limpio, 73 pruebas aprobadas/4 omitidas, Chrome conectado con la configuración local y APK debug compilado. config/development.json continúa ignorado por Git. No cambia la fase autorizada ni la lógica de autenticación.
