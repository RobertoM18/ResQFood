# Reglas de negocio
Estado fase 2: reglas críticas implementadas en constraints, RLS y RPC; las pantallas implementarán sus validaciones al autorizarse. Servidor es autoridad.
| Regla | Mecanismo previsto y prueba |
|---|---|
| RN01 disponibilidad | RPC con bloqueo; concurrencia por última unidad |
| RN02 publicación autorizada | RLS y membresía; usuario ajeno rechazado |
| RN03 precios positivos | CHECK y servidor; límites comerciales |
| RN04 oferta activa | RPC verifica estado, stock y expiración |
| RN05 congelar precio | Detalles guardan precios servidor; cambios posteriores no alteran reserva |
| RN06 código único/no reusable | Hash único, vencimiento y consumo atómico |
| RN07 reserva propia | RLS; lectura cruzada denegada |
| RN08 negocio propio | Membresía y RLS; otro negocio denegado |
| RN09 impacto tras entrega | Agregar solo entregadas, evitar doble conteo |
| RN10 aptitud/consumo | Publicación responsable, límite servidor; expiradas bloqueadas |
| RN11 atomicidad | Transacción inventario/reserva; rollback ante fallo |
| RN12 alérgenos/conservación | Datos visibles antes de confirmar |
| RN13 devolución de stock | Cancelación atómica solo si comercializable; doble cancelación no duplica stock |
| RN14 un establecimiento | Validación servidor de todas las ofertas |
| RN15 precio/disponibilidad | Recalcular servidor, ignorar valores del cliente |
| RN16 hora servidor | now() y timestamptz, probar bordes de horario |
| RN17 idempotencia | Clave por usuario y solicitud, reintentos sin duplicados |
| RN18 transiciones | Máquina de estados servidor; terminales no reversibles por cliente |
| RN19 no autoentrega | Miembro autorizado y distinto del consumidor; validar en RPC |
| RN20 stock no negativo | CHECK y bloqueo concurrente |
Estados definidos en ADR-003: confirmed → cancelled/delivered; cancelación antes del inicio del retiro. RN09 usa delivered como requisito de contabilización futura, sin dashboard aún. RN12 exige datos y aceptación en RPC; su presentación visual será obligatoria en la futura pantalla. Ningún indicador ambiental usará conversiones inventadas; unidades entregadas primero, factores futuros con fuente.

## Consulta de catálogo (fase 4)
Solo establecimientos aprobados, productos/categorías activos y ofertas activas con stock y ventanas vigentes. Disponibilidad al consultar; actualizar no reserva stock. Productos sin oferta siguen en catálogo con estado vacío de ofertas. Sin compras/reservas simuladas.

## Reservas — fase 5
UI reserva una oferta por operación. Cantidad positiva y stock/horario validados en PostgreSQL. Precio mostrado debe coincidir al confirmar; precios y datos alimentarios se congelan. Pago presencial, confirmación no acredita pago. Cancelación solo antes del inicio; restitución condicional e idempotente. Lista para retiro requiere marcado comercial ready_at; expirada prevalece al finalizar el retiro según ADR-006; entrega requiere miembro y código mediante RPC. ADR-006 define reintentos y reinicio.
