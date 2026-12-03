# Supabase de desarrollo
- Organización: HACK (fmumelrvsouvbwsyglku).
- Proyecto: resqfood-dev (zdfvzywralbmaxltmtio).
- Región: us-east-1. Estado confirmado ACTIVE_HEALTHY antes de migrar.
- API: https://zdfvzywralbmaxltmtio.supabase.co
- Panel: https://supabase.com/dashboard/project/zdfvzywralbmaxltmtio
- Configuración: config/development.json, excluido de Git; URL, APP_ENV y clave pública publishable. Sin service_role ni contraseña.
- SDK: supabase_flutter 2.18.3; sesión nativa segura, web en memoria. Ver ADR-003.
- Cuatro migraciones versionadas aplicadas; mismas versiones/nombres locales y remotos. No modificar las aplicadas.
- Auth: trigger de perfil seguro preparado; no hay pantallas de registro/login, no se enviaron correos ni se crearon cuentas permanentes de prueba.
- Roles/membresías: alta mediante SQL de confianza revisado por propietario; no self-service. Para el primer admin identificar auth.users.id existente y agregar user_roles con role=admin por canal administrativo. Nunca copiar credencial administrativa a Flutter.
- Storage: establishment-images y product-images privados. Rutas y permisos en DATABASE_SCHEMA.md/ADR-003.
- Seed: opt-in, separado; validado dos veces en transacción revertida. No hay demo persistente remota.
- Los datos de pruebas remotas se revierten; no usar este procedimiento para modificar datos reales.

## Ejecutar
flutter run -d chrome --web-port 7358 --dart-define-from-file=config/development.json
flutter run -d <id-android> --dart-define-from-file=config/development.json
Sin dart-define aparece un error de configuración y opción de reintentar; no se finge conexión.
Para cambiar valores de compilación reiniciar flutter run, no basta recargar.

## Reproducir
Proyecto Supabase nuevo de desarrollo: aplicar supabase/migrations/*.sql ordenadas mediante Supabase CLI db push tras enlazar y verificar referencia. El proyecto ya configurado no debe resetearse.
QA sin Supabase CLI: python tools/verify_database.py --pg-bin "C:/Program Files/PostgreSQL/bin". Crea PostgreSQL 17 temporal solo en loopback, carga stubs mínimos de Auth/Storage y migraciones, prueba RLS/seed/concurrencia y lo detiene. Es un arnés aislado, no una base local de negocio usada por la app ni una réplica completa de Auth/Storage.
Seed manual controlado: iniciar transacción en destino desarrollo verificado, SET LOCAL resqfood.allow_demo_seed='development'; ejecutar supabase/seed.sql; COMMIT solo si se desea conservar demo. Para ensayo usar ROLLBACK. No crea usuarios, ofertas ni reservas.

## Auth fase 3
Email habilitado, confirmación requerida, anónimo deshabilitado. Site URL http://localhost:7358/; redirect Android ec.edu.resqfood://auth-callback. Configuración verificada y guardada en panel. Plantillas predeterminadas; SMTP propio necesario para editar. Para producción registrar origen HTTPS exacto. Registro/reenvío/recovery deben verificarse con correo real; no desactivar confirmación para pasar pruebas. Pantallas Auth y perfil ya implementadas.

## Ajuste autorizado — 2026-12-02
El propietario aplaza la verificación de correo. Confirm email desactivado en resqfood-dev y comprobado por /auth/v1/settings: mailer_autoconfirm=true, disable_signup=false. Las cuentas nuevas se activan al registrarse; el flujo Flutter existente acepta la sesión devuelta por signUp y navega al perfil tras consultar identidad/roles. No se modificaron RLS ni privilegios. Recuperación de contraseña sigue usando correo. No se creó otra cuenta de prueba en esta comprobación.

## Fase 4
Reutiliza las cuatro migraciones existentes, sin cambio remoto de esquema. El catálogo de desarrollo contiene datos [DEMO] autorizados; seed manual y controlado según instrucciones existentes. Prueba de lectura: test/live_catalog_test.dart con RUN_LIVE_CATALOG_TEST=true. Prueba de visibilidad: supabase/tests/catalog_visibility_test.sql, como propietario en desarrollo, rollback obligatorio.

## Carga demo autorizada — 2026-12-02
Destino resqfood-dev / zdfvzywralbmaxltmtio. Ejecutados seed.sql y seed_offers.sql en una misma transacción con SET LOCAL resqfood.allow_demo_seed='development'; COMMIT tras autorización del propietario. No es una migración de esquema; RLS y permisos permanecen iguales.
Carga: dos categorías, dos establecimientos, dos productos y dos ofertas. Todos los productos/negocios llevan [DEMO], direcciones ficticias y sin venta real. Pan integral: precio original USD 4, oferta USD 2, 8 unidades. Fruta: original USD 5, oferta USD 3, 12 unidades. Fotos omitidas: placeholder de la app.
Ofertas válidas hasta 2026-12-09 18:58:40 America/Guayaquil. Esta ventana es exclusivamente ficticia para revisar la UI. Repetir scripts no duplica ni repone stock ni extiende fechas (UUID fijos y ON CONFLICT DO NOTHING). No ejecutar automáticamente al iniciar Flutter. Tras vencer, se requiere una nueva carga explícita con nuevos UUID; no modificar horarios inmutables.

## Fase 5
Migración 20261203001923_reservation_history_and_pickup_recovery.sql aplicada al mismo resqfood-dev. Añade tres RPC; no requiere nuevas variables ni claves. CLI 3.5.0 usada vía npx con versión fijada para crear el archivo, sin actualizar Flutter. El archivo refleja la versión registrada por Supabase. SQL de regresión: supabase/tests/reservation_flow_test.sql, fixtures con rollback. tools/verify_database.py incluye nuevos contratos y concurrencia de reserve_offer.

Para revisión de cancelación se cargó seed_reservation_offer.sql con opt-in: oferta demo 032, pan integral, cuatro unidades a USD 2, inicio 2026-12-03 21:35:44 y fin 2026-12-04 21:35:44 America/Guayaquil. No modifica las otras ofertas ni extiende fechas al repetir.
