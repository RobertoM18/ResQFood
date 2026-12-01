# ADR-001: arquitectura incremental por funcionalidades
Fecha: 2026-12-01. Estado: aceptada para fase 0.
Contexto: MVP académico online con evolución comercial sin base local de negocio.
Decisión: Flutter + Supabase oficial, Clean Architecture/MVVM/Repository, Provider/ChangeNotifier y go_router en módulos que los necesiten. Domain independiente, data implementa contratos, presentación recibe dependencias. PostgreSQL es autoridad de permisos, precios e inventario. Migraciones versionadas y RLS.
Consecuencias: se requiere conexión para negocio; repositorios permiten pruebas aisladas. No crear casos de uso vacíos ni dependencias anticipadas. La bienvenida estática no precisa ViewModel, repositorio ni router; estos se incorporan con Auth en fase 1.
Descartado: backend REST propio/dio sin necesidad, persistencia offline y desarrollo simultáneo de fases.
