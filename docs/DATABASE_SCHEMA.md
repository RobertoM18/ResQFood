# Esquema MVP desplegado
Proyecto: resqfood-dev (zdfvzywralbmaxltmtio). Fuente reproducible: supabase/migrations/*.sql, aplicadas en orden de versión. No editar retrospectivamente.
| Versión | Propósito |
|---|---|
| 20261201063442 | Diez tablas, relaciones, índices, RLS, perfil automático y helpers privados |
| 20261201063459 | RPC publicar, activar/desactivar, reservar, cancelar, entregar y health |
| 20261201063503 | Buckets y políticas de imágenes |
| 20261201064121 | Precios/fechas finitos, hashes y consistencia negocio/detalle |

## Tablas
| Tabla | Atributos principales y restricciones |
|---|---|
| profiles | id PK/FK auth.users, full_name (120), phone (30), avatar_url HTTPS, status active/suspended, created_at/updated_at |
| user_roles | PK(user_id,role), FK profiles; role consumer/admin, created_at |
| establishments | UUID, name, description, address, latitude/longitude emparejados y rango, phone, image_url HTTPS, status pending/approved/suspended, timestamps |
| establishment_members | PK(establishment_id,user_id), FKs, membership_role owner/manager/staff, created_at |
| categories | UUID, name único, description, icon, status active/inactive |
| products | UUID, FKs establishment/category, name/description, original_price positivo/finito, image_url, allergens y storage_conditions obligatorios, status, timestamps |
| offers | UUID, FK product, cantidades inicial/disponible enteras y 0<=disponible<=inicial, offer_price/minimum_price positivos, mínimo<=oferta<=original, ventana de retiro ordenada y anterior a consumption_deadline, status active/inactive, timestamps; dynamic_discount_enabled debe ser false en MVP |
| reservations | UUID, FKs usuario/negocio, total, status confirmed/cancelled/delivered con timestamps coherentes, ventana congelada, idempotency_key y request_fingerprint; UNIQUE(user_id,idempotency_key) |
| reservation_items | UUID, FKs reserva/oferta, quantity>0, original_unit_price/unit_price congelados, subtotal generado, snapshots de alérgenos/conservación; UNIQUE(reservation_id,offer_id); trigger exige mismo negocio |
| pickup_codes | UUID, FK reserva única, code_hash SHA-256 único, validated_by FK, expires_at, used_at, created_at; usado y validador juntos |

Fechas timestamptz y reloj servidor; UUID para identificadores; importes numeric(12,2). FK restrict conserva historia; profiles/auth se eliminan en cascada solo si no lo impiden reservas/historial. Índices en FKs y consultas usuario/fecha, negocio/estado y ofertas activas por fin de retiro.
Relación académica: establishments (maestra) → products (maestra) → offers → reservation_items → reservations; además reservations.establishment_id relaciona la transacción directamente con el negocio.

## Matriz de permisos
| Recurso | Lectura | Escritura cliente |
|---|---|---|
| profiles | propio/admin | solo full_name, phone, avatar_url propios con usuario activo |
| roles/memberships | propio/admin | ninguna |
| establishments | aprobados/miembro/admin | owner/manager solo campos públicos; no aprobación |
| categories | activas/admin | ninguna |
| products | activos en negocio/categoría aprobados, miembro/admin | owner/manager; sin cambiar establecimiento |
| offers | comercializables/miembro/admin | solo RPC, ningún cambio directo de stock |
| reservations/items | propio, miembro del negocio o admin activo | solo RPC |
| pickup_codes | ninguna lectura cliente | solo RPC |

RLS activada en las diez tablas. Helpers en private con search_path seguro, no expuestos por Data API. SQL administrativo de confianza sigue siendo capaz de gestionar datos, nunca se entrega su credencial a Flutter.

## Funciones expuestas
- publish_offer(product,quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline) → UUID. Owner/manager, producto activo y negocio aprobado.
- set_offer_status(offer,status) → void. Owner/manager, active/inactive.
- create_reservation(items JSONB,idempotency_key UUID,pickup_code UUID v4,food_info_acknowledged bool) → UUID. Precio/cantidades del servidor, locks e idempotencia.
- cancel_reservation(reservation UUID) → void. Propiedad y ventana, restitución condicional, idempotente.
- confirm_delivery(reservation UUID,pickup_code UUID) → void. Miembro distinto del comprador, horario/código válido, consumo único.
- backend_health() → resqfood-mvp-v1. Sin privilegios elevados; permitido anon/authenticated.
Formato items: [{"offer_id":"UUID","quantity":1}]. No enviar precio/total. Código de retiro no recuperable desde hash: ver ADR-003.

## RPC añadidas en fase 5
- reserve_offer(offer_id,quantity,expected_price,idempotency_key,pickup_code,food_info_acknowledged): envoltura de una oferta, verifica precio del resumen y reutiliza create_reservation atómica.
- get_my_reservations(id nullable,offset): JSON con server_now y hasta 21 reservas propias/snapshots; estado efectivo y permisos de cancelación/rotación calculados por servidor.
- rotate_pickup_code(reservation_id,pickup_code): comprador activo, confirmed antes del fin; reemplaza hash sin extender fecha.
No nuevas tablas ni estados persistidos: ready/expired derivados. RLS se mantiene activa.

## Preparación comercial (contrato vigente)
La migración 20261206033557_business_reservation_management.sql añade reservations.ready_at y manage_business_reservation(establishment_id,reservation_id,cancel). Owner/manager autorizados marcan preparación o cancelan mediante RPC. El estado persistido sigue siendo confirmed: get_my_reservations proyecta ready únicamente si ready_at existe y no venció; expired prevalece al terminar el retiro. Abrir el horario no marca preparación automáticamente.
