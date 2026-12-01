# ADR-002 — Fase 1: arquitectura base y sistema de diseño
Fecha: 2026-12-01. Estado: aceptada por encargo explícito.
La fase 1 se redefine según la instrucción del propietario: arquitectura y diseño, no autenticación. Este alcance prevalece sobre la numeración inicial del roadmap y la mención a Auth en ADR-001; la arquitectura general sigue vigente.
Provider 6.1.5+1 inyecta AppInitializer y StartupViewModel (ChangeNotifier). go_router 18.1.5 gestiona /, /about y recuperación de direcciones desconocidas; la app posee y libera su router salvo inyección externa para pruebas.
AppInitializer es un punto de composición explícitamente sin servicios todavía. No representa una conexión Supabase exitosa. Al añadir servicios reales, sus fallos se presentan con AppFailure y reintento; StartupViewModel evita concurrencia y notificaciones tras dispose.
Roboto del entorno Flutter, sin dependencia de fuentes remotas adicional, escala tipográfica centralizada y tamaños accesibles. Colores y medidas en app_tokens.dart; aliases del tema inicial preservan compatibilidad.
Nueve componentes pequeños, sin catálogo comercial ficticio. PriceDisplay acepta centavos enteros en USD y separa precio original; NetworkImagePlaceholder solo intenta HTTPS y muestra alternativa para URL ausente, carga o fallo.
Layout basado en ancho disponible, breakpoint 600, ancho máximo 960, scroll y texto sin altura fija. Formularios usan TextFormField y Form; no hay validación de autenticación simulada.
Carpetas data/domain reservadas sin repositorios vacíos. Features posteriores se crean al implementarse. La implementación permanece en lib; web solo arranque de Chrome.
