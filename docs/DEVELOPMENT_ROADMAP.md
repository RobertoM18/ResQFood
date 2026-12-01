# Plan incremental
Cada fase depende de la anterior validada, exige documentación y autorización explícita antes de empezar.
| Fase | Alcance y aceptación |
|---|---|
| 0 actual | Entorno, Flutter Android, Git local, arquitectura, documentación, bienvenida; análisis, pruebas y APK correctos |
| 1 | Supabase Auth real, registro/login/logout, restauración segura sin SharedPreferences, Provider y go_router, rutas protegidas, errores y reintentos; pruebas de sesión |
| 2 | Migraciones de perfiles/roles/miembros/categorías/establecimientos/productos, RLS y catálogo remoto; demostrar consulta de ambas maestras y aislamiento |
| 3 | Ofertas e inventario por miembros autorizados, precios y horarios servidor, alérgenos/conservación; pruebas de permisos |
| 4 | Reservas y detalles, RPC atómica con idempotencia y bloqueo de inventario, historial/cancelación/códigos de retiro; pruebas concurrentes y RLS |
| 5 | Confirmación por negocio, impacto basado en entregas, administración autorizada y estadísticas básicas; pruebas de transiciones |
| 6 | Cierre académico: integración Android, accesibilidad, red, GitHub colaborativo, documentación y sustentación completa |
| 7 futura | Preparación comercial y operación: observabilidad, rendimiento, despliegue y seguridad; alcance por autorizar |
| 8 futura | Descuentos dinámicos configurables y analítica avanzada |
| 9 futura | Pagos/reembolsos y donaciones, cada módulo con autorización propia |
| 10 futura | Predicción de excedentes y recomendaciones de producción; evidencia y evaluación de modelos |
Fases 7–10 no autorizadas y fuera del MVP. No crear sus entidades ahora.
