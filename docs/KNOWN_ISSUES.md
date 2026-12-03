# Límites y pendientes
- Auth y catálogo implementados; reservas y gestión de inventario aún fuera del alcance actual.
- Chrome usa sesión en memoria; persistencia web no implementada.
- Adaptadores nativos probados con mock; ciclo completo Auth/Keystore en dispositivo pendiente de fase de autenticación.
- Storage restringe ruta, MIME y 5 MiB; futura subida debe validar/decodificar/reencodificar contenido. No hay antivirus implementado.
- Cinco advertencias SECURITY DEFINER de RPC autenticadas son intencionales: autorización explícita y sin ejecución anon. Ver SECURITY.md y ADR-003.
- Se desactivó kotlin.incremental por error comprobado entre raíces C: y D:. No afecta las reglas de negocio; puede ralentizar compilaciones.
- La compilación anterior web perdió acceso a D: durante la interrupción. La repetición final pasó; no queda un bloqueo de compilación. Ver TESTING.md.
- Advertencias de versión XML Android SDK/acceso nativo Java y CupertinoIcons transitivo deben distinguirse de errores de compilación. UI usa MaterialIcons.
- Firma release, identificador comercial y pruebas físicas Android pendientes de etapas posteriores.
- QA PostgreSQL usa clúster temporal aislado, no conectado a Flutter. Stubs Auth/Storage no sustituyen pruebas remotas; ambos tipos ejecutados.
- Trabajar y publicar directamente en main por instrucción del propietario; no crear ramas.

- Fase 3 pendiente de registro/correo y recuperación reales con el propietario, recarga Chrome y reinicio Android/Keystore. Restauración SDK remota probada con almacén mock.
- Fixture QA remoto pendiente de borrado por cancelación del conector; sesiones revocadas. Identificador preciso en HANDOFF.

- Catálogo remoto con datos [DEMO] autorizados. Las ofertas vencen el 2026-12-09 a las 18:58:40 de Ecuador; no se renuevan automáticamente. Pendiente aceptación visual manual. Las imágenes ausentes utilizan placeholder.
- La búsqueda acepta * como comodín de PostgREST; % y _ se buscan literalmente.
- Firmas de imágenes duran 15 minutos; Actualizar renueva la firma. Un fallo de imagen muestra placeholder sin ocultar información alimentaria.
