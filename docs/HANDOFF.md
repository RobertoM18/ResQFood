# Continuidad — fase 1
## Alcance
Fase 0 aprobada. El propietario redefine fase 1 como arquitectura base y sistema de diseño, reemplazando el plan inicial de Auth. No continuar automáticamente.
## Implementación
Material 3 y tokens, Roboto, nueve componentes compartidos, errores seguros, validación requerida, Provider/ChangeNotifier para arranque, go_router para / y /about con fallback. Bienvenida y propósito son pantallas reales sin acciones comerciales ficticias.
Código en lib; web se usa solo para iniciar Chrome. AppInitializer no inicializa ningún servicio remoto todavía; es el punto de extensión para fases futuras. No hay autenticación simulada.
## Archivos
app/providers, app/router, core/theme, core/errors, core/services, core/utils, core/widgets y features/home/presentation/screens. test/app_test.dart y test/design_system_test.dart. Ver DESIGN_SYSTEM.md y ADR-002.
Carpetas domain/data reservadas sin contratos ni casos de uso vacíos. Inyectar repositorios reales en las futuras funcionalidades.
## Dependencias
provider 6.1.5+1 y go_router 18.1.5 fijadas, resueltas con Flutter 3.47.8/Dart 3.13.7. pubspec.lock conserva resolución, sin upgrade general. Provider gestiona inyección/ciclo de vida; go_router rutas declarativas y direcciones desconocidas.
## Base de datos
Ninguna migración ni modificación remota. Configuración de desarrollo local ignorada por Git. Supabase no se consume en Flutter. GitHub listo según propietario.
## Pruebas
Ver TESTING.md y PHASE_STATUS.md para resultados finales; no confundir pruebas con precios ficticios de componentes con datos de negocio.
## Ejecución
flutter pub get; flutter run -d chrome --web-port 7358. Android: flutter run -d <id>. Compilar con flutter build apk --debug. No requiere credenciales en esta fase.
## Precauciones
No introducir persistencia local de negocio. Implementar sesión segura antes de conectar Auth; Chrome y Android requerirán revisar almacenamiento específico. Mantener reglas de negocio en servidor. Siguiente fase por autorizar, no iniciar por inferencia.

## Resultado de esta entrega
9 pruebas aprobadas, análisis limpio, compilaciones Android/web exitosas y Chrome ejecutándose en puerto 7358. Inspección visual automática bloqueada por verificación de URL de la herramienta; el propietario realizó la revisión manual y confirmó que es correcta el 2026-12-01. Fase 1 cerrada y aprobada. Commit de implementación: edda2b7. No se simuló ni se implementó autenticación.
