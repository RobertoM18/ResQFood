# ADR-004 — Autenticación real y sesiones
Fecha: 2026-12-01. Fase 3 autorizada; fase 2 aceptada como dependencia. Sin pantallas de negocio ni nuevos privilegios.

## Capas y estado
AuthDataSource encapsula SDK/Auth y consultas RLS. SupabaseAuthRepository traduce errores y construye AuthProfile con roles/membresías del servidor; AuthRepository es un contrato Dart independiente. AuthViewModel observa cambios y expone checking/signedOut/authenticated/recovery/failure. Provider inyecta las dependencias después de inicializar servicios. Las pantallas no acceden al SDK.
La identidad se verifica con getUser y el perfil activo/roles/membresías se consultan por user_id. Nunca se usan metadatos editables para permisos. go_router redirige mientras se comprueba sesión; el builder también oculta contenido privado. Revisiones de solicitudes evitan restaurar datos de una respuesta anterior al logout. Cambiar el cliente no concede privilegios: RLS/GRANT continúan siendo la autoridad.
Acceso inicial: consumer → /account, miembros → /account/business, admin → /account/admin. Por ahora todas son variantes del perfil básico con alcance real; no se simulan paneles comerciales.

## Sesión y enlaces
Android conserva sesión y verificador PKCE mediante flutter_secure_storage. Escrituras/eliminaciones de sesión serializadas; logout espera eliminación. No tokens en SharedPreferences ni negocio local.
Chrome mantiene solo memoria, también después de confirmar correo. Recarga/reinicio exige iniciar sesión nuevamente. Se usa implicit flow oficial en web para que el enlace de correo funcione al abrir otra pestaña sin persistir un verificador PKCE. El SDK valida la identidad del enlace; se limpia la URL antes de navegar. No hay OAuth en esta fase. Una futura sesión web persistente requiere una decisión explícita (p. ej. backend de sesión), no usar localStorage silenciosamente.
Android usa PKCE; rechaza callbacks con access_token implícito. app_links 7.2.2, ya transitiva, ahora dependencia directa fijada. Solo acepta scheme/host/puerto/path exactos del destino configurado. Flutter deeplinking deshabilitado para que app_links consuma el callback, sin duplicarlo con go_router. No se habilitan permisos peligrosos.
Recuperación: evento passwordRecovery → /reset-password, cambio con updateUser, cierre local posterior y nuevo login. El reenvío y la recuperación usan mensajes sin confirmar si una dirección existe. No se registra la contraseña, el enlace ni el token.

## Configuración remota
Proyecto: resqfood-dev / zdfvzywralbmaxltmtio. Registro por email habilitado, confirmación requerida, usuarios anónimos deshabilitados.
Site URL cambiada de http://localhost:3000 a http://localhost:7358/. Redirect URL exacta añadida: ec.edu.resqfood://auth-callback. Sin comodines. Para producción se debe configurar el origen HTTPS final.
Plantillas predeterminadas. El panel exige SMTP propio para editar plantillas; no se modificaron ni se deshabilitó confirmación. El SMTP predeterminado tiene restricciones: verificar entrega real al destinatario antes de declarar registro/recuperación aprobados.

## Evidencia y límites
Pruebas unitarias/widgets y prueba SDK remota opt-in. La cuenta remota QA es un fixture temporal confirmado por SQL, no evidencia de registro por correo. La prueba real verifica credenciales, RLS, edición y restauración en nueva instancia del SDK; el almacén nativo está sustituido por mock. No confundirlo con reiniciar Android/Keystore real.
Pendiente de verificación manual: registro y enlaces de correo, recuperación completa, recarga Chrome y reinicio Android. No cerrar la fase hasta registrar evidencia.
Referencias: https://supabase.com/docs/guides/auth/passwords ; https://supabase.com/docs/reference/dart/auth-onauthstatechange ; https://supabase.com/changelog/supabase-flutter-v3 . Se conserva SDK 2.18.3; no actualización automática de versión mayor.

## Ajuste autorizado — 2026-12-02
El propietario aplaza la verificación de correo. Confirm email desactivado en resqfood-dev y comprobado por /auth/v1/settings: mailer_autoconfirm=true, disable_signup=false. Las cuentas nuevas se activan al registrarse; el flujo Flutter existente acepta la sesión devuelta por signUp y navega al perfil tras consultar identidad/roles. No se modificaron RLS ni privilegios. Recuperación de contraseña sigue usando correo. No se creó otra cuenta de prueba en esta comprobación.
