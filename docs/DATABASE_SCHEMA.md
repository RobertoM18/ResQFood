# Modelo propuesto — no desplegado
No hay tablas, políticas ni funciones creadas en fase 0. SQL se implementará por migraciones en fases autorizadas.
UUID para claves; fechas timestamptz; precios numeric(12,2), nunca float; cantidades enteras. Estados con CHECK o catálogo y transiciones servidor. created_at por reloj servidor; updated_at mediante trigger cuando corresponda.
| Tabla | Atributos propuestos |
|---|---|
| profiles | id PK/FK auth.users, full_name, phone, avatar_url, status, created_at, updated_at |
| user_roles | user_id FK profiles, role, created_at; PK compuesta |
| establishments | id, name, description, address, latitude, longitude, phone, image_url, status, created_at, updated_at |
| establishment_members | establishment_id, user_id, membership_role, created_at; PK compuesta y FKs |
| categories | id, name, description, icon, status |
| products | id, establishment_id FK, category_id FK, name, description, original_price, image_url, allergens, storage_conditions, status, created_at, updated_at |
| offers | id, product_id FK, initial_quantity, available_quantity, offer_price, minimum_price, pickup_start, pickup_end, consumption_deadline, dynamic_discount_enabled, status, created_at, updated_at |
| reservations | id, user_id FK, establishment_id FK, total, status, created_at, pickup_start, pickup_end, delivered_at, cancelled_at |
| reservation_items | id, reservation_id FK, offer_id FK, quantity, original_unit_price, unit_price, subtotal |
| pickup_codes | id, reservation_id FK único, code_hash único, validated_by FK, expires_at, used_at, created_at |
Idempotencia: diseñar clave única por usuario y solicitud en fase 4; validar repetición con mismos parámetros y conservar resultado. No implementada.
Relación académica: establecimiento (maestra) → productos (maestra) → ofertas → reservation_items → reservations; la reserva también referencia establecimiento. Servidor garantiza que todos los detalles pertenecen al mismo negocio.
Restricciones previstas: precios > 0, mínimo <= precio oferta <= original; 0 <= disponibilidad <= inicial; cantidad detalle > 0; horarios ordenados y retiro anterior al límite de consumo; coordenadas en rangos válidos. Totales y subtotales calculados servidor y precios congelados.
Índices previstos: FKs, ofertas por estado/horario/producto, reservas por usuario/fecha y establecimiento/estado, unicidad de idempotencia y hash. Determinar nullability y política de borrado por migración; preservar historial.
RLS prevista: perfil propio; roles sin escritura del cliente; catálogo visible según aprobación/actividad; escrituras solo miembros autorizados; reservas propias para consumidor y del negocio para miembros. Códigos hash sin lectura pública. Administración mediante mecanismos autorizados. Probar acceso anónimo, propietario, ajeno, miembro y administrador.
RPC previstas: crear reserva atómica con bloqueo de filas en orden estable, cancelar y restituir solo stock comercializable, confirmar entrega y consumir código una sola vez. Revocar ejecución pública no requerida, validar auth.uid(), permisos y search_path seguro para SECURITY DEFINER. Sin inserción directa que eluda reglas críticas.
No crear reviews, notifications, payments, refunds, donations, forecasts o discount_rules hasta autorización. Seed separado, ficticio y solo desarrollo.
