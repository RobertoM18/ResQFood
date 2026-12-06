# Arquitectura
Clean Architecture + MVVM + Repository, por funcionalidad. Presentation depende de domain; data implementa contratos de domain. Ninguna pantalla ni ViewModel consulta Supabase. Domain no depende de Flutter.
Implementado en fases 1 y 2:
- main.dart: punto de entrada.
- app/app.dart: MaterialApp.router, ciclo de vida del router y selección visual del arranque.
- app/providers: inyección de AppInitializer y StartupViewModel mediante Provider; estados loading/ready/error con ChangeNotifier.
- app/router: / (bienvenida), /about (propósito), recuperación de ruta inexistente.
- core/theme: tokens, Material 3 y tipografía; core/widgets: nueve componentes compartidos.
- core/errors: AppFailure y AppException sin filtrar mensajes internos; timeout clasificado, adaptadores externos futuros traducirán errores específicos.
- core/services: contrato de inicialización y SupabaseInitializer real con comprobación RPC, entorno validado y adaptadores de sesión.
- core/utils: validación de campo obligatorio.
- features/home/presentation/screens: bienvenida e información reales.
Configuración y almacenamiento de sesión implementados en core/config y core/security. Carpetas reservadas: core/constants; home/data/{datasources,models,repositories}; home/domain/{entities,repositories}; home/presentation/{viewmodels,widgets}. No se crean casos de uso ni repositorios sin comportamiento. Las demás features aparecerán en su fase.
Flujo futuro de negocio: pantalla → ViewModel → contrato/caso de uso → repositorio data → servicio remoto. Provider será el punto de composición.
No se usan bases locales de negocio ni autenticación simulada. main.dart inyecta SupabaseInitializer y verifica backend_health; ninguna pantalla ni ViewModel consulta Supabase directamente. El entorno remoto está documentado en SUPABASE_SETUP.md.
Sistema visual en DESIGN_SYSTEM.md. Decisiones: ADR-001, ADR-002 y ADR-003; las dos últimas definen el alcance autorizado de las fases 1 y 2. Código compartido Android/Chrome en lib; web solo arranque.

## Fase 3
features/auth contiene dominio Dart puro, data con SDK y repositorio, presentación con AuthViewModel y pantallas. AuthenticatedApp compone Provider/router tras servicios; no hay consultas SDK en widgets/ViewModels. getUser + perfil activo + roles/membresías determinan estado; pantalla de espera y redirect bloquean rutas privadas. ADR-004 documenta callbacks, flujo web en memoria y PKCE nativo.

## Fase 4
features/catalog/domain: entidades inmutables, CatalogFilter/CatalogPage y contrato CatalogRepository, independientes de Flutter/SDK.
features/catalog/data: SupabaseCatalogDataSource, conversión JSON/centavos y RemoteCatalogRepository; toda consulta y firma de imágenes permanece en data.
features/catalog/presentation: listas y detalles, CatalogListViewModel/CatalogDetailViewModel con descarte de respuestas antiguas y dispose; estados carga/datos/vacío/error. Provider inyecta repositorio tras inicialización de servicios. go_router valida acceso y cada detalle valida UUID antes de consultar.
Las rutas destruyen los ViewModels al salir, incluyendo logout; repositorio sin caché de negocio. Código compartido Android/Chrome en lib. ADR-005 amplía ADR-004: consumer inicia en /discover.

## Fase 5
features/reservations: domain puro con PrepareReservation y contrato, data con RPC oficial, presentation con ViewModels y pantallas. ReservationViewModel vive durante la sesión y conserva intención de reintento entre rutas; estados de listas/detalles son de pantalla. Auth limpia intención/códigos al salir/cambiar usuario. Tres RPC adicionales versionadas para resumen con precio esperado, historial propio y rotación de código; ADR-006.

AppDetailCard es un componente visual compartido en core/widgets, utilizado por los detalles del catálogo y las reservas. No contiene consultas ni reglas de negocio.

AppScaffold admite bottomNavigationBar opcional. AppBottomNavigation centraliza los cinco destinos y deriva su selección de go_router, incluyendo rutas de detalle; no modifica guards ni roles.

El panel comercial deriva estado visual y disponibilidad de acciones con BusinessReservation.statusAt/canManageAt/canDeliverAt. BusinessReservationViewModel recibe un reloj sustituible en pruebas y programa un temporizador al siguiente límite de retiro; lo cancela al destruirse. La pantalla informa el retorno al primer plano. Esta proyección no sustituye validaciones temporales/autorización de las RPC.
