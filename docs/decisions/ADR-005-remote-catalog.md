# ADR-005 — Descubrimiento remoto de catálogo
Fecha: 2026-12-02. Fase 4 autorizada por el propietario. Fase 3 aceptada como dependencia; sus límites de evidencia manual permanecen documentados.

## Consultas y acceso
SDK supabase_flutter 2.18.3 instalado, sin actualizar paquetes. Fuente remota consultada a través del repositorio; presentación nunca consulta Supabase. Tablas existentes categories/establishments/products/offers; no requiere nuevas migraciones.
Establecimientos aprobados, productos activos y categorías activas. Ofertas activas con stock positivo, retiro no vencido y consumo no vencido. Estos filtros se aplican explícitamente incluso a miembros/admin, cuyas RLS permiten leer más registros. PostgreSQL resuelve el literal temporal now: no se decide publicación con el reloj del dispositivo. Puede reservarse antes del inicio del retiro según ADR-003, por eso no se exige pickup_start pasado.
Relaciones !inner impiden mostrar ofertas cuyo producto, categoría o negocio no cumple criterios. RLS continúa siendo autoridad, sin claves administrativas en Flutter.
Búsqueda por nombre mediante filtros del SDK, categorías obtenidas del servidor. * funciona como comodín de PostgREST; % y _ se escapan como caracteres literales. Páginas de 20 con un registro adicional para determinar siguiente página; orden estable con desempate UUID. Actualización y cambio de filtro reinician la consulta; revisión de solicitudes descarta respuestas anteriores. Datos en memoria durante la pantalla, sin almacenamiento offline.
Productos activos pueden no tener ofertas vigentes: muestran precio original y estado vacío en sus ofertas. La pantalla inicial muestra solo ofertas disponibles al consultar. Stock/precio son una fotografía de consulta, no una reserva; actualización manual disponible. La reserva transaccional corresponde a otra fase.

## Pantallas e imágenes
Consumer inicia en /discover; admin/miembros conservan perfil autorizado. Navegación común hacia establecimientos, productos y perfil. Detalles usan UUID en ruta; inválido no consulta, inexistente o retirado muestra estado vacío. Logout y comprobación de sesión ocultan y liberan contenido privado.
Importes convertidos a centavos enteros; horarios recibidos como instantes y mostrados en zona local del dispositivo con etiqueta explícita. Alérgenos y conservación siempre visibles en detalles de producto/oferta.
HTTPS externo permitido para imágenes. Para Storage del mismo proyecto se valida bucket y prefijo negocio[/producto], se genera URL firmada de 900 segundos y se usa placeholder ante fallo. Actualizar renueva firma. No se usa getPublicUrl ni se hace público el bucket. No se implementa subida de imágenes en esta fase.

## Evidencia y límites
Prueba SDK de lectura real y pruebas SQL remotas con rollback para visibilidad. Inicialmente no había catálogo; el 2026-12-02 el propietario autorizó cargar registros [DEMO] en desarrollo. Datos visuales positivos evaluados mediante fixtures aislados de pruebas, nunca insertados silenciosamente en producción. Ver TESTING.md para resultados y revisión visual pendiente.
Referencias: https://supabase.com/docs/reference/dart/select ; https://supabase.com/docs/reference/dart/ilike ; https://supabase.com/docs/reference/dart/storage-from-createsignedurl ; https://www.postgresql.org/docs/current/datatype-datetime.html#DATATYPE-DATETIME-SPECIAL-TABLE .
