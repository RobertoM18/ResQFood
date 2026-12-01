# Arquitectura
Clean Architecture + MVVM + Repository, por funcionalidad. Presentation depende de domain; data implementa contratos de domain. Ninguna pantalla ni ViewModel consulta Supabase. Domain no depende de Flutter.
Implementado en fase 1:
- main.dart: punto de entrada.
- app/app.dart: MaterialApp.router, ciclo de vida del router y selección visual del arranque.
- app/providers: inyección de AppInitializer y StartupViewModel mediante Provider; estados loading/ready/error con ChangeNotifier.
- app/router: / (bienvenida), /about (propósito), recuperación de ruta inexistente.
- core/theme: tokens, Material 3 y tipografía; core/widgets: nueve componentes compartidos.
- core/errors: AppFailure y AppException sin filtrar mensajes internos; timeout clasificado, adaptadores externos futuros traducirán errores específicos.
- core/services: gancho de inicialización; actualmente sin backend.
- core/utils: validación de campo obligatorio.
- features/home/presentation/screens: bienvenida e información reales.
Carpetas reservadas: core/config, constants, security; home/data/{datasources,models,repositories}; home/domain/{entities,repositories}; home/presentation/{viewmodels,widgets}. No se crean casos de uso ni repositorios sin comportamiento. Las demás features aparecerán en su fase.
Flujo futuro de negocio: pantalla → ViewModel → contrato/caso de uso → repositorio data → servicio remoto. Provider será el punto de composición.
No se usan bases locales de negocio ni autenticación simulada. La app no inicia Supabase todavía. El entorno remoto está documentado en SUPABASE_SETUP.md.
Sistema visual en DESIGN_SYSTEM.md. Decisiones: ADR-001 y ADR-002, que modifica el alcance numerado inicial. Código compartido Android/Chrome en lib; web solo arranque.
