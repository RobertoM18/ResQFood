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

Rama vigente: main. Fase 4 autorizada explícitamente; fase 5 no autorizada.

- 2026-12-02: retirado el botón «Reenviar correo de confirmación» del inicio de sesión por solicitud del propietario.

## Fase actual: 4 — inicio, establecimientos y catálogo
Implementadas capas domain/data/presentation, consultas SDK reales, búsqueda por nombre, categorías remotas, paginación, disponibilidad, precios, retiro, alérgenos, conservación, imágenes, reintento y actualización. Rutas protegidas con UUID validado; consumidor entra a /discover.
Sin nuevas dependencias, migraciones ni persistencia local de negocio. Supabase de desarrollo contiene, con autorización expresa del propietario, 2 categorías, 2 establecimientos, 2 productos y 2 ofertas [DEMO]. No representan disponibilidad comercial real.
Verificación automática satisfactoria: análisis limpio, 38 pruebas locales, lectura real Supabase, 7 escenarios RLS y APK debug final compilado. Resultados y límites en TESTING.md. La aceptación visual de esta fase queda pendiente del propietario. No avanzar a reservas/inventario.

Fase 4 publicada directamente en main. Commit de implementación: 7cc0977; documentación posterior conserva evidencias y límites. Chrome iniciado desde lib en puerto 7358. Pendiente aceptación visual del propietario; no se autoriza automáticamente fase 5.
