# Estado de fases
Fases 0 y 1 completadas y aprobadas por el propietario.
Fase actual: 2 — backend, base de datos y seguridad inicial. Implementación y verificaciones completadas; pendiente de revisión y aprobación del propietario.

## Criterios de aceptación
- Esquema reproducible: cuatro migraciones probadas desde cero en PostgreSQL 17.5 y aplicadas a resqfood-dev.
- Relaciones/integridad: diez tablas, UUID/FKs/CHECK/índices y consistencia negocio/detalle.
- RLS: activada en diez tablas; políticas de Storage; 46 aserciones remotas y locales aprobadas.
- Escrituras no autorizadas: rechazadas en SQL y HTTP con clave pública.
- Funciones críticas: identidad, usuario activo, propiedad/membresía, locks e idempotencia. Dos escenarios concurrentes aprobados.
- Seed: opt-in obligatorio, repetible, validado con rollback; sin fixtures permanentes remotos.
- Flutter: SDK inicializado realmente con clave pública; sin credenciales administrativas. 13 pruebas locales + una prueba remota opt-in aprobadas; análisis limpio.
- Android/web: compilaciones finales satisfactorias con configuración de desarrollo (APK debug: 441,1 s; web: 207,8 s).

Destino remoto: resqfood-dev / zdfvzywralbmaxltmtio / HACK / us-east-1, ACTIVE_HEALTHY.
Limitaciones de alcance: no hay pantallas Auth ni pruebas físicas de sesión; Chrome solo memoria. Auditor reporta cinco advertencias intencionales de RPC autenticadas elevadas; justificadas en ADR-003.
Commit previo: cfd4095. Rama: feature/backend-seguridad. Cierre registrado en el commit feat de migraciones y políticas de seguridad de Supabase.
Siguiente fase no autorizada. No avanzar automáticamente.
