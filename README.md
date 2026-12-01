# ResQFood
**Rescata alimentos. Genera impacto.**

Aplicación Android para conectar excedentes aptos para consumo con personas que podrán reservarlos a precios reducidos y retirarlos en el establecimiento. Proyecto universitario con evolución comercial incremental.

## Estado
Fase 0: base Flutter y documentación. Esta versión solo presenta la bienvenida; no registra usuarios, consulta ofertas ni realiza reservas. Ver [estado](docs/PHASE_STATUS.md) y [continuidad](docs/HANDOFF.md).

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
Versiones resueltas en pubspec.lock. No se instalaron bibliotecas de negocio. Supabase, go_router, Provider y almacenamiento seguro se evaluarán en fase 1; no existe integración implementada todavía.

## Documentación y colaboración
Leer AGENTS.md y docs/PROJECT_CONTEXT.md primero. Arquitectura, modelo propuesto, seguridad, reglas, pruebas y fases están en docs/.
Git local usa main y ramas cortas con PR. GitHub remoto y colaboradores pendientes de destino proporcionado por el propietario; no se ha publicado nada.
