# ResQFood
**Rescata alimentos. Genera impacto.**

Aplicación Android para conectar excedentes aptos para consumo con personas que podrán reservarlos a precios reducidos y retirarlos en el establecimiento. Proyecto universitario con evolución comercial incremental.

## Estado
Fase 1: arquitectura y sistema de diseño. Esta versión presenta bienvenida y propósito; no registra usuarios, consulta ofertas ni realiza reservas. Ver [estado](docs/PHASE_STATUS.md) y [continuidad](docs/HANDOFF.md).

## Ejecutar
Entorno verificado: Flutter 3.47.8 estable, Dart 3.13.7, Android SDK 37, Java 25 provisto por Android Studio.
```sh
flutter pub get
flutter emulators --launch Small_Phone
flutter devices
flutter run -d <id-android>
```
También puede usarse un teléfono con depuración USB. Esta fase no necesita Supabase.
```sh
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```
APK: build/app/outputs/flutter-apk/app-debug.apk. Identificador: ec.edu.resqfood (académico provisional; revisar propiedad antes de publicar).

## Dependencias
- flutter: SDK oficial, interfaz Material 3.
- flutter_test: SDK oficial, pruebas automatizadas.
- flutter_lints ^6.0.0: convenciones del proyecto generado por el SDK.
Versiones resueltas en pubspec.lock. No se instalaron bibliotecas de negocio. Provider y go_router están configurados en fase 1. Supabase y almacenamiento seguro de sesión quedan para la futura fase de autenticación.

## Documentación y colaboración
Leer AGENTS.md y docs/PROJECT_CONTEXT.md primero. Arquitectura, modelo propuesto, seguridad, reglas, pruebas y fases están en docs/.
Git local usa main y ramas cortas con PR. GitHub listo según confirmación del propietario. La configuración remota no fue verificada en esta sesión.

Supabase de desarrollo creado: resqfood-dev, HACK/us-east-1. Configuración local preparada; integración Flutter pendiente. Ver [configuración Supabase](docs/SUPABASE_SETUP.md).

## Ejecutar en Chrome
Soporte web habilitado para revisar la bienvenida: `flutter run -d chrome --web-port 7358`. Abrir http://localhost:7358 mientras el proceso esté activo.

## Fase 1 — arquitectura y diseño
Implementación en lib: Material 3, tokens, nueve componentes reutilizables, Provider/ChangeNotifier para arranque y go_router con bienvenida, propósito y ruta desconocida. Ver docs/DESIGN_SYSTEM.md y docs/decisions/ADR-002-design-system.md.
Nuevas dependencias fijadas: provider 6.1.5+1 (inyección y ciclo de vida) y go_router 18.1.5 (navegación declarativa). Compatibilidad resuelta con el SDK instalado; lockfile conservado.
Referencias oficiales: https://pub.dev/packages/provider y https://pub.dev/packages/go_router.
Supabase/Auth quedan para una fase posterior por instrucción del propietario. Ejecutar la revisión actual con flutter run -d chrome --web-port 7358.
