# Seguridad — fase 2
Supabase de desarrollo identificado y migrado; no se utiliza clave administrativa en Flutter. Configuración vía --dart-define-from-file=config/development.json (ignorado por Git), ejemplo sin credenciales reales.
BackendConfig acepta HTTPS y clave sb_publishable_; rechaza claves secretas, JWT legacy y configuración incompleta. La clave pública permite acceso únicamente según GRANT/RLS.
SDK oficial inicializado en main mediante SupabaseInitializer inyectado por Provider. Verifica RPC backend_health con timeout/reintento y errores seguros; no se registran claves ni mensajes internos en la UI.
Persistencia por adaptadores explícitos de sesión y PKCE: Android usa flutter_secure_storage 11.2.0; Chrome usa memoria. SharedPreferences es transitiva del SDK pero sus adaptadores predeterminados no se utilizan. No hay cache local de productos ni reservas. Persistencia web tras recarga no implementada.
Android: INTERNET normal, sin permisos peligrosos nuevos; backup deshabilitado para datos sensibles. Launcher exportado requerido por Android, sin servicios/proveedores propios expuestos. No habilitar callbacks Auth antes de configurar esquema y destinos autorizados.
RLS en las diez tablas, GRANT por columna, roles/membresías solo por administración confiable. Trigger profiles asigna consumer ignorando privilegios enviados por usuario. Cuenta suspendida no opera ni consulta reservas.
RPC SECURITY DEFINER: búsqueda vacía, identidad/estado/membresía y propiedad explícitos. Se revoca PUBLIC/anon. Las cinco advertencias del auditor sobre ejecución autenticada son intencionales y se revisan en ADR-003; no se eliminan concediendo acceso directo a tablas.
Referencia del auditor: https://supabase.com/docs/guides/database/database-linter?lint=0029_authenticated_security_definer_function_executable
Storage: buckets privados JPEG/PNG/WebP de 5 MiB; políticas por ruta y negocio. No SVG. No afirmar análisis antivirus/reencodificación: deben implementarse con el flujo futuro de subida. Datos personales no se suben a estos buckets de catálogo.
Secreto de retiro UUID v4 aleatorio, solo hash SHA-256; RPC de entrega requiere además miembro distinto del comprador. No exponer hash ni incluir secreto en logs.
Pruebas SQL con fixtures ficticios y rollback; QA local aislada, sin conexión desde Flutter. Ningún reset remoto. Cambios nuevos mediante migración adicional.

## Fase 3
Auth real con errores traducidos, contraseña nunca almacenada por la app. getUser y tablas RLS verifican identidad/roles; metadatos editables ignorados. Campos de perfil limitados a full_name/phone. Callbacks exactos y PKCE Android; web implicit en memoria y limpieza URL. Cola serial de persistencia y logout con borrado esperado. Confirmación de correo sigue habilitada. No hay migraciones/RLS nuevas. Ver ADR-004 y límites de verificación en PHASE_STATUS.

## Ajuste autorizado — 2026-12-02
El propietario aplaza la verificación de correo. Confirm email desactivado en resqfood-dev y comprobado por /auth/v1/settings: mailer_autoconfirm=true, disable_signup=false. Las cuentas nuevas se activan al registrarse; el flujo Flutter existente acepta la sesión devuelta por signUp y navega al perfil tras consultar identidad/roles. No se modificaron RLS ni privilegios. Recuperación de contraseña sigue usando correo. No se creó otra cuenta de prueba en esta comprobación.

## Lectura del catálogo
Filtros explícitos de publicación para todos los roles, además de RLS. UUID de detalles y filtros validados. Errores remotos traducidos sin contenido interno. Imágenes privadas con firma temporal y prefijo validado; sin cambios en políticas o permisos. Sin persistencia offline de negocio.

## Auditoría fase 5
get_advisors security: ocho advertencias de RPC SECURITY DEFINER ejecutables por authenticated (cinco previas, tres nuevas), intencionales y verificadas con identidad/propiedad explícitas, search_path vacío y sin EXECUTE anónimo. El historial solo devuelve auth.uid() y usa privilegios elevados para conservar recibos de catálogo oculto. pickup_codes: RLS sin políticas y sin grants de lectura es intencional; solo RPC accede a hashes.
[Referencia de las advertencias RPC](https://supabase.com/docs/guides/database/database-linter?lint=0029_authenticated_security_definer_function_executable).
Advertencia adicional existente de Auth: protección de contraseñas filtradas desactivada; no se modificó Auth en fase 5. [Configuración y requisitos](https://supabase.com/docs/guides/auth/password-security#password-strength-and-leaked-password-protection). No afirmar auditoría sin avisos.
