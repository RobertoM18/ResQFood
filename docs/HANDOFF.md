# Continuidad — fase 0
## Estado y funcionalidades
Base Flutter Android, bienvenida ResQFood, Material 3 centralizado, scroll/ancho adaptable y texto ampliado probado. No existe autenticación, navegación protegida ni datos remotos todavía.
## Archivos relevantes
AGENTS.md contiene reglas permanentes. lib/main.dart, app/app.dart, core/theme/app_theme.dart y features/home/presentation/screens/welcome_screen.dart componen la app. test/app_test.dart contiene dos pruebas. Leer todos los docs, especialmente PHASE_STATUS, TESTING y ADR-001. USER_REQUIREMENTS.txt conserva el encargo completo.
## Datos y dependencias
Sin cambios remotos ni migraciones estructurales. supabase/seed.sql está vacío salvo comentario. Flutter, flutter_test y flutter_lints del SDK inicial; sin paquetes adicionales. pubspec.lock se conserva.
## Decisiones
Clean Architecture/MVVM/Repository por funcionalidad; Provider, go_router y Supabase en fase 1. Sin clases vacías para la pantalla estática. Negocio exclusivamente remoto. Identificador ec.edu.resqfood.
## Verificaciones y pendientes
Leer TESTING para resultados reales y ENVIRONMENT para diagnóstico. Análisis inicial y final correctos, dos pruebas aprobadas tras corregir desplazamiento del test y APK debug compilado en 209,9 s. Fase 0 completada. Commit de referencia de implementación: 974688d; cierre documental en commit posterior. No se realizó prueba manual en Android. No se ejecutaron flujos remotos inexistentes.
## Ejecutar y continuar
flutter pub get; iniciar emulador o conectar Android; flutter devices; flutter run -d <id>. Esta versión no requiere credenciales. No usar el ejemplo de entorno como configuración operativa.
Siguiente fase autorizable: 1, autenticación y navegación protegida, solo tras cierre de fase 0 y autorización explícita. Verificar versiones actuales antes de instalar paquetes; investigar persistencia del SDK y configurar almacenamiento seguro sin tokens en SharedPreferences. Pedir destino Supabase y GitHub cuando sean necesarios; no inventarlos. No tocar producción ni publicar sin destino autorizado.
