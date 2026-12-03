# Plan incremental vigente
Las instrucciones explícitas del propietario para fases 1, 2 y 3 reemplazan la numeración propuesta anteriormente.
| Fase | Alcance |
|---|---|
| 0 aprobada | Entorno, proyecto, Git y documentación |
| 1 aprobada | Arquitectura y sistema de diseño |
| 2 aprobada | Backend Supabase, SDK, esquema MVP, RLS, Storage, seed y RPC transaccionales |
| 3 actual | Autenticación real, sesión y rutas protegidas; verificación integral pendiente |
| 4 propuesta | Pantallas de establecimientos y productos |
| 5 propuesta | Gestión visual de ofertas/inventario |
| 6 propuesta | Pantallas de reservas, cancelación y retiro |
| 7 propuesta | Entregas, impacto y administración |
| 8 propuesta | Cierre académico y sustentación |
| futuras | Operación comercial, descuentos avanzados, pagos, donaciones e IA |
Cada fase requiere verificación y autorización explícita de la siguiente. Las tablas/RPC de reserva sí pertenecen a fase 2 aunque sus pantallas sean posteriores.

## Alcance vigente autorizado — fase 4
Inicio del consumidor, listado/detalle de establecimientos, exploración/detalle de productos y ofertas; consultas reales, categorías, búsqueda, imágenes y estados. Implementación en lib. No autoriza fase 5, reservas o gestión de inventario.

## Fase 5 autorizada
Reservas del consumidor, inventario transaccional, snapshots, idempotencia, cancelación e historial. Pago presencial. No autoriza panel comercial nuevo ni siguiente fase.
