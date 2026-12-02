# Continuidad — fase 3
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
