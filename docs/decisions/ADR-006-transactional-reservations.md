# ADR-006 — Reservas transaccionales
Fecha: 2026-12-02 (Ecuador). Fase 5 autorizada; fase 4 aceptada como dependencia por el propietario. No autoriza la siguiente fase.

## Flujo y capas
Una oferta por reserva en la UI del MVP; el motor anterior admite hasta 20 ofertas del mismo negocio. Selección de cantidad, reconocimiento de información alimentaria, resumen, confirmación, Mis reservas y detalle. Pago presencial: una reserva no es un comprobante de pago electrónico.
features/reservations/domain contiene entidades puras, contrato ReservationRepository y PrepareReservation (validación de cantidad/reconocimiento y creación de identificadores). data usa exclusivamente RPC del SDK oficial. presentation utiliza Provider/ChangeNotifier; ningún widget modifica tablas ni consulta Supabase. No se añadieron dependencias. UUID v4 generado con Random.secure de Dart.
Rutas /reserve/:id, /reservations y /reservations/:id protegidas; parámetros UUID validados. El repositorio y ViewModel de solicitud viven en la composición autenticada para mantener un intento al navegar. Logout/cambio de usuario borran datos y códigos; respuestas antiguas no los restauran. Un fallo temporal de comprobación de sesión oculta el contenido pero conserva la solicitud para reintentar al recuperar la misma identidad.

## Servidor e integridad
Migración adicional 20261203001923_reservation_history_and_pickup_recovery.sql, sin editar migraciones previas. CLI 3.5.0 usada únicamente para generar archivo; versión alineada con el registro devuelto por apply_migration. SDK Flutter sigue 2.18.3.
reserve_offer valida identidad activa y precio esperado del resumen, obtiene lock de idempotencia antes del lock de oferta y delega en create_reservation dentro de la misma transacción. El servidor valida precio, ventana, cantidad, publicación y alérgenos reconocidos. Precio cambiado exige actualizar, no aceptar silenciosamente otro total. Un reintento ya confirmado conserva el resultado aunque la oferta se agote o cambie de precio.
get_my_reservations devuelve exclusivamente registros de auth.uid(), incluso para miembros/admin, con 20 filas y una adicional para paginación. La proyección autorizada sigue pudiendo leer nombres/snapshots de ofertas retiradas; no expone hashes, claves de idempotencia ni otras reservas. Los nombres/dirección son actuales, importes/alérgenos/conservación son los snapshots al reservar.
Las RPC son SECURITY DEFINER con search_path vacío, autorización explícita y EXECUTE solo authenticated; se mantienen RLS y ausencia de escritura directa de stock, precios o estados. No credenciales administrativas en Flutter.

## Estados y cancelación
Confirmada: reserva persistida antes del inicio de retiro. Lista para retiro: confirmed dentro de la ventana; significa horario abierto, no una marca manual de preparación. Expirada: confirmed con fin de retiro alcanzado. Las dos últimas se calculan en el servidor al consultar, sin tarea automática ni escritura cliente. Entregada/cancelada proceden de los estados persistidos por RPC autorizadas.
Cancelar requiere comprador activo y hora anterior al inicio. Repetir cancelación no restituye dos veces. Solo se devuelve inventario si oferta/producto/categoría/negocio siguen comercializables. Expirar no repone stock automáticamente. La entrega continúa requiriendo miembro autorizado distinto del comprador y código válido; esta fase implementa pantallas del consumidor, no un panel comercial de entrega.

## Reintentos y código de retiro
Cada intención conserva UUID de idempotencia, cantidad, precio esperado y secreto original. Timeout/error incierto bloquea cambios de payload: Reintentar misma reserva envía los mismos argumentos. Doble clic no duplica solicitud. Una respuesta SQL determinista permite editar/actualizar; errores desconocidos no revelan detalles internos.
No hay almacenamiento local de negocio. Tras cerrar/reiniciar la app se consulta Mis reservas antes de crear una nueva intención; no hay reenvío automático después del reinicio. La idempotencia protege reintentos de la misma intención, no dos confirmaciones deliberadas con claves diferentes.
El secreto original permite idempotencia; el detalle ofrece Generar código de retiro. rotate_pickup_code valida propietario, estado y vencimiento, reemplaza solo SHA-256, no extiende la ventana ni concede entrega al consumidor. Reintentar rotación usa el mismo código; un código anterior se oculta inmediatamente porque un timeout puede haber confirmado su reemplazo. Los códigos se mantienen en memoria y solo se copian al portapapeles por acción explícita. No van en URL, logs, Git ni almacenamiento de preferencias. Tras reiniciar puede generarse otro código online, invalidando el anterior.

## Evidencia y límites
Ver TESTING.md. Pruebas SQL remotas con rollback ejercitan las RPC reales; concurrencia local con dos conexiones PostgreSQL y espera por locks observada. Widgets usan fixtures solo en test. Ninguna afirmación de pago realizado ni de revisión visual humana automática.
Referencias: https://supabase.com/docs/guides/database/functions ; https://supabase.com/docs/reference/dart/rpc .
