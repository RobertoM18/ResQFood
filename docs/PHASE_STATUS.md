# Estado de fases
Fases 0, 1 y 2 completadas y aprobadas como dependencia de la fase 3 solicitada.
Fase actual: 3 — autenticación real y gestión de sesiones. Implementación realizada; aceptación integral pendiente de pruebas manuales indicadas abajo.

## Implementado
- AuthDataSource, AuthRepository y AuthViewModel; SDK Supabase real y Provider.
- Bienvenida, registro, login, verificación/reenvío de correo, recuperación/cambio de contraseña y perfil editable.
- Validaciones, errores seguros, observación de sesiones y restauración con verificación remota de identidad/permisos.
- go_router protege rutas, bloquea contenido privado durante comprobación y dirige según roles/membresías del servidor.
- Logout limpia datos y espera borrado de sesión. Android cifrado/PKCE; Chrome solo memoria.
- Pruebas de repositorio/ViewModel/widgets y prueba remota opt-in. Ver TESTING.md.

## Para cerrar
- Verificación de correo aplazada por el propietario (2026-12-02). Registro inmediato habilitado y configuración remota comprobada; pendiente de nueva prueba integral de alta sin confirmación.
- Verificar recuperación por enlace y nueva contraseña sin compartir secretos.
- Verificar recarga/reinicio Chrome (vuelve a login por política de memoria).
- Verificar persistencia tras reinicio Android con almacenamiento real: hasta ahora mock y nueva instancia SDK.
- APK final verificado tras retirar el botón (77,5 s); resultado en TESTING.md. No se declara una nueva compilación web en ese cambio.
- Eliminar fixture QA temporal: solicitud de borrado del conector cancelada; sesiones revocadas globalmente.

Rama vigente: main. Implementación publicada: 2f575eb. Siguiente fase no autorizada.

- 2026-12-02: retirado el botón «Reenviar correo de confirmación» del inicio de sesión por solicitud del propietario.
