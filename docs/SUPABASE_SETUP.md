# Entorno Supabase de desarrollo
Registrado: 2026-12-01.
- Organización autorizada: HACK (fmumelrvsouvbwsyglku).
- Proyecto: resqfood-dev.
- Referencia: zdfvzywralbmaxltmtio.
- Región: us-east-1 (US East, Virginia).
- Estado verificado mediante get_project: ACTIVE_HEALTHY.
- URL API: https://zdfvzywralbmaxltmtio.supabase.co
- Panel: https://supabase.com/dashboard/project/zdfvzywralbmaxltmtio
- Configuración local: config/development.json, excluida de Git; contiene URL y clave pública publishable activa. No contiene claves administrativas ni contraseña.
- No se aplicaron migraciones, tablas de negocio ni cambios de Auth.
- La app de fase 0 todavía no consume este archivo ni inicializa Supabase.
- Pendiente de la futura fase de autenticación: SDK compatible, almacenamiento seguro de sesión, configuración Auth/redirects, registro/login/logout y pruebas de integración.
- No se solicitaron ni almacenaron credenciales administrativas. La clave pública no reemplaza las políticas RLS.
Para preparar futuras compilaciones: flutter run --dart-define-from-file=config/development.json. Este argumento solo tendrá efecto cuando la fase de autenticación implemente la lectura e inicialización.
Verificación de este cambio: proyecto remoto saludable, URL y clave pública obtenidas del servicio, exclusión del archivo local en Git. No se repitieron pruebas Flutter porque no cambió código ni dependencias; los resultados de fase 0 siguen siendo históricos.
