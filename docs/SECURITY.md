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
